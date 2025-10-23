#!/usr/bin/env bash
set -euo pipefail

# Robust installer for Cursor on Debian-based (Kali) systems.
# Goals:
# - Install necessary dependencies
# - Try AppImage install; if that fails, attempt Flatpak install
# - Create a .desktop entry and icon so Cursor appears in the applications menu
# - Add a symlink to /usr/local/bin/cursor for CLI usage

INSTALL_DIR="$HOME/Applications/cursor"
APPIMAGE_NAME="cursor.AppImage"
APPIMAGE_PATH="$INSTALL_DIR/$APPIMAGE_NAME"
DESKTOP_FILE="$HOME/.local/share/applications/cursor.desktop"
ICON_PATH="$INSTALL_DIR/cursor-icon.png"
CURSOR_APPIMAGE_URLS=(
  "https://api2.cursor.sh/updates/download/golden/linux-x64/cursor/1.7"
)

# Official .deb URLs (x64)
CURSOR_DEB_URLS=(
  "https://api2.cursor.sh/updates/download/golden/linux-x64-deb/cursor/1.7"
)
ICON_URLS=()

# Local icon candidates (prefer workspace-provided Cursor.png)
LOCAL_ICON_CANDIDATES=(
  "$PWD/Cursor.png"
  "$PWD/cursor.png"
  "$HOME/.local/share/icons/cursor.png"
)

echo "� Updating apt and ensuring basic packages are present (wget, curl, libfuse2, desktop-file-utils)..."
sudo apt update
sudo apt install -y wget curl libfuse2 desktop-file-utils ca-certificates

mkdir -p "$INSTALL_DIR"

download_file() {
  local url="$1" dest="$2"
  echo "Downloading $url -> $dest"
  if command -v curl >/dev/null 2>&1; then
    curl -fSL --retry 3 --retry-delay 2 -o "$dest" "$url"
  else
    wget -O "$dest" --retry-connrefused --tries=3 --timeout=20 "$url"
  fi
}

install_icon() {
  local sizes=(16 22 24 32 48 64 128 256)
  # Find local icon
  local src=""
  for candidate in "${LOCAL_ICON_CANDIDATES[@]}"; do
    if [ -f "$candidate" ]; then
      src="$candidate"
      break
    fi
  done

  if [ -z "$src" ]; then
    echo "No local icon found; skipping icon installation (desktop entry will use default icon)."
    return 1
  fi

  echo "Using local icon: $src"
  cp "$src" "$ICON_PATH" || true

  # Ensure ImageMagick is installed; auto-install if missing
  if ! command -v magick >/dev/null 2>&1 && ! command -v convert >/dev/null 2>&1; then
    echo "ImageMagick not found — installing 'imagemagick' via apt (requires sudo). Installing non-interactively."
    # Install non-interactively and force config defaults where possible
    sudo apt-get update -qq
    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -o Dpkg::Options::="--force-confnew" imagemagick || true
  fi

  # Generate sizes
  for s in "${sizes[@]}"; do
    dir="$HOME/.local/share/icons/hicolor/${s}x${s}/apps"
    mkdir -p "$dir"
    if command -v magick >/dev/null 2>&1; then
      magick "$src" -resize ${s}x${s} "$dir/cursor.png" || cp "$src" "$dir/cursor.png" || true
    elif command -v convert >/dev/null 2>&1; then
      convert "$src" -resize ${s}x${s} "$dir/cursor.png" || cp "$src" "$dir/cursor.png" || true
    else
      # fallback: copy original into the largest only
      if [ "$s" -eq 256 ]; then
        cp "$src" "$dir/cursor.png" || true
      fi
    fi
  done

  # Update icon cache
  if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -f -t "$HOME/.local/share/icons/hicolor" >/dev/null 2>&1 || true
  fi

  echo "Installed icon sizes: ${sizes[*]}"
  return 0
}

install_appimage() {
  for url in "${CURSOR_APPIMAGE_URLS[@]}"; do
    if download_file "$url" "$APPIMAGE_PATH"; then
      chmod +x "$APPIMAGE_PATH"
      echo "AppImage downloaded to $APPIMAGE_PATH"
      return 0
    else
      echo "Warning: failed to download from $url"
      rm -f "$APPIMAGE_PATH" || true
    fi
  done
  return 1
}

create_symlink() {
  if [ -e "/usr/local/bin/cursor" ] || [ -L "/usr/local/bin/cursor" ]; then
    echo "/usr/local/bin/cursor already exists — skipping symlink creation"
    return 0
  fi
  echo "Creating symlink /usr/local/bin/cursor -> $APPIMAGE_PATH"
  sudo ln -s "$APPIMAGE_PATH" /usr/local/bin/cursor
}

create_desktop_entry() {
  mkdir -p "$(dirname "$DESKTOP_FILE")"
  cat > "$DESKTOP_FILE" <<EOF
[Desktop Entry]
Name=Cursor AI Editor
Comment=Cursor AI Editor
Exec=$APPIMAGE_PATH %U
Icon=cursor
Terminal=false
Type=Application
Categories=Development;IDE;
StartupNotify=true
EOF

  # Make sure desktop file is readable
  chmod 644 "$DESKTOP_FILE" || true

  # Update desktop database for current user
  if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$HOME/.local/share/applications" >/dev/null 2>&1 || true
  fi

  # Update icon cache as well (if GTK icon cache utility available)
  if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -f -t "$HOME/.local/share/icons/hicolor" >/dev/null 2>&1 || true
  fi

  echo "Desktop entry created at $DESKTOP_FILE"
}

install_flatpak() {
  # Try to install via Flatpak as a fallback
  if ! command -v flatpak >/dev/null 2>&1; then
    echo "Flatpak not found — installing flatpak via apt"
    sudo apt install -y flatpak
  fi
  echo "Adding Flathub remote (if missing)"
  if ! flatpak remote-list | grep -q "flathub"; then
    sudo flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
  fi
  echo "Attempting to install Cursor via Flatpak (flatpak install flathub io.cursor.Cursor -y)"
  if flatpak install -y flathub io.cursor.Cursor; then
    echo "Flatpak installation succeeded"
    return 0
  fi
  return 1
}

main() {
  echo "Starting Cursor installer..."

  # Try .deb first (better integration on Debian/Kali), then AppImage, then Flatpak
  if install_deb; then
    echo "Installed via .deb package. Desktop entry should be created by the package."
    echo "✅ Cursor installed via .deb. You should see it in your applications menu."
    return 0
  fi

  if install_appimage; then
    echo "Installed via AppImage."
    install_icon || echo "Icon not available; menu entry will use default icon."
    create_symlink || true
    create_desktop_entry
    echo "✅ Cursor installed via AppImage. You should see it in your applications menu. Run 'cursor' to launch from terminal."
    return 0
  fi

  echo "AppImage install failed — attempting Flatpak fallback."
  if install_flatpak; then
    echo "Creating desktop entry for Flatpak install (desktop files are usually created by Flatpak)."
    echo "✅ Cursor installed via Flatpak. You should see it in your applications menu."
    return 0
  fi

  echo "❌ All install methods failed. Please check your network connection and try again."
  return 2
}

main "$@"
