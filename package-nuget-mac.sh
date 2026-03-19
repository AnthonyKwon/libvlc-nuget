#!/bin/bash
set -e

version=${1:?"Usage: $0 <libvlc version>"}
downloadUrlx64="https://get.videolan.org/vlc/$version/macosx/vlc-$version-intel64.dmg"
downloadUrlArm64="https://get.videolan.org/vlc/$version/macosx/vlc-$version-arm64.dmg"

# create .cache directory
[ -d .cache ] || mkdir .cache

cd .cache
curl -Lsf "$downloadUrlx64.sha256" | shasum -cs -a 256 || curl -LfO $downloadUrlx64
curl -Lsf "$downloadUrlArm64.sha256" | shasum -cs -a 256 || curl -LfO $downloadUrlArm64
cd ..

# 7-zip always return Header Error for extracting dmg, ignore it
echo "extracting vlc..."
7z x ./.cache/vlc-$version-intel64.dmg -o./.cache/x64 || true
7z x ./.cache/vlc-$version-Arm64.dmg -o./.cache/arm64 || true

echo "copying x64 dlls, libs and headers files..."
rm -rf build/osx-x64/lib/
mkdir -p build/osx-x64/lib/vlc/
cp -a -R ./.cache/x64/VLC\ media\ player/VLC.app/Contents/MacOS/{share/hrtfs,share/lua,plugins} build/osx-x64/lib/vlc/
cp -a ./.cache/x64/VLC\ media\ player/VLC.app/Contents/MacOS/lib/{libvlc.*.dylib,libvlccore.*.dylib} build/osx-x64/lib/
cd build/osx-x64/lib
ln -s libvlc.*.dylib libvlc.dylib
ln -s libvlccore.*.dylib libvlccore.dylib
rm vlc/plugins/plugins.dat
cd ../../..

echo "copying ARM64 dlls, libs and headers files..."
rm -rf build/osx-arm64/lib/
mkdir -p build/osx-arm64/lib/vlc/
cp -a -R ./.cache/arm64/VLC\ media\ player/VLC.app/Contents/MacOS/{share/hrtfs,share/lua,plugins} build/osx-arm64/lib/vlc/
cp -a ./.cache/arm64/VLC\ media\ player/VLC.app/Contents/MacOS/lib/{libvlc.*.dylib,libvlccore.*.dylib} build/osx-arm64/lib/
cd build/osx-arm64/lib
ln -s libvlc.*.dylib libvlc.dylib
ln -s libvlccore.*.dylib libvlccore.dylib
rm vlc/plugins/plugins.dat
cd ../../..

nuget pack "VideoLAN.LibVLC.Mac.nuspec" -Version "$version"