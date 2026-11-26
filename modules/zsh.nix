{ config, lib, inputs, ... }:

let
  inputPaths = lib.pipe inputs [
    (builtins.mapAttrs (_: input: input.outPath))
    (lib.flip builtins.removeAttrs [ "self" ])
  ];

in {
  darwin.environment.shells = [
    "/run/current-system/sw/bin/zsh" # backup, just in case we bork user profile
    "/etc/profiles/per-user/${config.user}/bin/zsh"
  ];

  hm = { config, lib, pkgs, ... }: lib.mkMerge [
    {
      programs.zsh = {
        enable = true;
        dotDir = "${config.xdg.configHome}/zsh";
        enableCompletion = true;

        history = {
          path = "${config.xdg.dataHome}/zsh/history";
          # Match oh-my-zsh settings
          extended = true;
          expireDuplicatesFirst = true;
          ignoreDups = true;
          ignoreSpace = true;
          size = 50000;
          save = 10000;
          share = true;
        };

        localVariables = {
          DISABLE_AUTO_TITLE = "true";
        };

        sessionVariables = {
          NIXPKGS_ALLOW_UNFREE = 1;

          # Disable per-tab history from macOS' `/etc` config files
          SHELL_SESSION_HISTORY = 0;
          SHELL_SESSIONS_DISABLE = 1;
        };

        dirHashes = {
          # dotfiles = machine.dotfilesDirectory;
          iCloud = "$HOME/Library/Mobile Documents/com~apple~CloudDocs";

          # For ease of searching
        } // inputPaths;

        # This needs to appear at the very top of the file
        initContent = lib.mkBefore ''
          # Reset $PATH when we load tmux - avoids entries being added twice
          if ([ -n "$TMUX" ] || [ -n "$INSIDE_EMACS" ]) && [ -x "/usr/libexec/path_helper" ]; then
            eval "$(PATH="" /usr/libexec/path_helper -s)"
          fi

          [ -d /opt/homebrew ] && eval "$(/opt/homebrew/bin/brew shellenv)"

          # Ensure programs from Nix profile appear first in $PATH
          path[$path[(i)*per-user/$USER*]]=() # remove profile from $PATH
          path=(/etc/profiles/per-user/$USER/bin $path)
        '';
      };
    }

    {
      programs.zsh.initContent = lib.mkOrder 901 ''
        # Not using `programs.zsh.plugins` as it unsets oh-my-zsh's $plugins
        source ${pkgs.zsh-completion-sync}/share/zsh-completion-sync/zsh-completion-sync.plugin.zsh
      '';
    }

    {
      programs.zsh.oh-my-zsh = {
        enable = true;
        theme = "robbyrussell";

        plugins = [
          "history-substring-search"
          "macos"
        ];
      };
    }
  ];
}
