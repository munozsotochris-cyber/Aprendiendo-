#!/usr/bin/env bash
# Genera el proyecto Android de Hablemos y compila el APK.
# Uso: bash build-android.sh                  (compila el APK)
#      bash build-android.sh --sin-compilar   (solo prepara el proyecto)
set -euo pipefail

mkdir -p www
cp index.html www/index.html

npx cap add android

# Pantalla siempre vertical
sed -i 's|android:name=".MainActivity"|&\n            android:screenOrientation="portrait"|' android/app/src/main/AndroidManifest.xml

# Permiso de micrófono (grabar voces y juego «Hazme ruido»)
sed -i 's|</manifest>|    <uses-permission android:name="android.permission.RECORD_AUDIO" />\n    <uses-permission android:name="android.permission.MODIFY_AUDIO_SETTINGS" />\n</manifest>|' android/app/src/main/AndroidManifest.xml

# Ícono de la app: Wichi (mascota.png). Si falta el archivo, se usa el ícono de respaldo.
RES=android/app/src/main/res
TMP="$(mktemp -d)"
if [ -f mascota.png ]; then
  B64="$(base64 -w0 mascota.png)"
  IMG() { echo "<image x='$1' y='$2' width='$3' height='$3' preserveAspectRatio='xMidYMid meet' href='data:image/png;base64,$B64' xlink:href='data:image/png;base64,$B64'/>"; }
  HEAD="<svg xmlns='http://www.w3.org/2000/svg' xmlns:xlink='http://www.w3.org/1999/xlink' viewBox='0 0 108 108'>"
  echo "$HEAD$(IMG 21 21 66)</svg>" > "$TMP/fg.svg"
  echo "$HEAD<rect width='108' height='108' rx='24' fill='#3E9EFF'/>$(IMG 8 8 92)</svg>" > "$TMP/sq.svg"
  echo "$HEAD<circle cx='54' cy='54' r='54' fill='#3E9EFF'/>$(IMG 16 16 76)</svg>" > "$TMP/rd.svg"
  FONDO="#3E9EFF"
else
  ART='<path d="M36 66 L33 85 L52 69 Z" fill="#FF6B6B"/><rect x="26" y="28" width="56" height="42" rx="18" fill="#FF6B6B"/><circle cx="45" cy="45" r="3.6" fill="#fff"/><circle cx="63" cy="45" r="3.6" fill="#fff"/><path d="M42 52 Q54 67 66 52 Z" fill="#fff"/><path transform="translate(-2 7)" d="M80 14 l2.6 5.4 5.9.8-4.3 4.1 1 5.9-5.2-2.8-5.3 2.8 1-5.9-4.3-4.1 5.9-.8z" fill="#FFD23F"/>'
  echo "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 108 108'>$ART</svg>" > "$TMP/fg.svg"
  echo "<svg xmlns='http://www.w3.org/2000/svg' viewBox='18 18 72 72'><rect x='18' y='18' width='72' height='72' rx='16' fill='#BFE6FF'/>$ART</svg>" > "$TMP/sq.svg"
  echo "<svg xmlns='http://www.w3.org/2000/svg' viewBox='18 18 72 72'><circle cx='54' cy='54' r='36' fill='#BFE6FF'/>$ART</svg>" > "$TMP/rd.svg"
  FONDO="#BFE6FF"
fi
for d in mdpi:48:108 hdpi:72:162 xhdpi:96:216 xxhdpi:144:324 xxxhdpi:192:432; do
  IFS=: read -r n l f <<< "$d"
  rsvg-convert -w "$l" -h "$l" "$TMP/sq.svg" -o "$RES/mipmap-$n/ic_launcher.png"
  rsvg-convert -w "$l" -h "$l" "$TMP/rd.svg" -o "$RES/mipmap-$n/ic_launcher_round.png"
  rsvg-convert -w "$f" -h "$f" "$TMP/fg.svg" -o "$RES/mipmap-$n/ic_launcher_foreground.png"
done
sed -i "s|#FFFFFF|$FONDO|" "$RES/values/ic_launcher_background.xml"
rm -f "$RES/drawable-v24/ic_launcher_foreground.xml" "$RES/drawable/ic_launcher_background.xml"

npx cap sync android

if [ "${1:-}" != "--sin-compilar" ]; then
  cd android
  chmod +x gradlew
  ./gradlew assembleDebug
fi
