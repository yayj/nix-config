inputs:
with inputs; let
  defaultUser = "matt";
  dSys = ["aarch64-darwin" "x86_64-darwin"];
in {
  buildEnv = hostname: {
    system,
    modules,
    ...
  }: let
    emacsWithPkgs = pkgs.emacs.pkgs.withPackages (epkgs:
      with epkgs; [
        ace-window
        aggressive-indent
        command-log-mode
        company
        counsel
        doom-modeline
        eglot
        format-all
        ghostel
        ivy
        ivy-rich
        just-mode
        magit
        markdown-mode
        nerd-icons
        nix-mode
        projectile
        solarized-theme
        swiper
        treesit-auto
        treesit-fold
        treesit-grammars.with-all-grammars
        which-key
      ]);
    isDarwin = builtins.elem system dSys;
  in
    pkgs.buildEnv {
      name = "${hostname}-env";
      paths = with pkgs;
        [
          bat
          btop
          diff-so-fancy
          fastfetch
          fd
          fzf
          just
          p7zip
          rsync
          stow
          tree
          tshark
        ]
        ++ lib.optionals (builtins.elem "dev" modules) (
          [
            cmake
            ninja
          ]
          ++ lib.optionals (!isDarwin) [
            gcc
            gnumake
            patchelf
          ]
        )
        ++ lib.optionals (builtins.elem "emacs" modules) (
          [
            alejandra
            cmake-format
            emacsWithPkgs
            prettier
          ]
          ++ lib.optionals (!isDarwin) [clang-tools]
        )
        ++ lib.optionals (builtins.elem "server" modules) [
          file
          git
          netcat-openbsd
          nettools
          tmux
          zsh
        ]
        ++ lib.optionals isDarwin [mas];
    };
  mkDarwin = hostname: {
    modules,
    system,
    username ? defaultUser,
  }: let
    darwinLib =
      if system == "x86_64-darwin"
      then nix-darwin-old.lib
      else nix-darwin.lib;
  in
    darwinLib.darwinSystem {
      specialArgs = {
        inherit inputs username hostname modules system;
      };
      modules = [./darwin];
    };

  mkNixos = hostname: {
    system,
    username ? defaultUser,
    ...
  }:
    nixpkgs.lib.nixosSystem {
      specialArgs = {
        inherit username hostname system disko agent-multiplexer;
      };
      modules = [./nixos ./systemd];
    };

  mkSystemConfigs = hostname: {
    system,
    username ? defaultUser,
    ...
  }:
    system-manager.lib.makeSystemConfig {
      specialArgs = {
        inherit username system system-manager agent-multiplexer;
      };
      modules = [
        ({system, ...}: {
          nixpkgs.hostPlatform = system;
          system-manager.allowAnyDistro = true;
        })
        ./systemd
      ];
    };

  isDarwin = {system, ...}: builtins.elem system dSys;
  isNixos = {modules, ...}: builtins.elem "nixos" modules;
}
