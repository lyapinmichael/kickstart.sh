install_things()
{
	case "$DISTRO_FAMILY" in 
		debian)
			local -a things_to_install=("$@")
			for thing in "${things_to_install[@]}"; do
				if dpkg -s "$thing" >/dev/null 2>&1; then 
					echo "[ skip ] $thing is already installed"
					continue
				fi
				echo ".......> installing $thing ..."
				if sudo apt-get install -y -qq "$thing" >/dev/null; then
					echo "[  ok  ] $thing installed successfully"
				else
					echo "[  err ] failed to install $thing" >&2
					exit 1
				fi 
			done
			;;
		*)
			echo ">>>>>>>> Unsupported distro: $DISTRO_FAMILY"
			exit 1
			;;
	esac
}
