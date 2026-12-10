#!/bin/bash
set -e
cd "$(dirname "$0")"

echo "Generating Packages..."

dpkg-scanpackages -m ./debs /dev/null > Packages
gzip -9c Packages > Packages.gz
bzip2 -9c Packages > Packages.bz2

echo "Generating Release..."

cat > Release <<RELEASE
Origin: Applecyd Repo
Label: Applecyd  Repo
Suite: stable
Version: 1.0
Codename: ios
Architectures: iphoneos-arm
Components: main
Description: Applecyd Legacy iOS Repository
RELEASE

echo "MD5Sum:" >> Release
for f in Packages Packages.gz Packages.bz2; do
    printf " %s %s %s\n" \
        "$(md5sum "$f" | cut -d' ' -f1)" \
        "$(stat -c%s "$f")" "$f" >> Release
done

echo "SHA256:" >> Release
for f in Packages Packages.gz Packages.bz2; do
    printf " %s %s %s\n" \
        "$(sha256sum "$f" | cut -d' ' -f1)" \
        "$(stat -c%s "$f")" "$f" >> Release
done

echo "Repository successfully updated!"
