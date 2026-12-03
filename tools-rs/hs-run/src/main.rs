mod cache;
mod config;
mod env_hooks;

use std::env;
use std::ffi::OsString;
use std::os::unix::process::CommandExt;
use std::path::Path;
use std::process::{Command, ExitCode};

use anyhow::{Context, Result, bail};

use crate::config::{CwdPolicy, Manifest, find_repo_root};

fn main() -> ExitCode {
    match run() {
        Ok(()) => ExitCode::SUCCESS,
        Err(err) => {
            eprintln!("hs-run: {err:#}");
            ExitCode::FAILURE
        }
    }
}

fn run() -> Result<()> {
    let root_dir = find_repo_root()?;
    let manifest = Manifest::load(&root_dir)?;

    let mut args = env::args_os();
    let argv0 = args.next().unwrap_or_else(|| OsString::from("hs-run"));

    // Support BusyBox/rustup-style symlink dispatch: if invoked via a symlink whose
    // basename matches a configured tool name, run that tool directly.
    let invoked_name = Path::new(&argv0)
        .file_name()
        .and_then(|n| n.to_str())
        .unwrap_or("hs-run");

    if invoked_name != "hs-run" && manifest.bins.contains_key(invoked_name) {
        let forwarded: Vec<OsString> = args.collect();
        return exec_tool(&root_dir, &manifest, invoked_name, &forwarded);
    }

    let Some(first) = args.next() else {
        print_usage(&manifest);
        bail!("missing tool name");
    };

    match first.to_str() {
        Some("-h" | "--help") => {
            print_usage(&manifest);
            Ok(())
        }
        Some("--list") => {
            for name in manifest.bins.keys() {
                println!("{name}");
            }
            Ok(())
        }
        Some("--print-path") => {
            let tool = args
                .next()
                .and_then(|s| s.into_string().ok())
                .context("Usage: hs-run --print-path <tool>")?;
            let bin = resolve_bin(&root_dir, &manifest, &tool)?;
            println!("{}", bin.display());
            Ok(())
        }
        Some(tool) => {
            let forwarded: Vec<OsString> = args.collect();
            exec_tool(&root_dir, &manifest, tool, &forwarded)
        }
        None => bail!("tool name is not valid UTF-8"),
    }
}

fn resolve_bin(root_dir: &Path, manifest: &Manifest, tool: &str) -> Result<std::path::PathBuf> {
    let spec = manifest.bins.get(tool).with_context(|| {
        let available: Vec<&str> = manifest.bins.keys().map(String::as_str).collect();
        format!(
            "Unknown tool '{tool}'. Available tools: {}",
            available.join(", ")
        )
    })?;

    let watch_paths = manifest.resolved_watch_paths(root_dir, spec)?;
    cache::ensure_cached_bin(
        root_dir,
        &spec.package,
        &spec.exe,
        &watch_paths,
        &manifest.watch_extensions,
    )
}

fn exec_tool(
    root_dir: &Path,
    manifest: &Manifest,
    tool: &str,
    forwarded_args: &[OsString],
) -> Result<()> {
    let spec = manifest
        .bins
        .get(tool)
        .with_context(|| format!("Unknown tool '{tool}'"))?;
    let bin = resolve_bin(root_dir, manifest, tool)?;

    let extra_env = env_hooks::resolve_nix_env_hooks(root_dir, &spec.nix_env);

    let mut cmd = Command::new(&bin);
    cmd.args(forwarded_args).envs(extra_env);
    if spec.cwd == CwdPolicy::Root {
        cmd.current_dir(root_dir);
    }

    // `exec` replaces the current process image (Unix execvp), preserving TTY,
    // signals, and exit code with zero lingering wrapper process.
    let err = cmd.exec();
    Err(err).with_context(|| format!("Failed to exec {}", bin.display()))
}

fn print_usage(manifest: &Manifest) {
    eprintln!("Usage:");
    eprintln!("  hs-run <tool> [args...]        Build if stale and exec <tool>");
    eprintln!("  hs-run --print-path <tool>     Build if stale and print binary path");
    eprintln!("  hs-run --list                  List configured tools");
    eprintln!();
    eprintln!("Configured tools:");
    for (name, spec) in &manifest.bins {
        eprintln!("  {name:<22} ({}:exe:{})", spec.package, spec.exe);
    }
}
