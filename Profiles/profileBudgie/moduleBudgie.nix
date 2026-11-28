{ pkgs,  ... }:

{
  services.xserver.enable = true;
  services.xserver.desktopManager.budgie.enable = true;
  services.xserver.displayManager.lightdm.enable = true;
  services.desktopManager.budgie.enable = true;
	environment.systemPackages = with pkgs; [ ];
	environment.budgie.excludePackages = with pkgs; [
    mate.mate-terminal
    # vlc
	];
	i18n.inputMethod = {
		type = "fcitx5";
		enable = true;
		fcitx5.addons = with pkgs; [
			fcitx5-mozc
			fcitx5-gtk
		];
	};
}
