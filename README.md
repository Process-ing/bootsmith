# bootsmith

Single-file POSIX-compliant script to download ISO images and easily prepare multiple Ventoy USB sticks.

> [!NOTE]
> This script was developed in the context of the Linux Installation Party, carried out by [NIAEFEUP](https://github.com/NIAEFEUP).

## Features

- Download ISO images from the URLs defined in `iso.conf`
- Install Ventoy on the given USB device, mount and copy the ISO images onto it

## Requirements

This script is intended to run on Linux systems with the following commands available:

- `sudo`
- `aria2c`
- `ventoy`

Make sure the script is executable:

```sh
chmod +x bootsmith
```

## Quickstart

1. Edit `iso.conf` to add the ISO image URLs you want to use (see [Configuration](#configuration)).

2. Download the ISO images:

```sh
./bootsmith --download-only
```

3. Prepare the USB stick with Ventoy and copy the ISO images onto it (this will erase all data on the USB stick!):

```sh
sudo ./bootsmith /dev/sdX
```

## Configuration

To define the ISO images used, edit `iso.conf` and add each ISO download URL on a unique line.

Example `iso.conf`:
```
https://glua.ua.pt/pub/ubuntu-releases/24.04.3/ubuntu-24.04.3-desktop-amd64.iso  # Ubuntu
https://mirror.rznet.fr/endeavouros/iso/EndeavourOS_Mercury-Neo-2025.03.19.iso   # EndeavourOS
```

> [!NOTE]
> The URLs need to be found by hand. Only use official mirrors and prefer mirrors on your country/region for faster downloads.

## Usage

Firstly, you should download the ISO images with the following command:

```sh
./bootsmith --download-only
```

Then, to prepare the USB stick, run:

```sh
sudo ./bootsmith /dev/sdX
```

Replace `/dev/sdX` with your USB device (e.g. `/dev/sdb`). The script must be run with sudo. You can prepare multiple USB sticks in parallel by running the command in different terminals simultaneously.

> [!IMPORTANT]
> Make sure to backup any important data on the USB stick, as this process will erase all data on the device!

You can check all the available options with:

```sh
./bootsmith --help
```