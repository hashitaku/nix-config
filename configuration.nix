{ config, lib, pkgs, ... }:

# ユーザー名は任意
let
  userName = "hashitaku";
  uid = 2000;
in
{
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    use-xdg-base-directories = true;
  };

  wsl = {
    enable = true;
    defaultUser = userName;
    interop = {
      includePath = false;
    };
    startMenuLaunchers = true;
  };

  time = {
    timeZone = "Asia/Tokyo";
  };

  networking = {
    hostName = "WSL2-NixOS";
    nftables = {
      enable = true;
    };
    firewall = {
      enable = true;
      trustedInterfaces = ["loopback0"];
      allowPing = true;
      allowedUDPPorts = [5353 5355];
      extraInputRules = ''
        limit rate 5/minute log prefix "[nft] "
      '';
    };
  };

  i18n = {
    defaultLocale = "ja_JP.UTF-8";
    inputMethod = {
      enable = true;
      type = "fcitx5";
      fcitx5 = {
        ignoreUserConfig = false;
        addons = with pkgs; [
          fcitx5-gtk
          fcitx5-mozc
          qt6Packages.fcitx5-configtool
          qt6Packages.fcitx5-qt
        ];
        settings = {
          inputMethod = {
            GroupOrder = {
              "0" = "Default";
            };
            "Groups/0" = {
              Name = "Default";
              "Default Layout" = "jp";
              DefaultIM = "mozc";
            };
            "Groups/0/Items/0" = {
              Name = "keyboard-jp";
            };
            "Groups/0/Items/1" = {
              Name = "mozc";
            };
          };
        };
      };
    };
  };

  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
    "google-chrome"
  ];

  fonts = {
    packages = with pkgs; [
      nerd-fonts.inconsolata
      nerd-fonts.ubuntu-mono
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      noto-fonts-color-emoji
    ];

    fontconfig = {
      enable = true;
      defaultFonts = {
        monospace = [
          "Noto Sans Mono CJK JP"
          "Noto Sans Mono"
        ];
        sansSerif = [
          "Noto Sans CJK JP"
          "Noto Sans"
        ];
        serif = [
          "Noto Serif CJK JP"
          "Noto Serif"
        ];
      };
    };
  };

  environment = {
    systemPackages = with pkgs; [
      bash-completion
      bat
      btop
      delta
      erdtree
      fd
      file
      fzf
      git
      gh
      jq
      neovim
      oh-my-posh
      ripgrep
      tree
      unzip
      wget
      zip

      opencode

      cloudflared

      google-chrome

      podman
      podman-compose

      python3
      uv
      ruff
      pyright

      nodejs
      typescript
      deno
      typescript-language-server

      nixd
      nixfmt
    ];

    variables = {
      # DefaultImModule = "fcitx";
      # GTK_IM_MODULE = "fcitx";
      # QT_IM_MODULE  = "fcitx";
      # XMODIFIERS    = "@im=fcitx";
      # GLFW_IM_MODULE = "ibus";
    };
    sessionVariables = {
      EDITOR = "nvim";
      # WAYLAND_DISPLAY="";
      GTK_IM_MODULE = "fcitx";
      QT_IM_MODULE  = "fcitx";
      XMODIFIERS    = "@im=fcitx";
      # XDG_STATE_HOME = "$HOME/.local/state";
      # XDG_DATA_HOME = "$HOME/.local/share";
      # XDG_CONFIG_HOME = "$HOME/.config";
      # XDG_CACHE_HOME = "$HOME/.cache";
    };
    shellInit = "";
  };

  security = {
    sudo = {
      wheelNeedsPassword = true;
    };
    polkit = {
      enable = true;
    };
  };

  # uidは他のWSL2ディストリビューションのユーザーとかぶらないようにする必要がある。
  # 空欄にするとNixOS内でのみかぶらないように自動生成される。
  # 重複していると他のディストリビューションと同時にWSL2を起動した際にsystemd, dbusのエラーが発生する。
  users.users = {
    ${userName} = {
      uid = uid;
      isNormalUser = true;
      extraGroups = ["wheel"];
      initialPassword = "password";
    };
  };

  systemd = {
    user = {
      services = {
        fcitx5 = {
          enable = true;
          wantedBy = ["default.target"];
          description = "fcitx5 service";
          serviceConfig = {
            Type = "simple";
            ExecStart = "${config.i18n.inputMethod.package}/bin/fcitx5 --disable=waylandim";
          };
        };
      };
    };
  };

  system.stateVersion = "26.05";
}
