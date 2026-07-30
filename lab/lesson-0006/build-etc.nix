let
  evaluatedSystem = import <nixpkgs/nixos> {
    configuration = ../lesson-0005/configuration.nix;
  };
in
evaluatedSystem.config.system.build.etc
