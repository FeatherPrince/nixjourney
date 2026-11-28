{ pkgs,  ... }:

{
  # Enable the COSMIC login manager
  services.displayManager.cosmic-greeter.enable = true;

  # Enable the COSMIC desktop environment
  services.desktopManager.cosmic.enable = true;

  # services.displayManager.autoLogin = {
  #   enable = true;
  #   # Replace `yourUserName` with the actual username of user who should be automatically logged in
  #   user = "yourUserName";
  # };

  # environment.cosmic.excludePackages = with pkgs; [
  #   cosmic-edit
  # ];
  environment.sessionVariables.COSMIC_DATA_CONTROL_ENABLED = 1;
  services.system76-scheduler.enable = true;
  programs.firefox.preferences = {
    # disable libadwaita theming for Firefox
    "widget.gtk.libadwaita-colors.enabled" = false;
  };
	i18n.inputMethod = {
		type = "fcitx5";
		enable = true;
		fcitx5.addons = with pkgs; [
			fcitx5-mozc
			fcitx5-gtk
		];
	};
}
