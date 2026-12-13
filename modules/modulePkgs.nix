{ pkgs, inputs, ... }:

let
	# Discord 1.0.171 removed the legacy module updater, and the new updater
	# doesn't understand the Nix store's module layout. It then fails to load
	# discord_desktop_core ("Cannot find module"). Point the runtime straight
	# at the store modules and disable the updater. NixOS/nixpkgs#587050.
	discordFixed = pkgs.discord.override {
		unwrappedDiscord = pkgs.discord.unwrappedDiscord.overrideAttrs (old: {
			nativeBuildInputs = old.nativeBuildInputs ++ [ pkgs.jq ];
			postInstall = (old.postInstall or "") + ''
				for app in $out/opt/*/; do
					jq --arg root "''${app}modules" \
						'. + { disableUpdater: true, localModulesRoot: $root }' \
						"$app/resources/build_info.json" > build_info.json
					install -m444 build_info.json "$app/resources/build_info.json"
				done
			'';
		});
	};

	# Strata disables RAR by default; turning it on pulls in the unfree unrar
	# license. Instantiate it with this system's pkgs (which allow unfree)
	# instead of the flake's legacyPackages, which refuses to evaluate it.
	strataWithRar = pkgs.callPackage "${inputs.strata}/package.nix" {
		rarSupport = true;
		buildCommit = inputs.strata.shortRev or inputs.strata.dirtyShortRev or null;
	};

	# Floorp normally renders on the discrete RX 9060 XT, which has to compete
	# with llama-swap for the 16 GB of VRAM. DRI_PRIME points Mesa at the
	# Radeon 610M iGPU instead (0000:0f:00.0 -> renderD129), so the browser and
	# its VA-API decode stay off the card the models live on.
	floorpPkg = inputs.nixpkgs-floorp.legacyPackages.${pkgs.system}.floorp-bin;
	floorpIGpu = pkgs.symlinkJoin {
		name = "floorp-igpu-${floorpPkg.version}";
		paths = [ floorpPkg ];
		nativeBuildInputs = [ pkgs.makeWrapper ];
		postBuild = "wrapProgram $out/bin/floorp --set DRI_PRIME pci-0000_0f_00_0";
	};
in
{
	programs.firefox.enable = true;
	environment.systemPackages = with pkgs; [
	# this sounds like a reasonable way of splitting packages: cli, tui, gui, plugin, daemon/service and commands (coreutils, etc)
	# clarification of classification, tui is any INTERACTIVE application that runs in a cli, cli just returns an output
	# where should services go? into their own category?
	##############
	# ai servers #
	##############
	# vllm
	# llama-cpp
	#######
	# cli #
	#######
	# kbd
	inputs.hypriv.packages.${pkgs.system}.default
	rar
	handlr-regex          # mime edit
	desktop-file-utils    #
	xdg-utils             #
	unrar-free            # rar extractor
	wl-clipboard          #
	inotify-tools         #
	sox                   #
	nix-output-monitor    #
	nix-fast-build        #
	aria2                 # downloader
	vulkan-tools          #
	lm_sensors            #
	powertop              #
	hd-idle               #
	mdadm                 # raid manager
	cryptsetup            #
	bubblewrap            #
	# is-fast               #
	surfraw               #
	clinfo                #
	duf                   # disk usage free
	exfatprogs            #
	git                   #
	coreutils             #
	busybox               #
	pciutils              #
	libnotify             #
	yubikey-manager       #
	networkmanager        #
	SDL2                  #
	file                  # displays file properties
	ffmpeg                # image and video manipulation
	# appimage-run	        # allows running appimages # appimages are stored in
	(pkgs.appimage-run.override { extraPkgs = pkgs: [ pkgs.libgpg-error pkgs.SDL2 pkgs.openal ]; }) # adds missing dependency when launching an app through appimage-run
	bat				            # drop in cat replacement
	eza			    	        # modern ls replacement and extension
	zoxide                # modern cd replacement and extension
	ripgrep               # drop in grep replacement: rg
	procs                 # ps aux
	mtr                   #
	shellcheck            #
	tldr                  #
	curl                  #
	jq                    #
	lazydocker            #
	lazygit               #
	lsof                  #
	talkfilters           #
	fastfetch             # systeminfo
	fortune               # fortune cookie
	figlet                # render text as ascii art
	cowsay                # cow... say
	pipes                 # pipes
	cbonsai               # bonsai but in c
	cava                  # console audio visualiser
	yt-dlp                # youtube downloader: yt-dlp
	git                   # version control
	fd		    		        # search for strings inside of files
	nsh		    		        # search for file names
	nvd                   # nix version diff tool
	nh                    # wrapper for nix commands
	nix-tree
	nix-du
	nix-melt
	nix-query-tree-viewer
	nix-visualize
	disko                 # Declarative disk partitioning and formatting using nix
	#######
	# tui #
	#######
	# rexi                  # regex visualisation tool
	# mapscii             #
	# tuios                 #
	# ncdu	    		        # ncurses disk utility
	gdu			    	        # disk utility written in go
	amdtop                #
	nvtop                 # used to be called nvtopPackages.full
	netop                 #
	rocmPackages.rocminfo #
	rocmPackages.rocm-smi #
	btop			            # Resource monitor with extras
	# abtop                 # ai resource monitor
	# btop-rocm		        #
	# btop-cuda		        #
	superfile		          # TUI file manager
	# yazi                  # TUI file manager
	# nnn                   # TUI file manager
	# mc                    # TUI file manager
	# tuxedo                #
	impala			          # 🛜 TUI for managing wifi on Linux, requires iwd daemon
	bluetui               # TUI for managing bluetooth on Linux
	wiremix 		          # Simple TUI audio mixer for PipeWire
	s-tui		  	          # Stress-Terminal UI monitoring tool
	usbtop                #
	micro                 # text editor
	neovim                # neo vi modern text editor
	# vis                   # vim-like text editor
	# helix                 # a post modern text editor
	# ueberzugpp            # renders images on top of the terminal
	# chafa                 # render images in the terminal using glyphs
	broot                 # fzf with a file tree
	skim                  # fzf but faster
	television            # fzf with a preview
	opencode
	#######
	# gui #
	#######
	opencode-desktop
	# lmstudio           # opencode is just better
	# lmstudio-bionic    # opencode is just better
	obsidian             #
	# neovide              # neovim but in gui mode
	xev                  # x11 event view
	wev                  # wayland event view
	firefox              # gui web browser
	# brave                # gui web browser
	brave-origin         # gui web browser
	floorpIGpu            # gui web browser (pinned: removed from nixpkgs)
	# ungoogled-chromium   # gui web browser
	ladybird           # gui web browser
	# wezterm            # terminal emulator
	# ghostty            # terminal emulator
	# kitty              # terminal emulator
	bitwarden-desktop    # password manager
	dirbuster            #
	discordFixed         # discord, patched to load modules from the Nix store
	inkscape             # vector graphics
	gimp                 # raster graphics
	drawy                # whiteboard
	krita                # raster graphics
	# mypaint              # raster graphics
	blender              # 3d modeling, animation, etc
	kdePackages.kdenlive
	obs-studio           # screen capture and livestreaming softwre
	libreoffice-stable   #
	zed-editor-fhs       # integrated development environment
	godot
	# geany              # integrated development environment
	# vscodium           # integrated development environment
	# feh                # x11 image viewer
	imv                  # wayland image viewer
	mpv                  # multimedia player
	kopuz                # audio player
	spotify              # spotify
	# vlc                  # multimedia player
	# anki
	# wireshark
	# pcmanfm            # file manager
	# pcmanfm-qt         # file manager
	# thunar             # file manager; file search is INSTANT, pretty neat
	strataWithRar # file manager with RAR support

	# keepass
	# keepassxc

	###########
	# linters #
	###########
	yamllint
	#########
	# games # installing games through the package manager is ill advised because then the game version depends on the pacage manager
	#########
	# beyond-all-reason
	# osu-lazer-bin        # package manager manages version
	###########
	# plugins #
	###########
	#########################
	# appimage dependencies # this doesn't work, not sure how to use it, fixed by applying overrides to the appimage package
	#########################
	# programs.nix-ld.enable = true;
	# programs.nix-ld.libraries = with pkgs; [ libgpg-error openal ];
	################
	# random stuff #
	################
	# prometeus
	# loki
	# mimir
	# tempo
	# grafana
	# wireguard
	##### TESTING
	# lact
	# coolercontrol.coolercontrol-gui
	];
}
