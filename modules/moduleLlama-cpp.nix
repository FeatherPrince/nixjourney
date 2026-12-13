{ config, lib, pkgs, ... }:

let
	# ROCm build; llama-swap launches/stops it on demand instead of running a
	# permanently loaded server from boot.
	llama-server = lib.getExe' pkgs.llama-cpp-rocm "llama-server";
in
{
	environment.systemPackages = [ pkgs.llama-cpp-rocm ];

	services.llama-swap = {
		enable = true;
		settings = {
			# Unload a model 5 minutes (300 s) after its last request.
			# 0 = never unload; per-model `ttl` overrides this.
			globalTTL = 300;

			# PrismML Ternary-Bonsai 2.5 (27B, Q2_0 ternary). The GGUF ships its
			# own MTP layers, so draft-mtp works without a separate draft model.
			models."ternary-bonsai-27b" = {
				env = [ "HIP_VISIBLE_DEVICES=0" "ROCR_VISIBLE_DEVICES=0" ];
				cmd = "${llama-server} --port \${PORT} -m /var/lib/llama-models/Ternary-Bonsai-2.5-27B-Q2_0-mtp.gguf -ngl 999 -c 32768 -t 16 --spec-type draft-mtp --spec-draft-n-max 2 --no-webui";
			};

			models."qwen4-35b-a3b" = {
				# Only the discrete RX 9060 XT; hide the 610M iGPU.
				env = [ "HIP_VISIBLE_DEVICES=0" "ROCR_VISIBLE_DEVICES=0" ];
				cmd = "${llama-server} --port \${PORT} -m /var/lib/llama-models/Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-00001-of-00002.gguf --ple /var/lib/llama-models/Qwen4-35B-A3B-ngram-BF16.gguf -ngl 999 -c 32768 -ub 512 -np 1 -t 8 --alias qwen4-35b-a3b --jinja --reasoning-effort high -fa auto --spec-type draft-mtp --spec-draft-n-max 2 --no-webui";
			};
		};
	};

	# Model storage shared with llama-swap. Root-owned so models can't be
	# modified in place by unprivileged processes; llama-swap's dynamic user
	# reads them through the world-readable bits (0755 dir / 0644 files).
	systemd.tmpfiles.rules = [ "d /var/lib/llama-models 0755 root root -" ];

	# The old always-on server. Kept for reference: services.llama-cpp starts
	# llama-server once and never unloads it, so an idle model could never be
	# released. llama-swap now owns the process and stops it after the TTL.
	#
	# services.llama-cpp = {
	# 	openFirewall = true;
	# 	enable = true;
	# 	package = pkgs.llama-cpp-rocm;
	# 	settings = {
	# 		port = 10080;
	# 		"n-gpu-layers" = 999;
	# 		"ctx-size" = 32768;
	# 		"n-threads" = 16;
	# 	};
	# };
	#
	# systemd.services.llama-cpp = {
	# 	after = [ "systemd-udevd.service" "multi-user.target" ];
	# 	wants = [ "systemd-udevd.service" ];
	# 	serviceConfig.ExecStartPre = "${pkgs.coreutils}/bin/sleep 10";
	# };
}
