#!/usr/bin/env bash

set -euo pipefail

DIR="$(cd -- "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")" && pwd)"


. $DIR/lib/detect-distro.sh
. $DIR/lib/install-things.sh

. $DIR/lib/packages/base.sh
. $DIR/lib/packages/i3.sh

. $DIR/lib/config.sh

NERD_FONT_URL="https://github.com/ryanoasis/nerd-fonts/releases/download/v3.4.0/AtkinsonHyperlegibleMono.tar.xz"

main()
{
	if [ "$#" -eq 0 ]; then 
		base
	else 
		for arg in "$@"; do
			case "$arg" in
				--base)
					base
					;;
				--i3)
					base
					install_things "${I3_PACKAGES[@]}"
					;;
				--fonts)
					fonts
					;;
				--shell)
					shell
					;;
				*)
					echo "Unknown option: $arg"
					exit 1
					;;
			esac
		done
	fi
	echo "[  ok  ] all things installed"
#	configure
#	sudo reboot now 
}

base() 
{
	echo ".......> updating repository ..." 
	sudo apt-get -y update >/dev/null
	echo "[  ok   ] repository up to date"
	echo ".......> kickstarting setup ..."
	detect_distro
	echo "[  ok  ] detected distro family: $DISTRO_FAMILY"
	echo ".......> starting installation of base things ..."
	install_things "${BASE_PACKAGES[@]}"
}

configure()
{
	local dotfiles_repo_url="$DOTFILES_REPO_URL"
	local target_dir="$HOME/.dotfiles"

	if [ -d "$target_dir"/.git ]; then 
		echo ".......> pulling dotfiles ..."
		if git -C "$target_dir" pull --ff-only; then 
			echo "[  ok  ] dotfiles updated successfully"
		else
			echo ">>>>>>>> failed to update dotfiles" >&2
			exit 1
		fi
	else 
		if git clone "$dotfiles_repo_url" "$target_dir" >/dev/null; then
			echo "[  ok  ] dotfiles downloaded successfully"
		else
			echo ">>>>>>> failed to download dotfiles"
			exit 1
		fi
	fi
}

fonts() 
{
	echo ".......> proceeding to download nerd font ..."

	local tempdir="/tmp/nerdfont"
	local collected="$tempdir/collected.tar.xz"
	local extracted_dir="$tempdir/extracted"
	local target_dir="$HOME/.local/share/fonts/nerdfont"

	mkdir -p "$tempdir"

	if wget -nv "$NERD_FONT_URL" -O "$collected"; then
		echo "[  ok  ] nerd font downloaded successfully"
	else 
		echo "[  err ] failed to download font" >&2
		exit 1
	fi

	mkdir -p "$extracted_dir"
	tar -xf "$collected" -C "$extracted_dir" 
	
	mkdir -p "$target_dir"
	cp -r "$extracted_dir"/. "$target_dir"

	fc-cache -fv "$target_dir"
	echo "[  ok  ] fonts installed"

	rm -rf "$tempdir"
}

shell()
{
	echo ".......> getting zsh ..."

	if command -v zsh >/dev/null 2>&1; then
		echo "[  ok  ] zsh already installed"
	else
		sudo apt-get update >/dev/null
		sudo apt-get install -y zsh >/dev/null

		if command -v zsh >/dev/null 2>&1; then
			echo "[  ok  ] zsh installed"
		else
			echo "[  err ] zsh installation failed" >&2
			return 1
		fi
	fi

	# Change shell if needed
	if [ "${SHELL:-}" != "$(command -v zsh)" ]; then
		if chsh -s "$(command -v zsh)"; then
			echo "[  ok  ] zsh set as default shell"
		else
			echo "[ warn ] failed to change default shell (non-fatal)"
		fi
	else
		echo "[  ok  ] zsh already default shell"
	fi

	echo ".......> getting ohmyposh ..."

	if command -v oh-my-posh >/dev/null 2>&1; then
		echo "[  ok  ] ohmyposh already installed"
	else
		if ! command -v wget >/dev/null 2>&1; then
			echo "[  err ] wget is not installed" >&2
			return 1
		fi

		if wget -qO- https://ohmyposh.dev/install.sh | bash; then
			echo "[  ok  ] ohmyposh downloaded and installed"
		else
			echo "[  err ] failed to install ohmyposh" >&2
			return 1
		fi
	fi

	# Ensure ~/.zprofile exists
	touch "$HOME/.zprofile"

	# PATH line (login shell correct place)
	if ! grep -qxF 'export PATH="$HOME/.local/bin:$PATH"' "$HOME/.zprofile"; then
		echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.zprofile"
		echo "[  ok  ] PATH updated in .zprofile"
	else
		echo "[  ok  ] PATH already configured"
	fi

	# Ensure ~/.zshrc exists
	touch "$HOME/.zshrc"

	# oh-my-posh init
	if ! grep -qxF 'eval "$(oh-my-posh init zsh)"' "$HOME/.zshrc"; then
		echo 'eval "$(oh-my-posh init zsh)"' >> "$HOME/.zshrc"
		echo "[  ok  ] ohmyposh init added to .zshrc"
	else
		echo "[  ok  ] ohmyposh already configured"
	fi
}

main "$@"
