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

## Per-machine config overlays

Machine-specific deltas live in `config.work.yml` / `config.home.yml` next to
`config.yml`. Keep the shared setup in `config.yml`; an overlay holds only the
keys that differ on that machine (records merge per key, lists replace the base
list wholesale, a missing overlay is a startup error).

Select one per machine in the shell rc:

```bash
# export PI_CONFIG_FILES="$HOME/repos/dotfiles/.omp/agent/config.work.yml"
# export PI_CONFIG_FILES="$HOME/repos/dotfiles/.omp/agent/config.home.yml"
```

or pass it per launch: `omp --config ~/.omp/agent/config.work.yml`.
