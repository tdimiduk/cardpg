use std::fs::{self, File, OpenOptions};
use std::os::unix::fs::PermissionsExt;
use std::path::{Path, PathBuf};
use std::process::{Command, Stdio};
use std::time::SystemTime;

use anyhow::{Context, Result, bail};
use walkdir::WalkDir;

/// Ensure `<pkg>:exe:<exe>` is built and up to date with respect to `watch_paths`.
///
/// Uses double-checked locking on `dist-newstyle/.hs-run.lock` so concurrent invocations
/// (e.g. `process-compose` watchers or parallel agent commands) queue cleanly instead of
/// racing on `cabal build`.
pub fn ensure_cached_bin(
    root_dir: &Path,
    pkg: &str,
    exe: &str,
    watch_paths: &[PathBuf],
    watch_extensions: &[String],
) -> Result<PathBuf> {
    let ghc_ver = detect_ghc_version();

    // Fast path: binary exists and is fresh — no lock needed.
    if let Some(bin) = find_cached_bin(root_dir, pkg, exe, ghc_ver.as_deref())
        && !is_stale(&bin, watch_paths, watch_extensions)?
    {
        return Ok(bin);
    }

    // Slow path: acquire an exclusive lock around `cabal build`.
    let lock_file = acquire_build_lock(root_dir)?;

    // Re-check after acquiring the lock in case another process just finished building it.
    if let Some(bin) = find_cached_bin(root_dir, pkg, exe, ghc_ver.as_deref())
        && !is_stale(&bin, watch_paths, watch_extensions)?
    {
        drop(lock_file);
        return Ok(bin);
    }

    eprintln!("Building {pkg}:exe:{exe}...");
    let status = Command::new("cabal")
        .args(["build", "-v0", &format!("{pkg}:exe:{exe}")])
        .current_dir(root_dir)
        // Route cabal stdout to stderr so `--print-path` stays clean on stdout.
        .stdout(Stdio::from(std::io::stderr()))
        .status()
        .context("Failed to execute `cabal build`")?;

    if !status.success() {
        bail!("`cabal build -v0 {pkg}:exe:{exe}` failed with status {status}");
    }

    let bin = find_cached_bin(root_dir, pkg, exe, ghc_ver.as_deref())
        .with_context(|| format!("Failed to locate built binary for {pkg}:exe:{exe}"))?;

    // Bump the binary's mtime so a no-op cabal build doesn't re-trigger staleness next run.
    touch_mtime(&bin)?;

    // Lock is automatically released when `lock_file` is dropped here.
    drop(lock_file);
    Ok(bin)
}

/// Acquire an exclusive advisory lock (`flock`) on `dist-newstyle/.hs-run.lock`.
fn acquire_build_lock(root_dir: &Path) -> Result<File> {
    let dist_dir = root_dir.join("dist-newstyle");
    fs::create_dir_all(&dist_dir)
        .with_context(|| format!("Failed to create {}", dist_dir.display()))?;

    let lock_path = dist_dir.join(".hs-run.lock");
    let file = OpenOptions::new()
        .create(true)
        .write(true)
        .truncate(false)
        .open(&lock_path)
        .with_context(|| format!("Failed to open lock file {}", lock_path.display()))?;

    file.lock()
        .with_context(|| format!("Failed to acquire lock on {}", lock_path.display()))?;
    Ok(file)
}

/// Ask `ghc --numeric-version` for the active GHC version, if `ghc` is on `PATH`.
fn detect_ghc_version() -> Option<String> {
    let output = Command::new("ghc").arg("--numeric-version").output().ok()?;
    if !output.status.success() {
        return None;
    }
    let version = String::from_utf8(output.stdout).ok()?.trim().to_string();
    (!version.is_empty()).then_some(version)
}

/// Scan `dist-newstyle/build/<arch>/ghc-<ver>/<pkg>-*/x/<exe>/build/<exe>/<exe>` and return
/// the newest executable matching `ghc_ver` (or any `ghc-*` as a fallback).
pub fn find_cached_bin(
    root_dir: &Path,
    pkg: &str,
    exe: &str,
    ghc_ver: Option<&str>,
) -> Option<PathBuf> {
    let build_dir = root_dir.join("dist-newstyle").join("build");
    if !build_dir.is_dir() {
        return None;
    }

    if let Some(ver) = ghc_ver {
        let target_ghc_dir = format!("ghc-{ver}");
        if let Some(found) = scan_dist_build(&build_dir, pkg, exe, Some(&target_ghc_dir)) {
            return Some(found);
        }
    }

    scan_dist_build(&build_dir, pkg, exe, None)
}

