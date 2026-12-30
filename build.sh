#!/usr/bin/env bash
set -euo pipefail
sudo apt-get update -qq
sudo apt-get install -y clang-14 llvm-14 lld-14 gcc-aarch64-linux-gnu gcc-arm-linux-gnueabi bc flex bison libssl-dev libelf-dev zip libncurses-dev
export PATH=/usr/lib/llvm-14/bin:$PATH
fetch_source() {
  git init -q "$1"
  git -C "$1" fetch --depth=1 "https://github.com/$2.git" "$3"
  git -C "$1" checkout -q --detach FETCH_HEAD
  test "$(git -C "$1" rev-parse HEAD)" = "$3"
}
fetch_source linux camellia-devs/kernel_xiaomi_mt6833 56fa4c938c73d721341bba905790a46259192c60
git clone --branch v1.1.1 --single-branch https://github.com/KernelSU-Next/KernelSU-Next.git linux/KernelSU-Next
test "$(git -C linux/KernelSU-Next rev-parse HEAD)" = 0d6bdc6364cbfc73517dcfdf7ab23b0ba8045553
cd linux
ln -s ../KernelSU-Next/kernel drivers/kernelsu
echo 'obj-$(CONFIG_KSU) += kernelsu/' >> drivers/Makefile
sed -i '/^endmenu/i source "drivers/kernelsu/Kconfig"' drivers/Kconfig
export ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- CROSS_COMPILE_ARM32=arm-linux-gnueabi-
build() { make O=out LLVM=1 LLVM_IAS=1 CC=clang "$@"; }
build camellia_defconfig
scripts/config --file out/.config -e KPROBES -e OVERLAY_FS -e KSU -e KSU_KPROBES_HOOK -d KSU_DEBUG
build olddefconfig
for option in MACH_MT6833 TOUCHSCREEN_NT36672C KSU KSU_KPROBES_HOOK; do
  grep -x "CONFIG_$option=y" out/.config
done
# Trigger the upstream v1.1.1 compatibility edits before compiling fs/namespace.o.
make -f drivers/kernelsu/Makefile --eval='prepare_ksu: ; @true' srctree=. src=drivers/kernelsu prepare_ksu
grep -q '^int path_umount' fs/namespace.c
grep -q '^int path_umount' fs/internal.h
build -j"$(nproc)" Image.gz >compile.log || { tail -40 compile.log; exit 1; }
grep -m1 ' kernelsu_init$' out/System.map
mkdir ../result
cp out/arch/arm64/boot/Image.gz ../result/
cp out/.config ../result/config.txt
cp out/include/config/kernel.release ../result/
cd ../result
gzip -t Image.gz
sha256sum Image.gz config.txt kernel.release | tee SHA256SUMS
