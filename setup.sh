#!/bin/bash
set -e

echo "Starting setup..."

NDK_VERSION="r26d"
NDK_ZIP="android-ndk-${NDK_VERSION}-linux.zip"
NDK_DIR="$PWD/android-ndk-${NDK_VERSION}"
NDK_URL="https://dl.google.com/android/repository/${NDK_ZIP}"

YARN_KEYRING="/etc/apt/keyrings/yarn.gpg"
YARN_LIST="/etc/apt/sources.list.d/yarn.list"

# Yarn repo
echo "Checking Yarn repo..."

if [ ! -f "$YARN_KEYRING" ]; then
  echo "Adding Yarn key..."
  sudo mkdir -p /etc/apt/keyrings
  curl -sS https://dl.yarnpkg.com/debian/pubkey.gpg \
    | sudo gpg --dearmor -o "$YARN_KEYRING"
else
  echo "Yarn key already exists"
fi

if [ ! -f "$YARN_LIST" ]; then
  echo "Adding Yarn repo..."
  echo "deb [signed-by=$YARN_KEYRING] https://dl.yarnpkg.com/debian stable main" \
    | sudo tee "$YARN_LIST"
else
  echo "Yarn repo already exists"
fi

# System update
echo "Updating system..."
sudo apt-get update -y

# Install packages
echo "Installing build tools..."

PACKAGES=(
  build-essential clang lld make cmake ninja-build pkg-config
  autoconf automake libtool zip unzip curl wget git python3
)

for pkg in "${PACKAGES[@]}"; do
  if dpkg -s "$pkg" >/dev/null 2>&1; then
    echo "$pkg already installed"
  else
    sudo apt-get install -y "$pkg"
  fi
done

# Download NDK (skip if exists)
if [ ! -d "$NDK_DIR" ]; then
  if [ ! -f "$NDK_ZIP" ]; then
    echo "Downloading Android NDK (${NDK_VERSION})..."
    wget -q --show-progress "$NDK_URL"
  else
    echo "NDK zip already downloaded"
  fi

  echo "Extracting NDK..."
  unzip -q "$NDK_ZIP"
else
  echo "NDK already extracted"
fi

# Environment variables (no duplicates)
echo "Setting environment variables..."

add_to_bashrc() {
  LINE="$1"
  grep -qxF "$LINE" ~/.bashrc || echo "$LINE" >> ~/.bashrc
}

add_to_bashrc ""
add_to_bashrc "# Android NDK setup"
add_to_bashrc "export ANDROID_NDK=${NDK_DIR}"
add_to_bashrc "export TOOLCHAIN=\$ANDROID_NDK/toolchains/llvm/prebuilt/linux-x86_64"
add_to_bashrc "export PATH=\$TOOLCHAIN/bin:\$PATH"

# Apply immediately
export ANDROID_NDK="$NDK_DIR"
export TOOLCHAIN="$ANDROID_NDK/toolchains/llvm/prebuilt/linux-x86_64"
export PATH="$TOOLCHAIN/bin:$PATH"

# Verify toolchain
echo "Verifying toolchain..."

if ls "$TOOLCHAIN/bin" | grep -q clang; then
  echo "Toolchain OK"
else
  echo "Toolchain not found!"
  exit 1
fi

echo "Setup complete"
echo "NDK Path: $ANDROID_NDK"
echo "Toolchain: $TOOLCHAIN"

