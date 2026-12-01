{
  # Pinned to nixos-26.05. To update: pick a new commit, then get its hash with
  #   nix-prefetch-url --unpack https://github.com/NixOS/nixpkgs/archive/<commit>.tar.gz
  pkgs ? import (fetchTarball {
    url = "https://github.com/NixOS/nixpkgs/archive/1bc55b9def8165e82073919945c3239903fe4dc2.tar.gz";
    sha256 = "1csnzj9gyjz25xbmmmqvgm8pbkn681by405wqm3xlzasxd0rlrhg";
  }) {},
}:

let
  projectName = "maze";
in
pkgs.mkShellNoCC {
  name = "${projectName}-dev";

  nativeBuildInputs = with pkgs; [
    zig # compiler + build system (0.16.0 on this pin)
    zls # Zig language server; must match the zig version
    lldb # debugger with good Zig support
  ];

  shellHook = ''
    echo "Nix environment for ${projectName} is ready! ($(zig version))"
  '';
}
