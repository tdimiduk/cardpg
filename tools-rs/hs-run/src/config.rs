use std::collections::BTreeMap;
use std::fs;
use std::path::{Path, PathBuf};

use anyhow::{Context, Result, bail};
use serde::Deserialize;

/// Relative path from the repository root to the binary manifest.
pub const MANIFEST_REL_PATH: &str = "scripts/hs-bins.toml";

/// Top-level manifest parsed from `scripts/hs-bins.toml`.
#[derive(Debug, Deserialize)]
pub struct Manifest {
    /// File extensions checked for mtime staleness (e.g. `["hs", "cabal", "css", "js"]`).
    #[serde(default = "default_watch_extensions")]
    pub watch_extensions: Vec<String>,

    /// Named reusable lists of paths (relative to repo root).
    #[serde(default)]
    pub watch_groups: BTreeMap<String, Vec<String>>,

    /// Map from CLI tool name (e.g. `"audit-index"`) to its build & execution config.
    pub bins: BTreeMap<String, BinSpec>,
}

/// Configuration for a single cached Haskell executable.
#[derive(Debug, Deserialize)]
pub struct BinSpec {
    /// Cabal package name (e.g. `"tools-hs"`).
    pub package: String,

    /// Cabal executable component name (e.g. `"audit-index"`).
    pub exe: String,

    /// Names of entries in `[watch_groups]` to include.
    #[serde(default)]
    pub watch_groups: Vec<String>,

    /// Additional paths (relative to repo root) specific to this executable.
    #[serde(default)]
    pub watch_paths: Vec<String>,

    /// Working directory policy when executing the binary.
    #[serde(default)]
    pub cwd: CwdPolicy,

    /// Optional environment variables resolved via `nix build --no-link --print-out-paths`
    /// if unset or pointing to a missing file (e.g. `CARDPG_MERMAID_JS = ".#mermaid-js"`).
    #[serde(default)]
    pub nix_env: BTreeMap<String, String>,
}

#[derive(Debug, Default, Clone, Copy, PartialEq, Eq, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum CwdPolicy {
    /// Keep the caller's current working directory.
    #[default]
    Inherit,
    /// `cd` to the repository root before executing.
    Root,
}

fn default_watch_extensions() -> Vec<String> {
    ["hs", "cabal", "css", "js"]
        .into_iter()
        .map(String::from)
        .collect()
}

impl Manifest {
    /// Load and parse `scripts/hs-bins.toml` from the given repository root.
    pub fn load(root_dir: &Path) -> Result<Self> {
        let path = root_dir.join(MANIFEST_REL_PATH);
        let raw = fs::read_to_string(&path)
            .with_context(|| format!("Failed to read manifest at {}", path.display()))?;
        toml::from_str(&raw)
            .with_context(|| format!("Failed to parse TOML manifest at {}", path.display()))
    }

    /// Resolve all watch paths for a given binary (expanding `watch_groups` and appending
    /// `cabal.project` if present).
    pub fn resolved_watch_paths(&self, root_dir: &Path, spec: &BinSpec) -> Result<Vec<PathBuf>> {
        let mut paths = Vec::new();

        for group in &spec.watch_groups {
            let group_paths = self
                .watch_groups
                .get(group)
                .with_context(|| format!("Unknown watch_group '{group}' in {MANIFEST_REL_PATH}"))?;
            for rel in group_paths {
                paths.push(root_dir.join(rel));
            }
        }

        for rel in &spec.watch_paths {
            paths.push(root_dir.join(rel));
        }

        // Always watch `cabal.project` if present so dependency/plan tweaks trigger a rebuild.
        let cabal_project = root_dir.join("cabal.project");
        if cabal_project.exists() {
            paths.push(cabal_project);
        }

        Ok(paths)
    }
}

/// Locate the repository root by checking `CARDPG_ROOT` first, then walking upward from
/// the current working directory until `scripts/hs-bins.toml` is found.
pub fn find_repo_root() -> Result<PathBuf> {
    if let Ok(explicit) = std::env::var("CARDPG_ROOT") {
        let path = PathBuf::from(&explicit);
        if path.join(MANIFEST_REL_PATH).is_file() {
            return Ok(path);
        }
        bail!("CARDPG_ROOT={explicit} does not contain {MANIFEST_REL_PATH}");
    }

    let cwd = std::env::current_dir().context("Failed to read current working directory")?;
    for ancestor in cwd.ancestors() {
        if ancestor.join(MANIFEST_REL_PATH).is_file() {
            return Ok(ancestor.to_path_buf());
        }
    }

    bail!(
        "Could not locate repository root containing {MANIFEST_REL_PATH} from {}",
        cwd.display()
    )
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn parses_manifest_and_expands_watch_groups() {
        let toml_str = r#"
            [watch_groups]
            core = ["core/src", "core/core.cabal"]

            [bins.my-tool]
            package = "tools-hs"
            exe = "my-tool"
            watch_groups = ["core"]
            watch_paths = ["tools-hs/app/my-tool"]
            cwd = "root"
            nix_env = { FOO = ".#foo" }
        "#;

        let manifest: Manifest = toml::from_str(toml_str).unwrap();
        let spec = &manifest.bins["my-tool"];
        assert_eq!(spec.package, "tools-hs");
        assert_eq!(spec.cwd, CwdPolicy::Root);
        assert_eq!(spec.nix_env.get("FOO").map(String::as_str), Some(".#foo"));

        let root = Path::new("/repo");
        let paths = manifest.resolved_watch_paths(root, spec).unwrap();
        assert_eq!(
            paths,
            vec![
                PathBuf::from("/repo/core/src"),
                PathBuf::from("/repo/core/core.cabal"),
                PathBuf::from("/repo/tools-hs/app/my-tool"),
            ]
        );
    }

    #[test]
    fn errors_on_unknown_watch_group() {
        let toml_str = r#"
            [bins.broken]
            package = "p"
            exe = "e"
            watch_groups = ["nonexistent"]
        "#;
        let manifest: Manifest = toml::from_str(toml_str).unwrap();
        let err = manifest
            .resolved_watch_paths(Path::new("/repo"), &manifest.bins["broken"])
            .unwrap_err();
        assert!(err.to_string().contains("nonexistent"));
    }
}
