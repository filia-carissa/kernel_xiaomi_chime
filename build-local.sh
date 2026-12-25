#!/bin/bash
DEFCONFIG="vendor/chime_defconfig"
CLANG_DIR="$HOME/greenforce-clang"
export PATH="$CLANG_DIR/bin:$PATH"
export KBUILD_BUILD_USER="ɴ֟፝͠emesis⦮ ⦯"
export KBUILD_BUILD_HOST="RIVER STONES"
export ARCH=arm64
export SUBARCH=arm64
export USE_CCACHE=1
export CCACHE_EXEC=$(which ccache)
export CCACHE_DIR="$HOME/.ccache_kernel"
ccache -M 20G

ZIP_NAME="ExtremeChime-Kern-$(date +%Y%m%d-%H%M).zip"
AK3_DIR="$(pwd)/../anykernel3"

export KCFLAGS="-Wno-error -Wno-unused-variable -Wno-unused-function -Wno-pointer-sign -Wno-address-of-packed-member"

mkdir -p out
echo -e "\nGenerating defconfig: $DEFCONFIG"

make O=out \
     ARCH=arm64 \
     SUBARCH=arm64 \
     CC="ccache clang" \
     LLVM=1 \
     LLVM_IAS=1 \
     LD=ld.lld \
     $DEFCONFIG

./scripts/config --file out/.config \
    -d LTO_NONE \
    -e LTO_CLANG \
    -e THINLTO \
    -e LTO_CLANG_THIN \
    -e RELR \
    -d SHADOW_CALL_STACK

make O=out \
     ARCH=arm64 \
     SUBARCH=arm64 \
     CC="ccache clang" \
     LLVM=1 \
     LLVM_IAS=1 \
     LD=ld.lld \
     olddefconfig

CORES=$(nproc --all)
COMPILER_CC="ccache clang"
    
make -j$CORES O=out \
     ARCH=arm64 \
     SUBARCH=arm64 \
     quiet=quiet_ \
     LLVM=1 \
     LLVM_IAS=1 \
     LD=ld.lld \
     AR=llvm-ar \
     NM=llvm-nm \
     OBJCOPY=llvm-objcopy \
     OBJDUMP=llvm-objdump \
     STRIP=llvm-strip \
     CC="$COMPILER_CC" \
     HOSTCC="ccache clang" \
     HOSTCXX="ccache clang++" \
     HOSTLD="ld.lld" \
     CLANG_TRIPLE=aarch64-linux-gnu- \
     CROSS_COMPILE=aarch64-linux-gnu- \
     CROSS_COMPILE_COMPAT=arm-linux-gnueabi- \
     Image.gz

ccache -s

kernel="out/arch/arm64/boot/Image.gz"
# dtb_dir="out/arch/arm64/boot/dts/vendor/qcom"
# dtb="out"

if [ -f "$kernel" ]; then
    echo -e "\n====================================="
    echo -e "COMPILE SUCCESSFUL"
    echo -e "-------------------------------------"

    cp "$kernel" "$AK3_DIR/Image.gz"
    cd "$AK3_DIR" || exit 1
    zip -r9 "$ZIP_NAME" * -x .git README.md *placeholder
    cd - >/dev/null || exit 1
    mv "$AK3_DIR/$ZIP_NAME" out/
fi
