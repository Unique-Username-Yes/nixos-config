<<<<<<< HEAD
{ lib, pkgs, config, ... }:
=======
{ lib, pkgs, inputs, config, ... }:
>>>>>>> c03500d (Add sops secret manager)

{
  imports =
    [
      ./hardware-configuration.nix
      inputs.sops-nix.nixosModules.sops
      ../../modules/nixos/media-server
    ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
    "nvidia-x11"
    "nvidia-settings"
    "steam"
    "steam-unwrapped"
    "spotify"
    "plexmediaserver"
    "unrar"
  ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixos-Desktop";

  networking.networkmanager.enable = true;

  time.timeZone = "Europe/London";

  users.users.mero = {
    isNormalUser = true;
    extraGroups = [ 
      "wheel"
      "media"
    ];
  };

  users.groups.media.gid = 965;

  programs = {
    hyprland = {
      enable = true;
      withUWSM = true;
      xwayland.enable = true;
    };
    steam = {
      enable = true;
      gamescopeSession.enable = true;
    };
    gamemode = {
      enable = true;
    };
    firefox = {
      enable = true;
    };
  };

  services.mullvad-vpn = {
    enable = true;
    package = pkgs.mullvad; 
  };

  services.udisks2 = {
      enable = true;
  };

  services.greetd = {
    enable = true;
    settings.default_session.command =
      "${pkgs.tuigreet}/bin/tuigreet --time --cmd 'uwsm start hyprland-uwsm.desktop'";
  };

  environment.systemPackages = with pkgs; [
    mako
    hyprpolkitagent
    waybar
    vim
    git
    bat
    pavucontrol 
    pwvucontrol
    btrfs-progs
    mangohud
  ];

  # Q: Do I need this?
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;   # PulseAudio compatibility, which Waybar's module needs
    # jack.enable = true;
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings.General = {
      JustWorksRepairing = "always";
      FastConnectable = true;
    };
  };

  services.blueman.enable = true;

  hardware.graphics.enable = true;
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    modesetting.enable = true;
    open = true;
    nvidiaSettings = true;
    powerManagement.enable = true;
  };

  fileSystems."/data" = {
    device = "/dev/disk/by-uuid/6cc64ac3-11a6-4319-a3cd-a70d82de395b";
    fsType = "ext4";
    options = [ "nofail" ];
  };

  sops = {
    defaultSopsFile = ../../secrets/secrets.yaml;
<<<<<<< HEAD
=======
    defaultSopsFormat = "yaml";
>>>>>>> c03500d (Add sops secret manager)
    age.keyFile = "/var/lib/sops-nix/key.txt";
    secrets.mullvad-wg.restartUnits = [ "wg.service" ];
  };

  media-server = {
    enable = true;

    storage.dataDir = "/data/data";
    vpn = {
      enable = true;
      wgConfigFile = config.sops.secrets.mullvad-wg.path;
      allowedIngress = [ "192.168.1.0/24" ];
    };
    services = {
      plex.enable = true;
      sonarr.enable = true;
      radarr.enable = true;
      prowlarr.enable = true;
      qbittorrent = {
        enable = true;
        vpn = true;
      };
      sabnzbd = {
        enable = true;
        vpn = true;
      };
    };
  };

  system.stateVersion = "26.05"; # Did you read the comment? no
}

