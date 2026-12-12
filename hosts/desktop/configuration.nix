{ lib, pkgs, inputs, ... }:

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


  sops = {
    defaultSopsFile = ../../secrets/secrets.yaml;
    defaultSopsFormat = "yaml";
    age.keyFile = "/var/lib/sops-nix/key.txt";
  };

  system.stateVersion = "26.05"; # Did you read the comment? no
}

