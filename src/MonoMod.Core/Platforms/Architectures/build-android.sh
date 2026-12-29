#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
bin="${ANDROID_NDK_HOME:?Set ANDROID_NDK_HOME}/toolchains/llvm/prebuilt/${ANDROID_NDK_HOST:-linux-x86_64}/bin"
# Android does not expose libgcc_s or the runtime's private unwind symbols.
flags=(-shared -s -Wl,--eh-frame-hdr,-z,now,-z,noexecstack,-z,max-page-size=16384,--no-undefined,--exclude-libs,ALL -lunwind)
"$bin/aarch64-linux-android24-clang" arm64/exhelper_linux_macos_arm64.S "${flags[@]}" -o arm64/exhelper_android_arm64.so
(
    cd x86_64
    obj=$(mktemp --suffix=.o)
    trap 'rm -f "$obj"' EXIT
    nasm -f elf64 -Ox exhelper_linux_x86_64.asm -o "$obj"
    "$bin/x86_64-linux-android24-clang" "$obj" "${flags[@]}" -o exhelper_android_x86_64.so
)
