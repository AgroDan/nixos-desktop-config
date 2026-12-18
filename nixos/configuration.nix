# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ inputs, config, lib, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./vmware-fix.nix
#      inputs.clipway.nixosModules.default
    ];

  # For claude/vscode, etc
  nixpkgs.config.allowUnfree = true;

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixos-btw"; # Define your hostname.

  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "America/New_York";

  # Garbage collection
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
  # i18n.defaultLocale = "en_US.UTF-8";
  # console = {
  #   font = "Lat2-Terminus16";
  #   keyMap = "us";
  #   useXkbConfig = true; # use xkb.options in tty.
  # };

  # Enable the X11 windowing system.
  # services.xserver.enable = true;

  # Flakes, etc
  nix.settings = {
    auto-optimise-store = true; # dedupe stuff in the store
    experimental-features = [ "nix-command" "flakes" ];
  };

  # VMWare stuff
  virtualisation.vmware.guest = {
    enable = true;
    headless = false;
  };

  # thanks broadcom
  # moved this to flakes
#  services.clipway = {
#    enable = true;
#    # Defaults to graphical-session.target; override if needed:
#    # target = "hyprland-session.target";
#  };

#  # GNOME
#  services.displayManager.gdm.enable = true;
#  services.desktopManager.gnome.enable = true;
#
#  # copy paste
#  environment.etc."sdg/autostart/vmware-user.desktop".text = ''
#  [Desktop Entry]
#  Type=Application
#  Name=Vmware User Agent
#  Exec=/run/wrappers/bin/vmware-user-suid-wrapper
#  NoDisplay=true
#  '';

## Now cinnamon
#  services.xserver = {
#    enable = true; # duh
#    desktopManager.cinnamon.enable = true;
#    displayManager.lightdm.enable = true;
#  };

#  # and finally, xfce
#  services.xserver = {
#    enable = true;
#    desktopManager = {
#      xterm.enable = false;
#      xfce = {
#        enable = true;
#        enableXfwm = true;
#      };
#    };
#  };

#  services.displayManager.defaultSession = "xfce";

#  # Cosmic, anyone?
#  services.displayManager.cosmic-greeter.enable = true;
#  services.desktopManager.cosmic.enable = true;
#  services.system76-scheduler.enable = true;
#  environment.sessionVariables.COSMIC_DATA_CONTROL_ENABLED = 1;

  # KDE
  services = {
    desktopManager.plasma6.enable = true;

    # Default display manager for plasma
    displayManager.plasma-login-manager.enable = true;

    # Optionally add xserver, may come back to this
    # xserver.enable = true;
  };

  # Pipewire
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # use jack stuff
    # jack.enable = true;
  };

  # Passwordless sudo
  security.sudo.extraRules = [{
    users = ["dan"];
    commands = [{
      command = "ALL";
      options = ["NOPASSWD"];
    }];
  }];
  

  # Configure keymap in X11
  # services.xserver.xkb.layout = "us";
  # services.xserver.xkb.options = "eurosign:e,caps:escape";

  # Enable CUPS to print documents.
  # services.printing.enable = true;

  # Enable sound.
  # services.pulseaudio.enable = true;
  # OR
  # services.pipewire = {
  #   enable = true;
  #   pulse.enable = true;
  # };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.dan = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "docker" ]; # Enable ‘sudo’ for the user.
    packages = with pkgs; [
      tree
      fish
    ];
    shell = pkgs.fish;
    
  };

  programs.fish.enable = true;
  programs.firefox.enable = true;

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    wget
    openssl
    git
    python3
    file
  ];

  # this is its own separate thing?
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];


  # Gotta have docker of course
  virtualisation.docker = {
    enable = true;
    enableOnBoot = true;
  };


  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?

}