fn scan_dist_build(
    build_dir: &Path,
    pkg: &str,
    exe: &str,
    exact_ghc_dir: Option<&str>,
) -> Option<PathBuf> {
    let pkg_prefix = format!("{pkg}-");
    let mut newest: Option<(PathBuf, SystemTime)> = None;

    for arch_entry in fs::read_dir(build_dir).ok()?.flatten() {
        let arch_path = arch_entry.path();
        if !arch_path.is_dir() {
            continue;
        }

        for ghc_entry in fs::read_dir(&arch_path).ok()?.flatten() {
            let ghc_name = ghc_entry.file_name();
            let Some(ghc_str) = ghc_name.to_str() else {
                continue;
            };
            let matches_ghc = match exact_ghc_dir {
                Some(expected) => ghc_str == expected,
                None => ghc_str.starts_with("ghc-"),
            };
            if !matches_ghc || !ghc_entry.path().is_dir() {
                continue;
            }

            for pkg_entry in fs::read_dir(ghc_entry.path()).ok()?.flatten() {
                let pkg_name = pkg_entry.file_name();
                let Some(pkg_str) = pkg_name.to_str() else {
                    continue;
                };
                if !pkg_str.starts_with(&pkg_prefix) {
                    continue;
                }

                let candidate = pkg_entry
                    .path()
                    .join("x")
                    .join(exe)
                    .join("build")
                    .join(exe)
                    .join(exe);

                if let Ok(meta) = fs::metadata(&candidate)
                    && meta.is_file()
                    && (meta.permissions().mode() & 0o111 != 0)
                    && let Ok(mtime) = meta.modified()
                    && newest.as_ref().is_none_or(|(_, best)| mtime > *best)
                {
                    newest = Some((candidate, mtime));
                }
            }
        }
    }

    newest.map(|(path, _)| path)
}

/// Return `true` if any watched source file has an mtime strictly newer than `bin`.
pub fn is_stale(bin: &Path, watch_paths: &[PathBuf], watch_extensions: &[String]) -> Result<bool> {
    let bin_mtime = fs::metadata(bin)
        .and_then(|m| m.modified())
        .with_context(|| format!("Failed to stat binary {}", bin.display()))?;

    for path in watch_paths {
        if !path.exists() {
            continue;
        }
        if path.is_file() {
            if file_newer_than(path, bin_mtime) {
                return Ok(true);
            }
            continue;
        }

        for entry in WalkDir::new(path).into_iter().filter_map(Result::ok) {
            if !entry.file_type().is_file() {
                continue;
            }
            let p = entry.path();
            let has_watched_ext = p
                .extension()
                .and_then(|e| e.to_str())
                .is_some_and(|ext| watch_extensions.iter().any(|w| w == ext));

            if has_watched_ext && file_newer_than(p, bin_mtime) {
                return Ok(true);
            }
        }
    }

    Ok(false)
}

fn file_newer_than(path: &Path, threshold: SystemTime) -> bool {
    fs::metadata(path)
        .and_then(|m| m.modified())
        .is_ok_and(|mtime| mtime > threshold)
}

fn touch_mtime(path: &Path) -> Result<()> {
    let file = OpenOptions::new()
        .write(true)
        .open(path)
        .with_context(|| format!("Failed to open {} to update mtime", path.display()))?;
    file.set_modified(SystemTime::now())
        .with_context(|| format!("Failed to update mtime on {}", path.display()))
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::time::Duration;
    use tempfile::TempDir;

    fn create_fake_exe(path: &Path, mtime: SystemTime) {
        fs::create_dir_all(path.parent().unwrap()).unwrap();
        let f = File::create(path).unwrap();
        let mut perms = f.metadata().unwrap().permissions();
        perms.set_mode(0o755);
        f.set_permissions(perms).unwrap();
        f.set_modified(mtime).unwrap();
    }

    #[test]
    fn finds_matching_ghc_version_binary_first() {
        let tmp = TempDir::new().unwrap();
        let now = SystemTime::now();
        let older = now - Duration::from_secs(60);

        let bin_910 = tmp
            .path()
            .join("dist-newstyle/build/x86_64-linux/ghc-9.10.1/tools-hs-0.1.0/x/my-exe/build/my-exe/my-exe");
        let bin_912 = tmp
            .path()
            .join("dist-newstyle/build/x86_64-linux/ghc-9.12.4/tools-hs-0.1.0/x/my-exe/build/my-exe/my-exe");

        // Even though 9.10 is newer, requesting 9.12.4 should pick 9.12.4.
        create_fake_exe(&bin_910, now);
        create_fake_exe(&bin_912, older);

        let found = find_cached_bin(tmp.path(), "tools-hs", "my-exe", Some("9.12.4"));
        assert_eq!(found, Some(bin_912));

        // Without a specific GHC version, it picks the newest one.
        let found_any = find_cached_bin(tmp.path(), "tools-hs", "my-exe", None);
        assert_eq!(found_any, Some(bin_910));
    }

    #[test]
    fn detects_staleness_for_watched_extensions_only() {
        let tmp = TempDir::new().unwrap();
        let now = SystemTime::now();
        let older = now - Duration::from_secs(60);

        let bin = tmp.path().join("bin");
        create_fake_exe(&bin, older);

        let src_dir = tmp.path().join("src");
        fs::create_dir_all(&src_dir).unwrap();

        // Unwatched extension should NOT mark the binary stale.
        let notes = src_dir.join("notes.txt");
        File::create(&notes).unwrap().set_modified(now).unwrap();

        let exts = vec!["hs".to_string(), "cabal".to_string()];
        assert!(!is_stale(&bin, std::slice::from_ref(&src_dir), &exts).unwrap());

        // Watched `.hs` file newer than `bin` SHOULD mark it stale.
        let hs = src_dir.join("Main.hs");
        File::create(&hs).unwrap().set_modified(now).unwrap();
        assert!(is_stale(&bin, std::slice::from_ref(&src_dir), &exts).unwrap());
    }
}
