{
  nixpkgsLib,
  module,
  status,
  export,
}:
let
  lib = import nixpkgsLib;
  mixer = lib.head (lib.attrValues (lib.importJSON status).mixers);
  exported = import export;

  evaluated = lib.evalModules {
    modules = [
      module
      {
        options = lib.genAttrs [ "assertions" "systemd" ] (_: lib.mkOption { type = lib.types.anything; });
        config = {
          _module.args.pkgs = { };
          programs.goxlr = exported;
        };
      }
    ];
  };

  accepted = builtins.intersectAttrs exported evaluated.config.programs.goxlr;

  # why: goxlr-client turns the percentage into a level with this integer division
  bleepLevel = 34 * exported.bleepVolume / 100 - 34;

  # why: the script prints null or an empty string for a field the status does not have
  unread = lib.concatLists (
    lib.mapAttrsToListRecursive (
      path: value: lib.optional (value == null || value == "") (lib.showOption path)
    ) exported
  );

  problems =
    map (failed: failed.message) (
      lib.filter (assertion: !assertion.assertion) evaluated.config.assertions
    )
    ++ lib.optional (
      bleepLevel != mixer.levels.bleep
    ) "bleepVolume sets the level ${toString bleepLevel}, the mixer has ${toString mixer.levels.bleep}"
    ++ map (name: "export-config.sh finds nothing in the status for ${name}") unread;
in
lib.deepSeq accepted (lib.throwIf (problems != [ ]) (lib.concatStringsSep "\n" problems) accepted)
