# omp configuration

## Bootstrap

One piece installs outside this repo — observational-memory as an omp plugin,
pinned to the tested commit:

```bash
omp plugin install github:amosblomqvist/pi-observational-memory#78a1efc
```

To bump the pin: `omp plugin install github:amosblomqvist/pi-observational-memory#<new-sha>`,
then update the sha here to match `~/.omp/plugins/package.json`.

You may also need to install yt-dlp

```bash
sudo pacman -Su yt-dlp
```
