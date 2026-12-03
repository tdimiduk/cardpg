use std::collections::BTreeMap;
use std::path::Path;
use std::process::Command;

/// Resolve any `(ENV_VAR, flake_attr)` pairs whose variable is unset or points to a
/// nonexistent file by invoking `nix build --no-link --print-out-paths`.
///
/// Returns `(key, value)` pairs to pass to `Command::envs`, avoiding `std::env::set_var`.
/// Mirrors the fallback previously in `scripts/design-viewer` for `CARDPG_MERMAID_JS`.
pub fn resolve_nix_env_hooks(
    root_dir: &Path,
    hooks: &BTreeMap<String, String>,
) -> Vec<(String, String)> {
    let mut resolved_vars = Vec::new();

    for (var_name, attr) in hooks {
        if let Ok(existing) = std::env::var(var_name)
            && !existing.is_empty()
            && Path::new(&existing).is_file()
        {
            continue;
        }

        // Convert ".#mermaid-js" -> "<root_dir>#mermaid-js", otherwise pass through as-is.
        let installable = match attr.strip_prefix(".#") {
            Some(fragment) => format!("{}#{fragment}", root_dir.display()),
            None => attr.clone(),
        };

        let output = Command::new("nix")
            .args(["build", "--no-link", "--print-out-paths", &installable])
            .output();

        if let Ok(out) = output
            && out.status.success()
            && let Ok(stdout) = String::from_utf8(out.stdout)
        {
            let resolved = stdout.trim();
            if !resolved.is_empty() && Path::new(resolved).is_file() {
                resolved_vars.push((var_name.clone(), resolved.to_string()));
            }
        }
    }

    resolved_vars
}
