{
  config,
  lib,
  nur,
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    inputs.spicetify-nix.homeManagerModules.spicetify
    inputs.catppuccin.homeModules.catppuccin
  ];

  home.username = "hatsunemiku";
  home.homeDirectory = "/home/hatsunemiku";
  home.stateVersion = "26.05";

  wayland.windowManager.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
    config = rec {
      modifier = "Mod4";
      keybindings = {
        "${modifier}+Return" = "exec kitty";
        "${modifier}+d" = "exec wofi --show drun";
        "${modifier}+Shift+q" = "kill";
        "${modifier}+l" = "exec swaylock -f";
        "${modifier}+Shift+c" = "reload";
        "${modifier}+Shift+e" = "exec swaynag -t warning -m 'Exit Sway?' -b 'Yes, exit' 'swaymsg exit'";
        "${modifier}+Shift+s" = "exec grim -g \"$(slurp)\" - | wl-copy";

        "${modifier}+Left" = "focus left";
        "${modifier}+Down" = "focus down";
        "${modifier}+Up" = "focus up";
        "${modifier}+Right" = "focus right";

        "${modifier}+Shift+Left" = "move left";
        "${modifier}+Shift+Right" = "move right";
        "${modifier}+Shift+Up" = "move up";
        "${modifier}+Shift+Down" = "move down";

        "${modifier}+Shift+minus" = "move scratchpad";
        "${modifier}+minus" = "scratchpad show";

        "${modifier}+f" = "fullscreen";
        "${modifier}+space" = "floating toggle";

        "${modifier}+r" = "mode resize";

        "${modifier}+h" = "split h";
        "${modifier}+v" = "split v";

        "XF86MonBrightnessDown" = "exec brightnessctl set 5%-";
        "XF86MonBrightnessUp" = "exec brightnessctl set +5%";
      };
      startup = [
        {
          command = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
          always = true;
        }
        {
          command = "systemctl --user restart waybar";
          always = true;
        }
        {
          command = "systemctl --user restart mako";
          always = true;
        }
      ];
    };
  };

  services.kanshi = {
    enable = true;
    settings = [
      {
        output.criteria = "eDP-1";
        output.mode = "2560x1600@165Hz";
        output.scale = 1.5;
      }
      {
        profile.name = "docked";
        profile.outputs = [
          {
            criteria = "DP-1";
            mode = "1920x1080@180Hz";
            position = "0,0";
          }
          {
            criteria = "eDP-1";
            position = "1920,0";
          }
        ];
      }
      {
        profile.name = "undocked";
        profile.outputs = [
          {
            criteria = "eDP-1";
          }
        ];
      }
    ];
  };

  programs.waybar.enable = true;

  programs.bash = {
    enable = true;
    enableCompletion = true;
    enableVteIntegration = true;
    initExtra = ''
      eval "$(starship init bash)"
    '';
  };

  programs.git = {
    enable = true;
    signing = {
      signByDefault = true;
      key = "~/.ssh/id_ed25519.pub";
    };
    settings = {
      init = {
        defaultBranch = "main";
      };
      push = {
        autoSetupRemote = true;
      };
      gpg.format = "ssh";
      user = {
        name = "miwwow";
        email = "admin@mirror.gay";
      };
    };
    includes = [
      {
        condition = "gitdir:~/university/";
        contents = import ./university-git.nix;
      }
    ];
  };

  programs.librewolf = {
    enable = true;
    settings = {
      "webgl.disabled" = true;
      "privacy.resistFingerprinting" = true;
      "privacy.clearOnShutdown.history" = false;
      "privacy.clearOnShutdown.cookies" = false;
      "network.cookie.lifetimePolicy" = 0;
    };
    profiles = {
      default = {
        search.default = "ddg";
        search.engines = {
          nixpkgs = {
            name = "Nixpkgs";
            urls = [
              {
                template = "https://search.nixos.org/packages";
                params = [
                  {
                    name = "type";
                    value = "packages";
                  }
                  {
                    name = "query";
                    value = "{searchTerms}";
                  }
                ];
              }
            ];
          };
        };
        extensions = {
          force = true;
          packages = with pkgs.nur.repos.rycee.firefox-addons; [
            ublock-origin
            proton-pass
          ];
        };
      };
    };
  };

  programs.spicetify =
    let
      spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      enable = true;
      enabledExtensions = with spicePkgs.extensions; [
        adblockify
        hidePodcasts
        shuffle
      ];
    };

  services.ssh-agent.enable = true;
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."*" = {
      ForwardAgent = false;
      AddKeysToAgent = true;
      Compression = false;
      ServerAliveInterval = 0;
      ServerAliveCountMax = 3;
      HashKnownHosts = false;
      UserKnownHostsFile = "~/.ssh/known_hosts";
      ControlMaster = "no";
      ControlPath = "~/.ssh/master-%r@%n:%p";
      ControlPersist = "no";
    };
  };

  programs.kitty = {
    enable = true;
    enableGitIntegration = true;
    diffConfig = {
      keybindings = {
        q = "quit";
        esc = "quit";
        j = "scroll_by 1";
        k = "scroll_by -1";
        "ctrl+j" = "scroll_by 10";
        "ctrl+k" = "scroll_by -10";
        space = "scroll_to next-page";
        b = "scroll_to prev-page";
        "shift+space" = "scroll_to next-file";
        "shift+b" = "scroll_to prev-file";
        n = "scroll_to nex-change";
        p = "scroll_to prev-change";
        a = "change_context all";
        "=" = "change_context default";
        "+" = "change_context 5";
        "-" = "change_context -5";
        "/" = "start_search regex forward";
        "?" = "start_search regex backward";
        "." = "scroll_to next-match";
        "," = "scroll_to prev-match";
        "ctrl+f" = "start_search substring forward";
        "ctrl+shift+f" = "start_search substring backward";
        "ctrl+c" = "copy_to_clipboard_or_exit";
      };
      settings = {
        mark_moved_lines = true;
        word_diff_mode = "word";
      };
    };
    keybindings = {
      "ctrl+c" = "copy_or_interrupt";
      "ctrl+shift+c" = "copy_to_clipboard";
      "ctrl+shift+v" = "paste_from_clipboard";
      "ctrl+shift+up" = "scroll_line_up smooth";
      "ctrl+shift+down" = "scroll_line_down smooth";
      "ctrl+shift+z" = "scroll_to_prompt -1";
      "ctrl+shift+x" = "scroll_to_prompt 1";
      "ctrl+shift+t" = "new_tab";
      "ctrl+shift+w" = "close_tab";
      "ctrl+shift+]" = "next_tab";
      "ctrl+shift+[" = "previous_tab";
      "ctrl+tab" = "next_tab";
      "ctrl+shift+tab" = "previous_tab";
      "ctrl+shift+." = "move_tab_forward";
      "ctrl+shift+," = "move_tab_backward";
      "ctrl+shift+alt+t" = "set_tab_title";
      "ctrl+alt+1" = "goto_tab 1";
      "ctrl+alt+2" = "goto_tab 2";
      "ctrl+alt+3" = "goto_tab 3";
      "ctrl+alt+4" = "goto_tab 4";
      "ctrl+alt+5" = "goto_tab 5";
      "ctrl+alt+6" = "goto_tab 6";
      "ctrl+alt+7" = "goto_tab 7";
      "ctrl+alt+8" = "goto_tab 8";
      "ctrl+alt+9" = "goto_tab 9";
      "ctrl+shift+delete" = "clear_terminal";
    };
    settings = {
      enable_audio_bell = false;
      scrollbar_jump_on_click = false;
      scrollback_lines = 10000;
    };
  };

  programs.starship = {
    enable = true;
    presets = [
      "nerd-font-symbols"
      "catppuccin-powerline"
    ];
    settings = {
      add_newline = false;
      palette = "catppuccin_latte";
    };
  };

  catppuccin = {
    enable = true;
    flavor = "latte";
    starship.enable = false;
  };

  home.packages = with pkgs; [
    swaylock
    swayidle
    wl-clipboard
    xdg-desktop-portal
    xdg-desktop-portal-gtk
    wofi
    mako
    grim
    slurp
    polkit_gnome
    kanshi
    clojure
    rlwrap
    jdk
  ];
}
