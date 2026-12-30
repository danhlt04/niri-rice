#!/usr/bin/env bash
# Rice cho Niri + Noctalia 5 + Alacritty.
# Cai dat:     bash install.sh
# Tra ve goc:  bash install.sh restore
set -euo pipefail

src="$(cd "$(dirname "$0")" && pwd)/config"
niri_dir="$HOME/.config/niri"
alac_dir="$HOME/.config/alacritty"
noc_dir="$HOME/.config/noctalia"
noc_state="$HOME/.local/state/noctalia/settings.toml"
root="$HOME/rice-saoluu"
fetch="$HOME/.config/fastfetch/config.jsonc"
wall="$HOME/Pictures/Wallpapers/pink_cherry.jpg"
wall_url="https://raw.githubusercontent.com/noclueatthis/niri-noctalia-dotfiles/main/wallpapers/pink_cherry.jpg"

if [ "${1:-}" = "restore" ]; then
    # ban sao luu cu nhat = trang thai truoc khi rice
    old="$(find "$root" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort | head -n 1)"
    [ -n "$old" ] || { echo "Khong co ban sao luu."; exit 1; }
    cp -r "$old/niri/." "$niri_dir/"
    cp -r "$old/alacritty/." "$alac_dir/"
    [ -f "$old/alacritty/alacritty.toml" ] || rm -f "$alac_dir/alacritty.toml"
    rm -f "$niri_dir/rice.kdl" "$noc_dir/zz-rice.toml"
    # ban sao luu cua script cu khong co noctalia -> khong dong vao cai dat Noctalia
    if [ -d "$old/noctalia" ]; then
        cp -r "$old/noctalia/." "$noc_dir/"
        if [ -f "$old/settings.toml" ]; then cp "$old/settings.toml" "$noc_state"; else rm -f "$noc_state"; fi
    fi
    if [ -f "$root/fastfetch.goc" ]; then
        cp "$root/fastfetch.goc" "$fetch"
    elif cmp -s "$src/fastfetch/config.jsonc" "$fetch"; then
        rm "$fetch"
    fi
    echo "Da tra ve ban: $old (dang xuat roi dang nhap lai)."
    exit 0
fi

[ -f "$niri_dir/config.kdl" ] || { echo "Khong thay $niri_dir/config.kdl, dung."; exit 1; }
[ -d "$src" ] || { echo "Khong thay thu muc $src, hay chep ca project."; exit 1; }

mkdir -p "$root" "$alac_dir" "$noc_dir" "$(dirname "$wall")"
backup="$(mktemp -d "$root/$(date +%Y%m%d-%H%M%S-%N)-XXXX")"
cp -r "$niri_dir" "$backup/niri"
cp -r "$alac_dir" "$backup/alacritty"
cp -r "$noc_dir" "$backup/noctalia"
[ -f "$noc_state" ] && cp "$noc_state" "$backup/settings.toml"

# ---------- Niri ----------
cp "$src/niri/rice.kdl" "$niri_dir/rice.kdl"
grep -q 'include "./rice.kdl"' "$niri_dir/config.kdl" ||
    printf '\ninclude "./rice.kdl"\n' >> "$niri_dir/config.kdl"

if command -v niri >/dev/null && ! niri validate; then
    cp "$backup/niri/config.kdl" "$niri_dir/config.kdl"
    echo "Niri bao loi, da tra lai config.kdl cu. Chup man hinh loi o tren."
    exit 1
fi

# ---------- Alacritty ----------
cp "$src/alacritty/alacritty.toml" "$alac_dir/alacritty.toml"

# ---------- fastfetch ----------
mkdir -p "$(dirname "$fetch")"
if [ -f "$fetch" ] && [ ! -f "$root/fastfetch.goc" ] && ! cmp -s "$src/fastfetch/config.jsonc" "$fetch"; then
    cp "$fetch" "$root/fastfetch.goc"
fi
cp "$src/fastfetch/config.jsonc" "$fetch"

# ---------- Noctalia ----------
cp "$src/noctalia/zz-rice.toml" "$noc_dir/zz-rice.toml"
if command -v noctalia >/dev/null && ! noctalia config validate; then
    rm "$noc_dir/zz-rice.toml"
    [ -f "$backup/noctalia/zz-rice.toml" ] && cp "$backup/noctalia/zz-rice.toml" "$noc_dir/"
    echo "Canh bao: Noctalia bao loi, da bo phan thanh bar. Chup man hinh loi o tren."
fi

# ---------- Hinh nen, mau ----------
if [ ! -s "$wall" ]; then
    curl -fL -o "$wall.tmp" "$wall_url" && mv "$wall.tmp" "$wall" ||
        echo "Canh bao: khong tai duoc hinh nen (kiem tra mang)."
fi
if command -v noctalia >/dev/null; then
    noctalia msg color-scheme-set builtin "Rosé Pine" || echo "Canh bao: khong doi duoc mau Noctalia."
    [ -s "$wall" ] && { noctalia msg wallpaper-set "$wall" || echo "Canh bao: khong dat duoc hinh nen."; }
fi

echo "Xong. Ban cu luu o: $backup"
