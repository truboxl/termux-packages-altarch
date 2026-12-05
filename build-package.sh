#!/usr/bin/env bash
set -e

export REPOROOT="$PWD"
export TERMUX_NDK_VERSION_LATEST=$(. "$REPOROOT/termux-packages/scripts/properties.sh"; echo "$TERMUX_NDK_VERSION")
export TERMUX_ARCH
export TERMUX_NDK_VERSION_NUM
export TERMUX_NDK_REVISION

pushd "$REPOROOT/termux-packages"
git reset --hard

case "$1" in
arm-vfpv3-d16)
	TERMUX_ARCH=arm
	# last Android NDK that are built without NEON libs
	TERMUX_NDK_VERSION_NUM=23
	TERMUX_NDK_REVISION=c
	patch -p1 -i "$REPOROOT/ndk23c.patch"
	patch -p1 -i "$REPOROOT/arm-vfpv3-d16.patch"
	;;
arm)
	#TERMUX_ARCH=arm
	#TERMUX_NDK_VERSION_NUM=23
	#TERMUX_NDK_REVISION=c
	#patch -p1 -i "$REPOROOT/ndk23c.patch"
	;;
i686)
	#TERMUX_ARCH=i686
	#TERMUX_NDK_VERSION_NUM=23
	#TERMUX_NDK_REVISION=c
	#patch -p1 -i "$REPOROOT/ndk23c.patch"
	;;
aarch64)
	#TERMUX_ARCH=aarch64
	#TERMUX_NDK_VERSION_NUM=23
	#TERMUX_NDK_REVISION=c
	#patch -p1 -i "$REPOROOT/ndk23c.patch"
	;;
x86_64)
	#TERMUX_ARCH=x86_64
	#TERMUX_NDK_VERSION_NUM=23
	#TERMUX_NDK_REVISION=c
	#patch -p1 -i "$REPOROOT/ndk23c.patch"
	;;
riscv64)
	TERMUX_ARCH=riscv64
	;;
*)
	echo "[!] ERROR: Unsupported option $*"
	exit 1
	;;
esac

# source URL is changed but the version label is kept same or higher
# to avoid build issues from other packages and avoid downloading
# "newer" version during generate-bootstraps.sh phase
case "${TERMUX_NDK_VERSION_NUM}${TERMUX_NDK_REVISION}" in
23c)
	for p in libandroid-stub libc++ ndk-multilib ndk-sysroot vulkan-loader-android; do
		sed \
			-e "s|^TERMUX_PKG_SRCURL=.*|TERMUX_PKG_SRCURL=https://dl.google.com/android/repository/android-ndk-r23c-linux.zip|" \
			-e "s|^TERMUX_PKG_SHA256=.*|TERMUX_PKG_SHA256=6ce94604b77d28113ecd588d425363624a5228d9662450c48d2e4053f8039242|" \
			-e "s|ndk-patches/\$TERMUX_PKG_VERSION|ndk-patches/${TERMUX_NDK_VERSION_NUM}${TERMUX_NDK_REVISION}|" \
			-i "packages/$p/build.sh"
	done
	;;
esac


echo "[*] Showing git diff if exists"
git diff --color=always || :

echo "[*] Set up Android NDK"
./scripts/setup-android-sdk.sh

echo "[*] Deleting output directory"
rm -fr "$REPOROOT/output"

echo "[*] ./build-package.sh -a $TERMUX_ARCH $2"
./build-package.sh -a "$TERMUX_ARCH" "$2"

echo "[*] Moving packages"
mv "output" "$REPOROOT/output"

echo "[*] Generated packages:"
ls -lh "$REPOROOT/output"

popd
