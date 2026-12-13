#!/usr/bin/env bash
# Pobiera Java 21 i Gradle do folderu .tools i buduje moda. Nic nie instaluje w systemie.
set -euo pipefail
cd "$(dirname "$0")"
TOOLS="$PWD/.tools"
GRADLE_VER="9.2.1"
mkdir -p "$TOOLS"

for p in curl tar unzip; do
  command -v "$p" >/dev/null || { echo "Brak programu '$p' - zainstaluj go i uruchom ponownie."; exit 1; }
done

case "$(uname -s)" in Linux) AOS=linux;; Darwin) AOS=mac;; *) echo "Nieobslugiwany system: $(uname -s)"; exit 1;; esac
case "$(uname -m)" in x86_64|amd64) AARCH=x64;; aarch64|arm64) AARCH=aarch64;; *) echo "Nieobslugiwana architektura: $(uname -m)"; exit 1;; esac

if [ ! -x "$TOOLS/jdk/bin/java" ] && [ ! -x "$TOOLS/jdk/Contents/Home/bin/java" ]; then
  echo "[1/3] Pobieram Java 21 (Temurin)..."
  rm -rf "$TOOLS/jdk" "$TOOLS/jdk-tmp"; mkdir "$TOOLS/jdk-tmp"
  curl -fL "https://api.adoptium.net/v3/binary/latest/21/ga/$AOS/$AARCH/jdk/hotspot/normal/eclipse" -o "$TOOLS/jdk.tar.gz"
  tar -xzf "$TOOLS/jdk.tar.gz" -C "$TOOLS/jdk-tmp"
  mv "$TOOLS/jdk-tmp/"* "$TOOLS/jdk"
  rm -rf "$TOOLS/jdk-tmp" "$TOOLS/jdk.tar.gz"
fi
JAVA_HOME="$TOOLS/jdk"
[ -d "$JAVA_HOME/Contents/Home" ] && JAVA_HOME="$JAVA_HOME/Contents/Home"
export JAVA_HOME PATH="$JAVA_HOME/bin:$PATH"

GRADLE="$TOOLS/gradle-$GRADLE_VER"
if [ ! -x "$GRADLE/bin/gradle" ]; then
  echo "[2/3] Pobieram Gradle $GRADLE_VER..."
  curl -fL "https://services.gradle.org/distributions/gradle-$GRADLE_VER-bin.zip" -o "$TOOLS/gradle.zip"
  unzip -q -o "$TOOLS/gradle.zip" -d "$TOOLS"
  rm -f "$TOOLS/gradle.zip"
fi

# strona: jesli obok folderu mod jest index.html, uzyj jej w modzie
[ -f ../index.html ] && cp ../index.html src/main/resources/web/index.html

echo "[3/3] Buduje moda (za pierwszym razem kilka minut)..."
"$GRADLE/bin/gradle" build --no-daemon --console=plain

mkdir -p dist
for f in build/libs/*.jar; do
  case "$f" in *sources*|*dev*) ;; *) cp "$f" dist/;; esac
done
echo
echo "GOTOWE! Mod jest w folderze: dist/"
ls dist
