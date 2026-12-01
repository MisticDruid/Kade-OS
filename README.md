# Mijn Debian

Eigen Linux-distributie op basis van **Debian 13 (trixie)**, met een **XFCE**-desktop.
De ISO kan **live** vanaf USB draaien en bevat de **Debian-installer** (grafisch) om op een schijf te installeren.
De build gebruikt [live-build](https://live-team.pages.debian.net/live-manual/).

## ISO downloaden

Elke push laat GitHub Actions een ISO bouwen (duurt ongeveer 20–40 minuten). Het resultaat verschijnt onder **Releases**:

- `build-<branch>`: testbuild van een branch (wordt bij elke push vervangen)
- `v1.0`, `v1.1`, …: vaste versies; maak er een met `git tag v1.0 && git push --tags`

Zet de ISO op een USB-stick met [balenaEtcher](https://etcher.balena.io/), [Ventoy](https://www.ventoy.net/) of:

```sh
sudo dd if=mijn-debian-amd64.hybrid.iso of=/dev/sdX bs=4M status=progress oflag=sync
```

## Opstarten

- **Live-sessie**: kies "Live system" in het opstartmenu. Je logt automatisch in als `gebruiker`.
- **Installeren**: kies "Graphical install". Taal (Nederlands), tijdzone en mirror zijn al ingevuld via `config/includes.installer/preseed.cfg`.

## Zelf aanpassen

| Wat | Waar |
|---|---|
| Pakketten toevoegen of verwijderen | `config/package-lists/*.list.chroot` |
| Bestanden in het systeem zetten (bijv. `/etc/...`) | `config/includes.chroot/` |
| Standaardbestanden voor nieuwe gebruikers | `config/includes.chroot/etc/skel/` |
| Scripts die tijdens de build draaien | `config/hooks/normal/*.hook.chroot` |
| Basisinstellingen (versie, opstartopties, naam) | `auto/config` |
| Standaardantwoorden voor de installer | `config/includes.installer/preseed.cfg` |

## Lokaal bouwen

Hiervoor heb je Docker nodig (bijv. op je Proxmox-host of in een VM):

```sh
./build.sh
```
