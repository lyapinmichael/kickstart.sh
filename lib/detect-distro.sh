detect_distro()
{
	. /etc/os-release
	case "$ID" in
		debian|ubuntu|linuxmint)
			DISTRO_FAMILY="debian"
			;;
		*)
			echo "Distro not supported yet: $ID"
			exit 1
			;;
	esac
}
