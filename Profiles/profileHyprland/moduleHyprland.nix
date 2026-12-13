{ pkgs, userName,  ... }:

{
	# services.displayManager.ly.enable = true;
	# environment.sessionVariables.NIXOS_OZONE_WL = "1"; # not used because it's already in the config
	services.displayManager.dux-greeter.compositor.name = "hyprland";
	services.displayManager.dux-greeter.enable = true;
	programs.dux-shell.systemd.enable = true;
	programs.dux-shell.enable = true;
	programs.dux-shell.systemd.restartIfChanged = true;

	programs.iio-hyprland.enable = true;
	programs.hyprland.enable = true;
	services.hypridle.enable = true;
	programs.hyprland.withUWSM = true;
	programs.hyprlock.enable = true;
	programs.uwsm.enable = true;
	programs.hyprland.xwayland.enable = true;
	programs.hyprland.portalPackage = pkgs.xdg-desktop-portal-hyprland;
	xdg.portal.wlr.enable = true;
	xdg.portal.enable = true;
	# xdgOpenUsePortal = true;

	i18n.inputMethod = {
		type = "fcitx5";
		enable = true;
		fcitx5.addons = with pkgs; [
			fcitx5-mozc
			fcitx5-gtk
		];
	};

	# services.hyprlauncher.enable = true;
	environment.systemPackages = with pkgs; [
		iio-hyprland

		hyprpaper
		hyprpicker
		hypridle
		hyprlock
		hyprsunset
		hyprpolkitagent
		hyprsysteminfo
		hyprcursor
		hyprlauncher
		hyprshot
		kdePackages.dolphin
	];
	# wayland.windowManager.hyprland.settings = {
	#
	# };
	home-manager.users.${userName} = {
		services.hyprpolkitagent.enable = true;
		programs.hyprshot.enable = true;
		# services.clipse.enable = true;
		# services.mako.enable = true; # notification daemon


		# This creates a symlink at ~/.config/hypr/hyprland.lua
		xdg.configFile."hypr/hyprland.lua".source = ../../configs/hyprland.lua;
		# xdg.configFile."hypr/hyprlauncher.conf".source = ../../configs/hyprlauncher.conf;

		# You can even do it for the whole folder
		#	xdg.configFile."waybar".source = ./configs/waybar-folder;
		# services.wayle.enable = true;
		# services.wayle.autoInstallDependencies = true;
	};
}
