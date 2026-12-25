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

  refusals = map (failed: failed.message) (
    lib.filter (assertion: !assertion.assertion) evaluated.config.assertions
  );
  accepted = builtins.intersectAttrs exported evaluated.config.programs.goxlr;

  # why: goxlr-client turns the percentage into a level with this integer division
  bleepLevel = 34 * exported.bleepVolume / 100 - 34;
in
lib.throwIf (refusals != [ ]) (lib.concatStringsSep "\n" refusals) (
  lib.deepSeq accepted (
    lib.throwIf (bleepLevel != mixer.levels.bleep)
      "bleepVolume ${toString exported.bleepVolume} sets the level ${toString bleepLevel}, the mixer has ${toString mixer.levels.bleep}"
      accepted
  )
)
