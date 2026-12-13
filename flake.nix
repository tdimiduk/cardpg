{
  nixConfig = {
    extra-substituters = [
      "https://cache.iog.io"
      "https://nixcache.reflex-frp.org"
    ];
    extra-trusted-public-keys = [
      "hydra.iohk.io:f/Ea+s+dFdN+3Y/G+FDgSq+a5NEWhJGzdjvKNGv0/EQ="
      "ryantrinkle.com-1:JJiAKaRv9mWgpVAz8dwewnZe0AzzEAzPkagE9SP5NWI="
    ];
  };
  inputs = {
    haskellNix.url = "github:input-output-hk/haskell.nix";
    nixpkgs.follows = "haskellNix/nixpkgs-unstable";
    nixpkgs-tools.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    hackage = {
      url = "github:input-output-hk/hackage.nix";
      flake = false;
    };
    stackage = {
      url = "github:input-output-hk/stackage.nix";
      flake = false;
    };
    pre-commit-hooks.url = "github:cachix/git-hooks.nix";
  };

  outputs = inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ inputs.pre-commit-hooks.flakeModule ];
      systems = [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" "x86_64-darwin" ];

      perSystem = { config, self', pkgs, system, ... }:
        let
          # Haskell.nix pkgs
          hpkgs = import inputs.nixpkgs {
            inherit system;
            overlays = [ inputs.haskellNix.overlay ];
            inherit (inputs.haskellNix) config;
          };

          # Fresh nixpkgs-unstable for fast-moving non-Haskell / Rust tooling
          pkgsTools = import inputs.nixpkgs-tools {
            inherit system;
          };

          # Shared project configuration
          # We clean git tracked files and apply a custom source filter to prevent non-Haskell files 
          # (like templates, static assets, docs, and notes) from invalidating the Nix build cache.
          projectSrc = pkgs.lib.cleanSourceWith {
            src = hpkgs.haskell-nix.haskellLib.cleanGit {
              name = "cardpg";
              src = ./.;
            };
            filter = name: type:
              let baseName = baseNameOf name; in
              # Exclude directories that do not contain code compiled by Nix/cabal
              !(type == "directory" && (
                baseName == "docs" ||
                baseName == "design" ||
                baseName == "deploy" ||
                (baseName == "static" && !(pkgs.lib.hasSuffix "client/static" name)) ||
                baseName == "tests" ||
                baseName == ".agent" ||
                baseName == "tools-rs"
              )) &&
              # Exclude flake files to prevent re-evaluation compilation of the dev shell
              !(baseName == "flake.nix" || baseName == "flake.lock" || baseName == "README.md");
          };

          # SHA256 hashes for git dependencies in cabal.project
          commonSha256map = {
            "https://github.com/obsidiansystems/beam-automigrate.git"."3933b82b8affc1192638ab84fd3844991195b9cc" =
              "0fhwh5cy8h2z6mhkklym09njpw2mgz3ljg1pwp8gyfc46ksf2hrs";
            "https://github.com/reflex-frp/reflex-dom.git"."97f08ae82335b9645ffd9ca89bf1187033265a9f" =
              "0ryba2jpflh0hlq23sn53d95dyxjdbhdjj63vaj5qzbln0rrg023";
            "https://github.com/ghcjs/jsaddle.git"."0fb7260ad02592546c9f180078d770256fb1f0f6" =
              "0hcfyii6s7qb67rp2ixklk5n18lpl558fzm5gx5cd1hzjkxyaiar";
            "https://github.com/reflex-frp/reflex-gadt-api.git"."45dcf247ba90490bd1d88c7a714a156e2051f109" =
              "1hil1vlm6cs4lbdxwgb3av8568zv2x752xcb5p087sb28ik6j88b";
          };

          # Pin hackage/stackage inputs for reproducibility
          commonInputMap = {
            "https://input-output-hk.github.io/hackage.nix" = inputs.hackage;
            "https://input-output-hk.github.io/stackage.nix" = inputs.stackage;
          };

          # Helper to create haskell.nix projects with shared config
          mkProject = hpkgs': hpkgs'.haskell-nix.project {
            src = projectSrc;
            compiler-nix-name = "ghc9124";
            sha256map = commonSha256map;
            inputMap = commonInputMap;
            modules = [{
              # Enable parallel compilation for all local packages
              packages = {
                core.ghcOptions = [ "-j" "+RTS" "-A128m" "-n4m" "-RTS" "-fexpose-all-unfoldings" "-fspecialise-aggressively" ];
                api.ghcOptions = [ "-j" "+RTS" "-A128m" "-n4m" "-RTS" "-fexpose-all-unfoldings" ];
                server.ghcOptions = [ "-j" "+RTS" "-A128m" "-n4m" "-RTS" ];
                client.ghcOptions = [ "-j" "+RTS" "-A128m" "-n4m" "-RTS" "-O2" "-fexpose-all-unfoldings" "-fspecialise-aggressively" ];
                reflex-atomic-css.ghcOptions = [ "-j" "+RTS" "-A128m" "-n4m" "-RTS" ];
              };
            }];
          };

          # Native project (for server, tools, native reflex client)
          project = mkProject hpkgs;

          # JavaScript cross-compilation project (for web frontend)
          # Note: GHC 9.12 GHCJS is not in public caches - run `root-ghcjs` after first build
          projectJS = mkProject hpkgs.pkgsCross.ghcjs;

          # Pinned Mermaid.js UMD bundle for offline diagram rendering in design-viewer
          mermaidJs = pkgs.fetchurl {
            url = "https://cdn.jsdelivr.net/npm/mermaid@11.12.2/dist/mermaid.min.js";
            hash = "sha256-0IMKbAVUbp7bj+IKj1RfPg3HxMMTTVhLrZwTqZ16ceA=";
          };

        in
        {

          # Formatter for `nix fmt` - only formats main project files
          # (excludes scratch/ and other temporary files)
          formatter = pkgs.writeShellScriptBin "nixpkgs-fmt" ''
            ${pkgs.nixpkgs-fmt}/bin/nixpkgs-fmt \
              flake.nix \
              deploy/*.nix \
              tools/*.nix \
              "$@"
          '';

          # Checks for CI (`nix flake check`)
          checks = {
            # Uncomment when tests are stable:
            # core-test = project.core.checks.core-test;
            # server-test = project.server.checks.server-test;
          };

          # Deployable Packages
          packages = {
            default = self'.packages.cardpg-server-wrapped;

            # Raw server executable from haskell.nix
            cardpg-server-raw = project.server.components.exes.server;

            # Audit Index CLI
            inherit (project.tools-hs.components.exes) audit-index;

            # Cached Haskell binary runner (Rust)
            hs-run = pkgsTools.rustPlatform.buildRustPackage {
              pname = "hs-run";
              version = "0.1.0";
              src = ./tools-rs/hs-run;
              cargoLock.lockFile = ./tools-rs/hs-run/Cargo.lock;
            };

            # Pinned Mermaid.js bundle for design-viewer
            mermaid-js = mermaidJs;

            # Design Viewer (wrapped with pinned mermaid.min.js)
            design-viewer = pkgs.runCommand "cardpg-design-viewer"
              {
                buildInputs = [ pkgs.makeWrapper ];
              } ''
              mkdir -p $out/bin
              makeWrapper ${project.tools-hs.components.exes.design-viewer}/bin/design-viewer $out/bin/design-viewer \
                --set CARDPG_MERMAID_JS "${mermaidJs}"
            '';

            # Reflex Client (Native)
            reflex-client-native = project.client.components.exes.client;

            # Reflex Client (JS) 
            reflex-client-js = projectJS.client.components.exes.client;

            # Production bundle for Reflex Client (JS + CSS + HTML)
            reflex-client-prod = pkgs.runCommand "reflex-client-prod" { buildInputs = [ pkgs.pandoc ]; } ''
              mkdir -p $out
              
              # Copy JS and strip shebang
              tail -n +2 ${self'.packages.reflex-client-js}/bin/client > $out/all.js
              
              # Copy static assets (excluding template)
              cp -r ${./client/static}/* $out/ || true
              chmod -R +w $out
              rm -f $out/rules-template.html
              
              # Generate atomic.css dynamically using gen-css
              mkdir -p temp
              cd temp
              cp -r ${./client} ./client
              chmod -R +w ./client
              ${project.reflex-atomic-css.components.exes.gen-css}/bin/gen-css
              cp client/static/atomic.css $out/atomic.css

              # Export glossary JSON and build AST JSON
              export LANG=C.UTF-8
              export LC_ALL=C.UTF-8
              ${project.tools-hs.components.exes.keyword-mod}/bin/keyword-mod export-glossary --input ${./design/rules/keyword-glossary.md} --output $out/glossary.json
              pandoc -f markdown+wikilinks_title_after_pipe ${./design/rules/core.md} -t json -o $out/rules.json
              pandoc -f markdown+wikilinks_title_after_pipe ${./design/rules/keyword-glossary.md} -t json -o $out/glossary-ast.json
              pandoc -f markdown+wikilinks_title_after_pipe ${./design/rules/colors-of-action.md} -t json -o $out/colors.json
              pandoc -f markdown+wikilinks_title_after_pipe ${./design/rules/reading-the-cards.md} -t json -o $out/reading-the-cards.json

              # Export card catalog JSON for rules embeds and hover popups
              ln -s ${self'.packages.game-data}/data ./data
              ${project.client.components.exes.cardpg-static}/bin/cardpg-static export-cards --output $out/cards.json

              # Run cardpg-static rules to generate static documentation HTML
              ${project.client.components.exes.cardpg-static}/bin/cardpg-static rules --output-dir $out --no-snapshot
            '';


            # GHC JS cross-compiler - run `root-ghcjs` to protect from GC
            js-ghc = projectJS.pkg-set.config.ghc.package;

            # Wrapped server with data paths
            cardpg-server-wrapped = pkgs.runCommand "cardpg-server"
              {
                buildInputs = [ pkgs.makeWrapper pkgs.removeReferencesTo ];
              } ''
              mkdir -p $out/bin
              cp ${self'.packages.cardpg-server-raw}/bin/server $out/bin/cardpg-server
             
              # Gargoyle library is statically linked, but its package path in the binary
              # drags in the entire GHC/LLVM/GCC toolchain (5GB+). We strip these references
              # as they are not needed at runtime.
              remove-references-to -t ${project.hsPkgs.gargoyle-postgresql-nix.components.library} $out/bin/cardpg-server
              remove-references-to -t ${project.pkg-set.config.ghc.package} $out/bin/cardpg-server
              remove-references-to -t ${self'.packages.cardpg-server-raw} $out/bin/cardpg-server

              wrapProgram $out/bin/cardpg-server \
                --set CARDPG_CARDS_DIR "${self'.packages.game-data}/data/cards" \
                --set CARDPG_SCENARIO_FILE "${self'.packages.game-data}/data/scenarios/starter.yaml"
            '';

            game-data = pkgs.runCommand "cardpg-game-data" { } ''
              mkdir -p $out/data/scenarios
              mkdir -p $out/data/cards
              cp -r ${./data}/scenarios/* $out/data/scenarios/
              cp -r ${./data}/cards/* $out/data/cards/
            '';

            bundle = pkgs.runCommand "cardpg-release" { } ''
              mkdir -p $out/backend
              mkdir -p $out/frontend

              cp -r ${self'.packages.cardpg-server-wrapped}/* $out/backend/
              cp -r ${self'.packages.reflex-client-prod}/* $out/frontend/
            '';

            pre-commit-hooks = config.pre-commit.settings.package;
            pre-commit-config = config.pre-commit.settings.configFile;
          };

          # Pre-commit hooks configuration
          pre-commit.settings = {
            excludes = [
              "data/cards/.*"
              "design/research/reports/.*"
              "design/.*\\.ya?ml$"
              "client/static/.*"
              "export/.*"
              "core/src/Core/Glossary/Generated\\.hs$"
            ];
            hooks = {
              fourmolu.enable = true;
              hlint.enable = true;
              cabal-fmt.enable = true;
              oxfmt = {
                enable = true;
                name = "oxfmt";
                entry = "${pkgsTools.oxfmt}/bin/oxfmt --write --no-error-on-unmatched-pattern";
                files = "\\.(md|markdown|json|jsonc|ya?ml|css|scss|html|js|jsx|ts|tsx|mjs|cjs)$";
              };
              shellcheck.enable = true;
              nixpkgs-fmt.enable = true;
              deadnix.enable = true;
              statix.enable = true;
              audit-index = {
                enable = true;
                name = "audit-index";
                entry = "./scripts/audit-index";
                files = "^(design/|tools-hs/)";
                pass_filenames = false;
              };
            };
          };

          # Development shell using haskell.nix - guarantees correct GHC 9.12
          devShells.default = project.shellFor {
            name = "cardpg-dev";

            packages = p: [
              p.core
              p.server
              p.api
              p.client
              p.reflex-atomic-css
              p.tools-hs
            ];

            withHoogle = true;

            # Tools built with the project's GHC
            tools = {
              cabal = "latest";
              haskell-language-server = "latest";
              hlint = "latest";
              fourmolu = "latest";
              ghcid = "latest";
              apply-refact = "latest";
              weeder = "latest";
              hoogle = "latest";
            };

            # Additional packages from nixpkgs (not GHC-dependent)
            buildInputs = [
              pkgs.process-compose
              pkgs.haskellPackages.cabal-fmt # cabal-fmt doesn't support GHC 9.12 yet
              pkgs.nodejs
              pkgsTools.oxfmt
              pkgs.git
              pkgs.rsync
              pkgs.openssh
              (pkgs.python3.withPackages (ps: [
                ps.pypdf
                ps.beautifulsoup4
                ps.trafilatura
                ps.pyyaml
              ])) # for run-client http server and research document extraction
              pkgs.poppler-utils
              pkgs.jq
              pkgs.ghciwatch
              pkgs.watchexec
              pkgs.caddy
              pkgs.postgresql
              pkgs.pkg-config
              self'.packages.hs-run
              pkgsTools.cargo
              pkgsTools.rustc
              pkgsTools.rustfmt
              pkgsTools.clippy
              pkgsTools.rust-analyzer
              config.pre-commit.settings.package # pre-commit hooks
            ] ++ pkgs.lib.optionals pkgs.stdenv.isLinux [
              pkgs.playwright-test
            ];

            # Development shell setup
            shellHook = ''
              echo "CardPG Development Shell (GHC 9.12)"
              
              # Add project scripts to PATH
              export PATH="$PWD/scripts:$PATH"

              # Pinned Mermaid.js bundle for offline rendering in design-viewer
              export CARDPG_MERMAID_JS="${mermaidJs}"
              
              # Install pre-commit hooks
              ${config.pre-commit.settings.installationScript}
              


              # npm install if needed for client (Browser Sync)
              if [ -f client/package.json ]; then
                if [ ! -d client/node_modules ] || \
                   [ client/package.json -nt client/node_modules ]; then
                  echo "Installing client dependencies..."
                  (cd client && npm install)
                fi
              fi

              # Warn about GC rooting for GHCJS compiler
              GC_ROOT="/nix/var/nix/gcroots/per-user/$USER/cardpg-ghcjs"
              EXPECTED_PATH="${builtins.unsafeDiscardStringContext self'.packages.js-ghc.outPath}"
              EXPECTED_NAME="${self'.packages.js-ghc.name}"

              if [ ! -L "$GC_ROOT" ]; then
                echo ""
                echo "⚠️  GHCJS cross-compiler is NOT GC-protected!"
                echo "   GC root does not exist."
                echo "   Run: root-ghcjs"
                echo ""
              elif [ "$(readlink -f "$GC_ROOT")" != "$EXPECTED_PATH" ]; then
                echo ""
                echo "⚠️  GHCJS cross-compiler GC root is OUTDATED!"
                echo "   Current root: $(readlink -f "$GC_ROOT")"
                echo "   Expected:     $EXPECTED_PATH ($EXPECTED_NAME)"
                echo "   Run: root-ghcjs"
                echo ""
              fi

              echo ""
              echo "Available commands: gen-types, deploy-prod, run-client, root-ghcjs, hoogle-server"

              # Playwright Configuration
              ${pkgs.lib.optionalString pkgs.stdenv.isLinux ''
              export PLAYWRIGHT_BROWSERS_PATH="${pkgs.playwright-driver.browsers}"
              export PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1
              ''}
            '';
          };

          # Lightweight dev shell for Rust & formatting tools (does not evaluate haskell.nix)
          devShells.rust = pkgsTools.mkShell {
            name = "cardpg-rust-tools";
            buildInputs = [
              pkgsTools.cargo
              pkgsTools.rustc
              pkgsTools.rustfmt
              pkgsTools.clippy
              pkgsTools.rust-analyzer
              pkgsTools.oxfmt
            ];
          };
        };
    };
}
