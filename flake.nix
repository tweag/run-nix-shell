{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    flake-utils.url = "github:numtide/flake-utils";
    # Library for working with tools that need default.nix and shell.nix.
    # https://nixos.wiki/wiki/Flakes#Using_flakes_with_stable_Nix
    # used in tests/integration_tests/shell.nix
    flake-compat = {
      url = "github:NixOS/flake-compat";
      flake = false;
    };
  };
  outputs =
    { nixpkgs, flake-utils, ... }:
    # For every platform that Nix supports, we ...
    flake-utils.lib.eachDefaultSystem (
      system:
      # ... get the package set for this particular platform ...
      let
        pkgs = import nixpkgs { inherit system; };
        bazel = pkgs.bazel_9;
      in
      {
        # ... and define a development shell for it ...
        devShells.default =
          with pkgs;
          mkShell {
            # BEGIN Config to build with Bazel 9
            env = {
              # do not use Xcode on macOS
              BAZEL_USE_CPP_ONLY_TOOLCHAIN = "1";
              # for nixpkgs cc wrappers, select C++ explicitly (see https://github.com/NixOS/nixpkgs/issues/150655)
              BAZEL_CXXOPTS = "-x:c++";
              USE_BAZEL_VERSION = bazel.version;
            };
            buildInputs = lib.optional pkgs.stdenv.isDarwin darwin.cctools;
            # END Config to build Bazel 9
            # Name for the shell
            name = "run_nix_shell_shell";
            # ... which makes available the following dependencies,
            packages = [
              bazel
              bazel-buildtools
              cacert
              gcc
              nix
              git
              openssh
            ];
          };
      }
    );
}
