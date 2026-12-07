# Kade OS

*Kade* (Dutch for "quay": where containers are loaded and unloaded) is a desktop Linux distribution based on **Debian 13 (trixie)** with the **XFCE** desktop.
The ISO runs as a **live system** from USB and includes the graphical **Debian installer**.
It is built with [live-build](https://live-team.pages.debian.net/live-manual/).

## Features

- **Kade AI**: your own private AI assistant, one click away. It runs completely on your computer, with no account and no data sent to an online AI service
- **XFCE desktop** with Firefox, file manager, text editor, image viewer, Wi-Fi, Bluetooth and sound
- **Multilingual**: all locales, Firefox in every language, fonts for all scripts (Latin, Cyrillic, Greek, Arabic, Hebrew, Devanagari, Chinese, Japanese, Korean)
- **App store**: GNOME Software with Debian packages and [Flathub](https://flathub.org) apps
- **Kade OS look**: own wallpaper, boot menu, boot animation and logo
- **Docker Engine + Docker Compose** from the official Docker repository
- **Automatic updates**: an installed system installs all Debian and Docker updates by itself every day
- **VM-ready**: QEMU guest agent and SPICE agent for Proxmox/KVM
- **Fresh ISO every week**, built automatically with GitHub Actions

## Download

Kade OS comes in two editions. Each has its own release, so you can use one or the other:

| Edition | For | Release | File |
|---|---|---|---|
| **Desktop** | PC, laptop or VM, with XFCE desktop, live system and installer | `desktop-1.1` (Latest) | `kade-os-amd64.hybrid.iso` |
| **Server (LXC)** | Proxmox container without desktop | `server-1.1` | `kade-os-server_13_amd64.tar.zst` |

- The newest version is rebuilt every Monday, so its download always contains the latest Debian and Docker updates.
- A new version is published by creating a version tag, e.g. `1.1` or `v1.1`. Both releases (`desktop-…` and `server-…`) are then built automatically.

A GitHub release file can be at most 2 GiB. A larger ISO is split into parts. Download all parts and `SHA256SUMS` into one folder, then join them.

Linux / macOS:

```sh
cat kade-os-amd64.hybrid.iso.part-* > kade-os-amd64.hybrid.iso
sha256sum -c SHA256SUMS
```

Windows (PowerShell):

```powershell
cmd /c copy /b kade-os-amd64.hybrid.iso.part-00 + kade-os-amd64.hybrid.iso.part-01 kade-os-amd64.hybrid.iso
(Get-FileHash .\kade-os-amd64.hybrid.iso -Algorithm SHA256).Hash
Get-Content .\SHA256SUMS
```

Write the ISO to a USB stick with [balenaEtcher](https://etcher.balena.io/), [Ventoy](https://www.ventoy.net/) or `dd`.

## Usage

- **Live system**: choose *Live system* in the boot menu. After start-up you choose your language; the desktop restarts in that language and keyboard layout. You can change it later via *Settings → Language (live session)*. The live user is `user` and needs no password.
- **Install**: choose *Graphical install*. The installer asks for your language, country, keyboard and time zone, and the installed system uses them.

## Kade OS Server (LXC template for Proxmox)

The **`server-…`** release (currently `server-1.1`) contains **`kade-os-server_13_amd64.tar.zst`**: a Proxmox LXC container template without a desktop. It has the same base as the desktop:

- Debian 13 (trixie), minimal
- Docker Engine + Docker Compose (official Docker repository)
- Automatic daily updates for Debian, security fixes and Docker
- All languages available (`locales-all`), English by default
- SSH server, `sudo`, `curl`, `nano`, `htop`

### Install on Proxmox

1. In Proxmox, open your storage → **CT Templates** → **Download from URL**, and paste the URL of `kade-os-server_13_amd64.tar.zst` from the newest `server-…` release. Or download the file and use **Upload**.
2. Click **Create CT** and choose the template. Proxmox sets the hostname, network, root password and SSH keys.
3. **For Docker**, open *Options → Features* on the container and enable **nesting** and **keyctl**. Or run on the Proxmox host:

   ```sh
   pct set <CTID> --features nesting=1,keyctl=1
   ```

4. Start the container and log in as `root`.

Change the language with `echo LANG=nl_NL.UTF-8 > /etc/default/locale` and log in again.

Build it locally with `./build-lxc.sh` (Docker is required).

## Kade AI

Kade AI is a private AI chat that runs on your own machine: [Ollama](https://ollama.com) runs the AI models and [Open WebUI](https://openwebui.com) gives you a chat page in the browser.
Everything runs in Docker. Your questions, chats and models stay on your machine.

- **Desktop:** double-click **Kade AI** on the desktop (or find it in the menu). The first time it sets itself up and downloads about 6 GB, then the chat opens in Firefox.
- **Server (LXC):** run `kade-ai start` and open `http://<container-ip>:3000` from any device in your network.

The first account you create on the chat page becomes the administrator.
Recommended: 8 GB RAM and 15 GB free disk space. In Proxmox, give the container at least 20 GB of disk.

| Command | What it does |
|---|---|
| `kade-ai start` | Download (first time) and start Kade AI with the default model `qwen3:4b` |
| `kade-ai stop` | Stop Kade AI; chats and models are kept |
| `kade-ai status` | Show whether it is running and the address |
| `kade-ai update` | Update to the newest version |
| `kade-ai model llama3.2:3b` | Download another model (see the [Ollama library](https://ollama.com/library)) |
| `kade-ai models` | List downloaded models |

Settings: `KADE_AI_PORT` (default `3000`) and `KADE_AI_MODEL` (default `qwen3:4b`), e.g. `sudo KADE_AI_PORT=8080 kade-ai start`.

## Docker

```sh
docker run hello-world
docker compose up -d
```

The live user and the user created during installation are in the `docker` group, so `sudo` is not needed.

## Automatic updates

`unattended-upgrades` installs **all** updates (Debian, security and Docker) every day. See `config/includes.chroot/etc/apt/apt.conf.d/52kade-os-updates`.

- The system does not reboot automatically. A new kernel is used after the next reboot.
- No updates run in the live session.
- The log is in `/var/log/unattended-upgrades/`.

## Customising

| What | Where |
|---|---|
| Add or remove packages | `config/package-lists/*.list.chroot` |
| Add files to the system (e.g. `/etc/...`) | `config/includes.chroot/` |
| Scripts that run during the build | `config/hooks/normal/*.hook.chroot` |
| Base settings (release, boot options, name) | `auto/config` |
| Installer defaults | `config/includes.installer/preseed.cfg` |
| Logo, boot screens (sources in `artwork/`) | `artwork/boot/`, `config/includes.chroot/usr/share/plymouth/themes/kade-os/` |
| Wallpaper (source: `artwork/kade-os-wallpaper.svg`) | `config/includes.chroot/usr/share/backgrounds/kade-os/` |
| Languages offered in the live session | `config/includes.chroot/usr/local/bin/live-language` |

## Building locally

Requires Docker:

```sh
./build.sh
```

## How Kade OS is made

Kade OS is a hobby project by one person. It was built with a lot of help from an AI coding assistant and tested by running it in virtual machines (Proxmox and QEMU).

You don't have to trust it blindly. Everything can be checked:

- **Unmodified Debian packages.** Kade OS installs packages straight from the official Debian archive (deb.debian.org) and Docker from Docker's official repository (download.docker.com). There is no Kade OS package repository and no package is changed.
- **Small, readable additions.** Everything Kade OS adds is in this repository: configuration files, artwork and a few short shell scripts, mainly in [`config/includes.chroot/`](config/includes.chroot), [`config/hooks/`](config/hooks) and [`lxc/`](lxc).
- **Built in public.** Every ISO and LXC template is built by [GitHub Actions](.github/workflows) from this repository. The build logs are public, and every release has a `SHA256SUMS` file to check your download.
- **Build it yourself.** With `./build.sh` (desktop) or `./build-lxc.sh` (server) you get the same images on your own machine.

Found a problem or have an idea? Please [open an issue](https://github.com/MisticDruid/Kade-OS/issues). Feedback is very welcome.

## License

- **Build configuration and scripts**: [GNU General Public License v3.0](LICENSE). You may use, change and share them, as long as derived work is also GPL-3.0.
- **Artwork** (logo, wallpaper, boot screens): [Creative Commons Attribution-ShareAlike 4.0](LICENSE-ARTWORK.txt). You may use and change it with credit to the Kade OS Project, under the same license.
- **Software in the ISO and LXC template** keeps its own license (Debian, Docker, Firefox and others).

Copyright © 2026 The Kade OS Project.

## Disclaimer

Kade OS is an unofficial derivative and is not affiliated with or endorsed by the Debian Project or Docker, Inc. Debian is a registered trademark of Software in the Public Interest, Inc. Docker is a trademark of Docker, Inc.
