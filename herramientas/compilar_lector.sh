#!/bin/sh
# Compila el lector del tablero (chesscam-core, MIT) para Android arm64. Requiere Rust y el NDK.
set -e
cd "$(dirname "$0")/../native/lector"
B=$(ls -d "${ANDROID_HOME:-/opt/android}"/ndk/*/toolchains/llvm/prebuilt/*/bin | tail -1)
rustup target add aarch64-linux-android
CARGO_TARGET_AARCH64_LINUX_ANDROID_LINKER="$B/aarch64-linux-android24-clang" RUSTFLAGS="-C link-arg=-Wl,-z,max-page-size=16384" \
  cargo build --release --locked --target aarch64-linux-android
cp target/aarch64-linux-android/release/libcis_lector.so ../../android/app/src/main/jniLibs/arm64-v8a/
