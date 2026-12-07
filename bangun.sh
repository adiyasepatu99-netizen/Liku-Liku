#!/bin/bash
# Dipanggil oleh build-apk.yml: bash bangun.sh <langkah>
set -e
VER=$(echo "$GITHUB_REF_NAME" | tr -dc '0-9')
if [ -z "$VER" ]; then VER=1; fi

case "$1" in
  siapkan)
    mkdir -p www
    SRC=$(ls Liku-Liku*.html index.html 2>/dev/null | sort -V | tail -1)
    echo "Memakai file: $SRC"
    test -n "$SRC"
    cp "$SRC" www/index.html
    F=www/index.html
    sed -i "s/const APP_VER=[0-9.]*;/const APP_VER=$VER;/" $F
    R="const UPD_REPO='$GITHUB_REPOSITORY';"
    sed -i "s#const UPD_REPO='[^']*';#$R#" $F
    grep -c "const APP_VER=$VER;" $F
    ;;
  versi)
    if [ -f icon-only.png ]; then
      mkdir -p assets
      cp icon-only.png icon-foreground.png icon-background.png assets/
      npx --yes @capacitor/assets generate --android
    fi
    G=android/app/build.gradle
    sed -i "s/versionCode 1/versionCode $VER/" $G
    sed -i "s/versionName \"1.0\"/versionName \"$VER\"/" $G
    ;;
  tanda)
    test -f keystore/release.jks
    BT=$(ls -d $ANDROID_HOME/build-tools/* | sort -V | tail -1)
    O=android/app/build/outputs/apk/release
    $BT/zipalign -f -p 4 $O/app-release-unsigned.apk aligned.apk
    $BT/apksigner sign --ks keystore/release.jks --ks-pass pass:likuliku --ks-key-alias liku --out Liku-Liku.apk aligned.apk
    ;;
  kunci)
    mkdir -p keystore
    keytool -genkeypair -keystore keystore/release.jks -storepass likuliku -keypass likuliku -alias liku -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Liku-Liku"
    ;;
  simpan)
    git config user.name github-actions
    git config user.email actions@users.noreply.github.com
    git add keystore/release.jks
    git commit -m "Tambah kunci"
    git push
    ;;
esac
