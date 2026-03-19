#!/bin/bash
set -e

version=${1:?"Usage: $0 <libvlc version>"}
downloadUrlx64="https://get.videolan.org/vlc/$version/macosx/vlc-$version-intel64.dmg"
downloadUrlArm64="https://get.videolan.org/vlc/$version/macosx/vlc-$version-arm64.dmg"

# create output directory
[ -d output ] || mkdir -p output/vlc output/natives

cd output/vlc
curl -Lsf "$downloadUrlx64.sha256" | shasum -c -a 256 || curl -LfO $downloadUrlx64
curl -Lsf "$downloadUrlArm64.sha256" | shasum -c -a 256 || curl -LfO $downloadUrlArm64

# 7-zip always return Header Error for extracting dmg, ignore it
echo "extracting vlc..."
7z x vlc-$version-intel64.dmg -o./x64 || true
7z x vlc-$version-Arm64.dmg -o./arm64 || true
cd ..

cd natives
echo "copying x64 dlls, libs and headers files..."
[ ! -d osx-x64 ] || rm -r osx-x64
mkdir -p osx-x64/lib/vlc/ && cd osx-x64/lib
cp -a -R ../../../vlc/x64/VLC\ media\ player/VLC.app/Contents/MacOS/{share/hrtfs,share/lua,plugins} vlc/
cp -a ../../../vlc/x64/VLC\ media\ player/VLC.app/Contents/MacOS/lib/{libvlc.*.dylib,libvlccore.*.dylib} .
ln -s libvlc.*.dylib libvlc.dylib
ln -s libvlccore.*.dylib libvlccore.dylib
cd ../..

echo "copying ARM64 dlls, libs and headers files..."
[ ! -d osx-arm64 ] || rm -r osx-arm64
mkdir -p osx-arm64/lib/vlc/ && cd osx-arm64/lib
cp -a -R ../../../vlc/arm64/VLC\ media\ player/VLC.app/Contents/MacOS/{share/hrtfs,share/lua,plugins} vlc/
cp -a ../../../vlc/arm64/VLC\ media\ player/VLC.app/Contents/MacOS/lib/{libvlc.*.dylib,libvlccore.*.dylib} .
ln -s libvlc.*.dylib libvlc.dylib
ln -s libvlccore.*.dylib libvlccore.dylib
cd ../..

zip -x "*.DS_Store" -ry ../../build/natives-osx.zip .

nuget pack "VideoLAN.LibVLC.Mac.nuspec" -Version "$version"