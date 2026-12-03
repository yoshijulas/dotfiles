{
  inputs,
  config,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
  ];

  environment.etc."crypttab".text =
    "seagate_crypt UUID=749fc558-3b53-4387-a555-95cbedc8f026 /root/seagate.key tpm2-device=auto,token-timeout=2min,timeout=0,nofail,luks";

  fileSystems = {
    "/data" = {
      device = "/dev/mapper/luks-733460a8-edb4-4798-b8ba-fe1c0681f06";
      fsType = "btrfs";
      options = [
        "subvol=@data"
        "compress=zstd"
        "noatime"
      ];
    };
    "/media/seagate/Torrents" = {
      device = "/dev/mapper/seagate_crypt";
      fsType = "btrfs";
      options = [
        "subvol=@torrents"
        "noatime"
        "compress=zstd:1"
        "nofail"
      ];
    };
    "/media/seagate/YosFiles" = {
      device = "/dev/mapper/seagate_crypt";
      fsType = "btrfs";
      options = [
        "subvol=@yosfiles"
        "noatime"
        "compress=zstd:1"
        "nofail"
      ];
    };
  };

  powerManagement.cpufreq.max = 3200000;
  # powerManagement.cpufreq.max = 3600000;

  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 20;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_cachyos;
  # boot.zfs.package = pkgs.zfs_cachyos;

  hardware.nvidia.package = pkgs.nvidia_cachyos;
  hardware.graphics.enable = true;
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    modesetting.enable = true;
    open = true;
    nvidiaSettings = true;
  };

  networking.firewall =
    let
      seedingPorts = [ 62312 ];
    in
    {
      enable = true;
      allowedTCPPorts = seedingPorts;
      allowedUDPPorts = seedingPorts;
    };

  networking.hostName = "nixos";
  networking.networkmanager.enable = true;
  # Route all DNS through local blocky (Quad9 DoQ) — ignore DHCP DNS.
  networking.networkmanager.dns = "none";
  networking.nameservers = [
    "127.0.0.1"
    "::1"
  ];

  services.blocky = {
    enable = true;
    settings = {
      ports.dns = [
        "127.0.0.1:53"
        "[::1]:53"
      ];
      upstreams = {
        groups.default = [
          "quic:dns.quad9.net"
          "https://dns.quad9.net/dns-query"
          # Fallback provider: answers when Quad9 is down (strict = parallel, fastest wins).
          "https://one.one.one.one/dns-query"
        ];
        strategy = "strict";
        timeout = "5s";
      };

      # Bootstrap for resolving dns.quad9.net itself.
      bootstrapDns = [
        { upstream = "9.9.9.9"; }
        { upstream = "149.112.112.112"; }
        { upstream = "2620:fe::fe"; }
        { upstream = "2620:fe::9"; }
        { upstream = "1.1.1.1"; }
        { upstream = "1.0.0.1"; }
      ];
      caching = {
        minTime = "5m";
        maxTime = "30m";
        prefetching = true;
      };
      dnssec = {
        # Off (Oct 2026): validator SERVFAILs legit domains (lscr.io,
        # index.docker.io, ghcr.io, nextdns.io) — dubious "bogus" verdicts
        # with a correct clock. Re-enable if blocky/upstream fixes land.
        validate = false;
      };
    };
  };

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      AllowUsers = [ "yoshi" ];
      MaxAuthTries = 3;
      PerSourcePenalties = "crash:3600s authfail:3600s max:86400s";
    };
  };

  time.timeZone = "America/Mexico_City";

  nixpkgs.config.allowUnfree = true;

  services.xserver.enable = true;

  # Secret Service (keyring) so Electron apps like Element can store session keys.
  # Auto-unlocked at login via PAM.
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;
  security.pam.services.login.enableGnomeKeyring = true;

  services.displayManager.noctalia-greeter = {
    enable = true;
    settings = {
      cursor = {
        theme = "Bibata-Modern-Ice";
        size = 24;
        path = pkgs.bibata-cursors;
      };
    };
  };

  nix = {
    package = pkgs.lixPackageSets.latest.lix;
    # Lets legacy commands (nix-shell -p, nix-env) resolve <nixpkgs> without channels.
    nixPath = [ "nixpkgs=flake:nixpkgs" ];
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      trusted-users = [ "@wheel" ];
    };

    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };

    optimise.automatic = true;
  };

  zramSwap.enable = true;
  swapDevices = [
    {
      device = "/swapfile";
      size = 24 * 1024;
    }
  ];

  virtualisation.docker.enable = true;
  virtualisation.docker.daemon.settings.data-root = "/data/docker-nixos";
  virtualisation.docker.daemon.settings.shutdown-timeout = 360;
  users.groups.docker.gid = 131; # pinned: dockhand compose group_add repeats it
  systemd.services.docker.restartIfChanged = false;
  systemd.services.docker.serviceConfig.TimeoutStopSec = "6min";

  programs = {
    fish.enable = true;
    niri.enable = true;
    thunderbird.enable = true;
    gamescope.enable = true;
    umbriel.enable = true;
    steam = {
      enable = true;
      # proton-cachyos is a compatibility tool, not an environment package:
      # putting it in systemPackages puts a placeholder file in /run/current-system/sw
      # and buildEnv refuses to merge it.
      extraCompatPackages = [ pkgs.proton-cachyos-bin_x86_64_v3 ];
      package = pkgs.steam.override {
        extraProfile = ''
          export XCURSOR_PATH="${
            (pkgs.callPackage ./material-bibata-cursor.nix { })
          }/share/icons''${XCURSOR_PATH:+:$XCURSOR_PATH}"
          export XCURSOR_THEME="Bibata-Material-Beige"
          export XCURSOR_SIZE="20"
        '';
      };
    };
    nh = {
      enable = true;
      flake = "/home/yoshi/dotfiles/nixos";
    };
    niri.package = pkgs.niri_git;
    gnupg.agent = {
      enable = true;
      enableSSHSupport = true;
    };
    noctalia = {
      enable = true;

      # Enables NetworkManager, Bluetooth, UPower, and a power profile service.
      recommendedServices.enable = true;
    };
    appimage.enable = true;
    appimage.binfmt = true;
    luciole.enable = true;
    nix-ld.enable = true;
  };

  # i2c devices for DDC/CI monitor brightness (ddcutil).
  hardware.i2c.enable = true;

  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  # Backends Dolphin/luciole (explorer) needs to list devices, trash and network locations.
  services.udisks2.enable = true;
  services.gvfs.enable = true;

  services.printing.enable = true;
  # services.libinput.enable = true;

  users.users.yoshi = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "i2c"
    ];
    packages = with pkgs; [
      tree
      kdePackages.dolphin
    ];
    shell = pkgs.fish;
  };
  services.tailscale = {
    enable = true;
  };

  fonts.packages = with pkgs; [
    corefonts
    vista-fonts
    atkinson-hyperlegible-next
    # Download aptos from microsoft site

    # Terminal fonts: must live here (not systemPackages) for fontconfig —
    # and both variants, since herdr asks for "JetBrains Mono" while ghostty
    # asks for "JetBrainsMono Nerd Font".
    jetbrains-mono
    nerd-fonts.jetbrains-mono
  ];

  # Session-wide cursor theme (XWayland apps like RustDesk read env, not niri config).
  environment.variables = {
    XCURSOR_THEME = "Bibata-Material-Beige";
    XCURSOR_SIZE = "20";
    DXVK_HUD = "compiler"; # live shader-compile counter, Steam and non-Steam Proton alike
    CARGO_BUILD_RUSTC_WRAPPER = "sccache";
  };

  environment.systemPackages =
    with pkgs;
    [
      # Flakes
      inputs.appmanager.packages.${stdenv.hostPlatform.system}.default
      inputs.neovim-nightly-overlay.packages.${stdenv.hostPlatform.system}.default
      inputs.openchamber.packages.${stdenv.hostPlatform.system}.opencode-cli
      inputs.openchamber.packages.${stdenv.hostPlatform.system}.openchamber-desktop
      inputs.opencode-hex.packages.${stdenv.hostPlatform.system}.hex
      inputs.sonora.packages.${stdenv.hostPlatform.system}.default
      inputs.helium.packages.${stdenv.hostPlatform.system}.default
      inputs.amethyst.packages.${stdenv.hostPlatform.system}.default
      inputs.rustowl.packages.${stdenv.hostPlatform.system}.default
      inputs.fluxer.packages.${stdenv.hostPlatform.system}.default
      (inputs.yazi.packages.${stdenv.hostPlatform.system}.default.override {
        _7zz = pkgs._7zz-rar; # Support for RAR extraction
      })

      # Nixpkgs
      jujutsu
      git
      wget
      vim
      firefox_nightly
      ghostty
      wl-clipboard
      btop
      ripgrep
      bat
      starship
      eza
      fzf
      fd
      lazygit
      vesktop
      kdePackages.kleopatra
      pinentry-curses
      xwayland-satellite
      (callPackage ./material-bibata-cursor.nix { })
      unzip
      # ouch with unrar: nixpkgs disables RAR by default (non-free unRAR license).
      # Enable after update of zip crate
      # (ouch.override { enableUnfree = true; })
      duf
      swayimg
      imv
      libreoffice
      localsend
      ddcutil
      unrar
      android-tools
      rustdesk-flutter
      mpv
      zoxide
      sccache
      dua

      # Gaming
      heroic
      mangohud
      pkgsi686Linux.mangohud
      steam-run
      prismlauncher
      osu-lazer-bin

      # Testing programs
      alacritty
      ai-memory
      (bottles.override {
        removeWarningPopup = true;
      })
      telegram-desktop
      hydralauncher
      jjui

    ]

    # llm-agents flake
    ++ (with inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}; [
      herdr-app
      herdr
      herdr-core
      agent-browser
      agent-desktop
      hunk
      tuicr
    ])

    ++ [
      # LSP servers: nvim gets these from nixpkgs on NixOS (Mason is disabled).
      bash-language-server
      fsautocomplete
      kotlin-language-server
      lemminx
      lua-language-server
      nixd
      omnisharp-roslyn
      vscode-langservers-extracted
      vtsls
      yaml-language-server
      bun
      dotnet-sdk # .NET SDK (C# builds; omnisharp analyzes without it)
      gcc # C compiler: nvim-treesitter builds parsers from source
      jdk25
      nodejs
      python3
      uv
      rustup
      mise
      skills
      nixfmt
      statix
      taplo # toml formatter (lua/plugins/lsp/toml.lua)
      tree-sitter # tree-sitter CLI: required by nvim-treesitter (:checkhealth)
      bacon

    ];

  system.stateVersion = "26.05";

  # eMudhra intermediates compromise (Oct 2026): distrust the affected roots
  # until the updated CA bundle lands. Revert the AAA line if legacy sites break.
  # https://emudhra.we-have-a-problem.com/
  # Note: "emSign ECC Root CA - G3" was dropped once nss-cacert removed it
  # upstream (blacklisting a cert absent from the store fails the build).
  security.pki.caCertificateBlacklist = [
    "Comodo AAA Services root"
  ];

}
