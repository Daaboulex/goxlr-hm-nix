{
  description = "GoXLR Utility Home Manager module — declarative mixer configuration via goxlr-client";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    std = {
      url = "github:Daaboulex/nix-packaging-standard/release";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.git-hooks.follows = "git-hooks";
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      imports = [
        inputs.std.flakeModules.base
        {
          perSystem.std.option-reference = {
            "Home Manager module" = ./module.nix;
          };
        }
      ];

      perSystem =
        { system, ... }:
        {
          checks.module-eval = inputs.std.lib.homeModuleCheck {
            inherit (inputs) nixpkgs home-manager;
            inherit system;
            module = ./module.nix;
            config.programs.goxlr = import ./tests/every-option.nix;
          };

          checks.apply-commands-parse =
            let
              pkgs = inputs.nixpkgs.legacyPackages.${system};
              home = inputs.home-manager.lib.homeManagerConfiguration {
                inherit pkgs;
                modules = [
                  ./module.nix
                  {
                    home = {
                      username = "ci";
                      homeDirectory = "/home/ci";
                      stateVersion = "24.05";
                    };
                    programs.goxlr = import ./tests/every-option.nix;
                  }
                ];
              };
            in
            pkgs.runCommand "goxlr-apply-commands-parse" { nativeBuildInputs = [ pkgs.goxlr-utility ]; } ''
              seen=0
              while IFS= read -r command; do
                seen=$((seen + 1))
                status=0
                eval "$command" >/dev/null 2>refusal || status=$?
                if [ "$status" -eq 2 ]; then
                  echo "goxlr-client refuses a command the module generates: $command" >&2
                  cat refusal >&2
                  exit 1
                fi
              done < <(sed -n 's/ || { .*//; /^goxlr-client /p' ${toString home.config.systemd.user.services.goxlr-apply.Service.ExecStart})
              if [ "$seen" -eq 0 ]; then
                echo "the apply script holds no goxlr-client command" >&2
                exit 1
              fi
              echo "$seen commands parsed" >$out
            '';

          checks.export-fits-module =
            let
              pkgs = inputs.nixpkgs.legacyPackages.${system};
              nixpkgsLib = builtins.path {
                name = "nixpkgs-lib";
                path = inputs.nixpkgs + "/lib";
              };
            in
            pkgs.runCommand "goxlr-export-fits-module"
              {
                nativeBuildInputs = [
                  pkgs.jq
                  pkgs.nix
                  (pkgs.writeShellScriptBin "goxlr-client" "cat ${./tests/status.json}")
                ];
              }
              ''
                bash ${./export-config.sh} >export.nix
                nix-instantiate --store "$PWD/store" --eval --strict --json ${./tests/evaluate-export.nix} \
                  --arg nixpkgsLib ${nixpkgsLib} \
                  --arg module ${./module.nix} \
                  --arg status ${./tests/status.json} \
                  --arg export ./export.nix >$out
              '';
        };

      flake.homeModules.default = import ./module.nix;
      flake.homeModules.goxlr = import ./module.nix;
    };
}
