#!/bin/bash
set -e

NDK=$ANDROID_NDK
TOOLCHAIN=$NDK/toolchains/llvm/prebuilt/linux-x86_64
PACKAGE_NAME=com.logicodeum.ide
PREFIX=/data/data/$PACKAGE_NAME/files/usr

build() {
  ARCH=$1
  echo "Building $ARCH"

  case $ARCH in
    arm64)
      TARGET=aarch64-linux-android
      API=24
      ;;
    arm)
      TARGET=armv7a-linux-androideabi
      API=21
      ;;
    x86)
      TARGET=i686-linux-android
      API=21
      ;;
    x86_64)
      TARGET=x86_64-linux-android
      API=24
      ;;
  esac

  export CC="$TOOLCHAIN/bin/${TARGET}${API}-clang --sysroot=$TOOLCHAIN/sysroot"
  export CXX="$TOOLCHAIN/bin/${TARGET}${API}-clang++ --sysroot=$TOOLCHAIN/sysroot"
  export AR=$TOOLCHAIN/bin/llvm-ar
  export RANLIB=$TOOLCHAIN/bin/llvm-ranlib
  export STRIP=$TOOLCHAIN/bin/llvm-strip
  export CFLAGS="-fPIC"
  export LDFLAGS=""

  BUILD_DIR="build-$ARCH"
  rm -rf "$BUILD_DIR"
  mkdir -p "$BUILD_DIR"
  cd "$BUILD_DIR"

  ../configure \
    --prefix=$PWD/build/$PREFIX \
    --shared \
    --uname=Linux

  make -j$(nproc)
  make install

  cd ..
}

for arch in arm64 arm x86 x86_64; do
  build $arch
done
