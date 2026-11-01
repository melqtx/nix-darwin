{ pkgs }:

let
  toolchain = import ./toolchain.nix { inherit pkgs; };
in
pkgs.mkShell {
  packages = [
    toolchain.jdk
    toolchain.gradle
    pkgs.jdt-language-server
    pkgs.google-java-format
  ];
  JAVA_HOME = "${toolchain.jdk}";
}
