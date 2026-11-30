# Repo hygiene checks (Snowfall auto-discovers checks/<name>/default.nix).
{
  pkgs,
  lib,
  inputs,
  namespace,
  ...
}:

let
  self = inputs.self;
  packages = import (self + /lib/packages.nix) { inherit lib; };
  caches = import (self + /lib/caches.nix) { inherit lib; };

  moduleRoots = [
    (self + /modules/nixos)
    (self + /modules/home)
  ];

  moduleDirs = lib.concatMap (
    root: map (n: root + "/${n}") (builtins.attrNames (builtins.readDir root))
  ) moduleRoots;

  # cli/ and packages/ are orchestrators (submodules / groups); no single default
  # is required beyond what they already ship.
  missingDefault = lib.filter (
    dir:
    let
      name = baseNameOf dir;
      exempt = name == "cli" || name == "packages";
    in
    !exempt && !builtins.pathExists (dir + "/default.nix")
  ) moduleDirs;

  allOn = lib.genAttrs packages.packageGroupNames (_: true);
  togglesOk = packages.packageGroupsFromToggles allOn;
  togglesRejectUnknown = builtins.tryEval (
    packages.packageGroupsFromToggles { this-group-does-not-exist = true; }
  );

  # Fail at eval time so `nix flake check` never builds a green stub.
  assertions =
    assert missingDefault == [ ] || throw "modules missing default.nix: ${lib.concatStringsSep ", " missingDefault}";
    assert builtins.length caches.binaryCaches.substituters
      == builtins.length caches.binaryCaches.trustedPublicKeys
    || throw "lib/caches.nix: substituters/trustedPublicKeys length mismatch";
    assert togglesOk != { } || throw "packageGroupsFromToggles returned empty";
    assert !togglesRejectUnknown.success
    || throw "packageGroupsFromToggles must reject unknown group names";
    assert namespace == "mine" || throw "expected namespace mine";
    null;
in
pkgs.writeText "flake-invariants-${namespace}" ''
  ok
  # ${toString assertions}
  package groups: ${toString (builtins.length packages.packageGroupNames)}
  caches: ${lib.concatStringsSep " " caches.binaryCaches.substituters}
''
