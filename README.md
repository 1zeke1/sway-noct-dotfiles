# zeke's dotfiles

Configurații **Sway + Noctalia** (CachyOS), structurate cu două profile gata de folosit:
- **`desktop`** — dual-monitor (`DP-1` 180Hz VRR + `HDMI-A-1` 144Hz), desktop-uri locale `1–3` pe fiecare monitor (`local-workspace`, `workspace-colors`), gaming rules.
- **`laptop`** — un singur ecran (detectat automat), bară plutitoare rotunjită cu widget nativ `workspaces`, touchpad (`tap`, `natural_scroll`), taste hardware (`Fn` volum/luminozitate), Bluetooth & Power în Control Center.

## Structură

```text
zekes-dotfiles/
├── common/             # Config-uri comune (alacritty, fish, gtk3/4, noctalia, qt)
├── profiles/
│   ├── desktop/        # Sway + bară dual-monitor + scripturi locale
│   └── laptop/         # Sway + bară single-monitor + touchpad & taste laptop
├── wallpapers/         # Wallpaper-e monochrome & gruvbox
├── packages/           # Snapshot pachete (pacman & flatpak)
└── install.sh          # Instalator cu auto-detecție și backup automat
```

## Instalare rapidă

```bash
git clone <url-repo> ~/zekes-dotfiles
cd ~/zekes-dotfiles

# Auto-detectează desktop vs laptop
./install.sh

# Sau forțează profilul dorit
./install.sh laptop
./install.sh desktop

# Preview fără să modifice nimic
./install.sh --dry-run
```

Orice fișier existent este salvat automat în `~/.config-backup-<timestamp>/` înainte să fie înlocuit cu symlink.

## Restaurare pachete (opțional)

```bash
sudo pacman -S --needed - < packages/pacman-explicit.txt
```

## Note utile

- **Icon pack:** `yet-another-monochrome-icon-set` (YAMIS)
  ```bash
  git clone --depth 1 https://bitbucket.org/dirn-typo/yet-another-monochrome-icon-set.git ~/.local/share/icons/yet-another-monochrome-icon-set
  gtk-update-icon-cache -f -t ~/.local/share/icons/yet-another-monochrome-icon-set
  ```
- **Night Light:** programat automat `22:00` → `07:00` (`4000K` noaptea / `6500K` ziua).
- **Bară Noctalia:** floating, colțuri rotunjite (`radius = 12`), transparență `0.80`, animații activate.
- **Wallpaper-e:** legate în `~/Pictures/Wallpapers/zeke`.
