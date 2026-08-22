# Matrix theme

The i3 session uses one Matrix profile. It is designed for a virtual desktop
accessed locally or through XRDP, while keeping the configuration small and
understandable. Debian 13 is the currently tested platform, not a project
requirement.

## Visual components

| Component | Configuration |
|---|---|
| Palette | Black and Matrix green |
| Windows | 2 px borders and consistent gaps |
| Bar | Bottom position, aligned with window gaps |
| Rofi | Full-height side launcher with Matrix icons |
| GTK | Adwaita Dark with green accents and Matrix-Icons |
| Wallpaper | Local untracked images, with black fallback |

The standard installer applies the complete profile and downloads Matrix-Icons
automatically. Installation stops if the official archive cannot be downloaded
or its published MD5 checksum does not match.

`Control+Shift+B` rotates wallpapers stored locally under `local/wallpapers/`.
That directory is ignored by Git and is not distributed. A solid black
background is used when no local image is available.

## Compositor

Picom uses XRender without blur, shadows or fading. Active windows use 93%
opacity and inactive windows 88%. Firefox, floating terminals, Rofi, the bar and
desktop components remain opaque. Full repainting is enabled because partial
damage tracking can cause rendering artefacts in xorgxrdp sessions.

`Control+Shift+O` toggles Picom when a remote session needs a lighter setup.

## Matrix-Icons source

The historical `Matrix-Icons` theme is not stored in this repository because it
expands to almost 1 GB. The installer reads the current download URL and MD5
checksum from the [original Matrix Theme page](https://www.opendesktop.org/p/1408729),
verifies the archive and extracts only `Matrix-Icons`.

## Deliberately excluded

The old personal desktop was used only as a reference. This repository does not
include caches, histories, editor databases, lock-screen scripts, laptop battery
or Wi-Fi blocks, hard-coded network interfaces, or local runtime state.
