#!/bin/sh

DOWNLOAD_ONLY=0

usage() {
    cat << EOF
Usage:
    $0 <usb-device>
    $0 -d | --download-only
    $0 -h | --help

Options:
  -d, --download-only  Only download ISO files (recommended before first use)
  -h, --help           Show this screen
EOF
}

check_sudo() {
    if [ "$EUID" -ne 0 ]; then
        echo "This script must be run as root. Please run with sudo." >&2
        exit 1
    fi

    SUDO_USER=$(logname 2>/dev/null || echo "$USER")
    if [ -z "$SUDO_USER" ]; then
        echo "Could not determine the non-root user. Please run the script with sudo from a non-root user." >&2
        exit 1
    fi
}

check_usb() {
    if [ -z "$USB_DEVICE" ]; then
        echo "Error: No USB device specified."
        usage
        exit 1
    fi

    if [ ! -b "$USB_DEVICE" ]; then
        echo "Error: $USB_DEVICE is not a valid block device."
        exit 1
    fi
}

check_deps() {
    if ! command -v sudo aria2c dd ventoy > /dev/null 2>&1; then
        echo "Error: sudo is not installed. Please install sudo and try again."
        exit 1
    fi
}

download_isos() {
    echo "Downloading ISO files..."

    if [ -n "$SUDO_USER" ]; then
        sudo -u "$SUDO_USER" aria2c -i iso.conf -j 4 -x 16 -s 16 --continue=true -d ./iso || { echo "Download failed"; exit 1; }
    else
        aria2c -i iso.conf -j 4 -x 16 -s 16 --continue=true -d ./iso || { echo "Download failed"; exit 1; }
    fi

}

install_ventoy() {
    echo "Installing Ventoy on $USB_DEVICE..."
    printf 'y\ny' | sudo ventoy -I "$USB_DEVICE" || { echo "Ventoy installation failed"; exit 1; }

    PART="$(lsblk -nr -o NAME,TYPE "$USB_DEVICE" | awk '$2=="part" {print $1; exit}')"
    [ -z "$PART" ] && { echo "No partition found"; exit 1; }
    PART="/dev/$PART"

    MOUNT_POINT=$(mktemp -d)
    mount "$PART" "$MOUNT_POINT" || { echo "mount failed"; rmdir "$MOUNT_POINT"; exit 1; }
}

copy_isos() {
    echo "Copying ISO files to Ventoy partition..."
    for iso in ./iso/*.iso; do
        echo "Copying $iso..."
        dd if="$iso" of="$MOUNT_POINT/$(basename "$iso")" bs=4M oflag=direct conv=fdatasync status=progress || { echo "Failed to copy $iso"; sudo umount "$MOUNT_POINT"; rmdir "$MOUNT_POINT"; exit 1; }
    done
}

cleanup() {
    echo "Cleaning up..."
    umount "$MOUNT_POINT" || { echo "Failed to unmount $MOUNT_POINT"; exit 1; }
    rmdir "$MOUNT_POINT"
}

# Go to the script's directory
cd "$(dirname "$0")" || { echo "Failed to change directory"; exit 1; }

parse_arg() {
    if [ -z "$USB_DEVICE" ]; then
        USB_DEVICE="$1";
    else
        echo "Unexpected argument: $1" >&2; usage; exit 1
    fi
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        -d|--download-only)
            DOWNLOAD_ONLY=1; shift;;
        -h|--help)
            usage; exit 0;;
        --)
            shift
            while [ "$#" -gt 0 ]; do
                parse_arg "$1"; shift
            done;;
        -*)
            echo "Unknown option: $1" >&2; usage; exit 1;;
        *)
            parse_arg "$1"; shift;;
    esac
done


if [ "$DOWNLOAD_ONLY" -eq 1 ]; then
    check_deps
    download_isos
    echo "Downloads completed successfully!"
    exit 0
fi

check_sudo
check_usb
download_isos
install_ventoy
copy_isos
cleanup

echo "USB setup completed successfully!"
