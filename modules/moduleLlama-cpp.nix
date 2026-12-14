{ config, lib, pkgs, ... }:

let
	# ROCm build; llama-swap launches/stops it on demand instead of running a
	# permanently loaded server from boot.
	llama-server = lib.getExe' pkgs.llama-cpp-rocm "llama-server";
	# Path to locally stored GGUF models, shared with llama-swap and opencode
	llamaModelsPath = "/var/lib/llama-models";
in
{
	environment.systemPackages = [ pkgs.llama-cpp-rocm ];

	# Export the llama models path as an environment variable so opencode
	# and other tools can discover local models
	environment.variables.LLAMA_MODELS_DIR = llamaModelsPath;

	services.llama-swap = {
		enable = true;
		settings = {
		  globalTTL = 300;	# Unload a model 5 minutes (300 s) after its last request. # 0 = never unload; per-model `ttl` overrides this.

			models."Ternary-Bonsai-2.5-27b" = { # https://huggingface.co/prism-ml/Ternary-Bonsai-2.5-27B-GGUF
				env = [ "HIP_VISIBLE_DEVICES=0" "ROCR_VISIBLE_DEVICES=0" ];
				cmd = "${llama-server} --port \${PORT} -m /var/lib/llama-models/Ternary-Bonsai-2.5-27B-Q2_0-mtp.gguf -ngl 999 -c 65536 -t 16 --spec-type draft-mtp --spec-draft-n-max 2 --no-webui";
			};

			models."qwen4-35b-a3b-ISTA-DASLab" = { # https://huggingface.co/ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF
				env = [ "HIP_VISIBLE_DEVICES=0" "ROCR_VISIBLE_DEVICES=0" ];
				cmd = "${llama-server} --port \${PORT} -m /var/lib/llama-models/Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-00001-of-00002.gguf --ple /var/lib/llama-models/Qwen4-35B-A3B-ngram-BF16.gguf -ngl 999 -c 32768 -ub 512 -np 1 -t 8 --alias qwen4-35b-a3b --jinja --reasoning-effort high -fa auto --spec-type draft-mtp --spec-draft-n-max 2 --no-webui";
			};

			models."swift-qwen4-35b-a3b"= { # https://huggingface.co/ukisai/Swift-Qwen4-35B-A3B-GSQ-RCO-GGUF
				env = [ "HIP_VISIBLE_DEVICES=0" "ROCR_VISIBLE_DEVICES=0" ];
				# Swift is a reasoning-efficient finetune of the same base, so it
				# reuses the n-gram table already downloaded for the ISTA model
				# instead of pulling the 41 GB shard 2 bundled in its repo. Only
				# shard 1 needs to be downloaded. Settings follow the model card:
				# xhigh reasoning effort and MTP with 3 draft tokens.
				cmd = "${llama-server} --port \${PORT} -m /var/lib/llama-models/Swift-Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-00001-of-00002.gguf --ple /var/lib/llama-models/Qwen4-35B-A3B-ngram-BF16.gguf -ngl 999 -c 32768 -ub 512 -np 1 -t 8 --alias swift-qwen4-35b-a3b --jinja --reasoning-effort xhigh -fa on --spec-type draft-mtp --spec-draft-n-max 3 --no-webui";
			};

			models."qwen4-35b-a3b-ora" = { # https://huggingface.co/oracomputing/Qwen4-35B-A3B-Ora-GGUF
				env = [ "HIP_VISIBLE_DEVICES=0" "ROCR_VISIBLE_DEVICES=0" ];
				# --mmproj enables vision (image input); the projector comes from
				# the same repo, per the model card. Vision is untested upstream.
				# Settings follow the model card: MTP speculative decoding (needs
				# ~12 GB free system RAM for the n-gram table via --lazy-mode off),
				# q8_0 KV cache for a 64K context, and the card's sampling params
				# (thinking on; for thinking off use --reasoning off --temp 0.7
				# --top-p 0.8 --presence-penalty 1.5 instead).
				cmd = "${llama-server} --port \${PORT} -m /var/lib/llama-models/Qwen4-35B-A3B-Ora-2.6bpw-00001-of-00002.gguf --mmproj /var/lib/llama-models/mmproj-Qwen4-35B-A3B-BF16.gguf -ngl 999 -c 65536 -t 8 -fa on -ctk q8_0 -ctv q8_0 --spec-type draft-mtp --lazy-mode off --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0.0 --presence-penalty 0.0 --alias qwen4-35b-a3b-ora --no-webui -np 1";
			};
		};
	};

	# Model storage shared with llama-swap. Root-owned so models can't be
	# modified in place by unprivileged processes; llama-swap's dynamic user
	# reads them through the world-readable bits (0755 dir / 0644 files).
	systemd.tmpfiles.rules = [ "d /var/lib/llama-models 2755 root root -" ];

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
