#!/usr/bin/env bash
# Android imza anahtarı. Anahtar herkese açık depoda yalnızca şifreli durur
# (android/imza/anahtar.enc); parolası SFBETA_IMZA gizli değerindedir.
#
#   imza.sh sakla              Önbellekteki anahtarı şifreleyip depoya yazar.
#   imza.sh hazirla <dosya>    Derleme için anahtarı <dosya>ya çıkarır.
#   imza.sh denetle <apk>...   APK'lar doğru anahtarla mı imzalanmış?
#
# Yeni anahtar ASLA üretilmez: başka anahtarla imzalanan sürüm, kurulu
# uygulamanın üzerine kurulamaz.
set -euo pipefail
umask 077

# Yayındaki SFBETA-android.apk'nın sertifika özeti (gizli değildir).
BEKLENEN="${IMZA_OZETI:-0e9a10f11c80cc2851f4c51f8a89ae2e8f387d5dac646a247953d72e281afa8e}"
SIFRELI="${IMZA_SIFRELI:-android/imza/anahtar.enc}"
ONBELLEK="${IMZA_ONBELLEK:-$HOME/.android/debug.keystore}"

hata() { echo "::error::$1"; exit 1; }

ozet() {
  keytool -exportcert -keystore "$1" -storepass android \
    -alias androiddebugkey 2>/dev/null | sha256sum | cut -d' ' -f1
}

dogrula() {
  [ "$(ozet "$1" || true)" = "$BEKLENEN" ] ||
    hata "İmza anahtarı yayındaki uygulamanın anahtarı değil. Derleme durduruldu."
}

parola() {
  [ "${#SFBETA_IMZA}" -ge 24 ] ||
    hata "SFBETA_IMZA en az 24 karakter olmalı. Settings > Secrets and variables > Actions bölümünden düzelt."
}

aes() {
  openssl enc "$@" -aes-256-cbc -pbkdf2 -iter 1000000 -md sha256 -salt \
    -pass env:SFBETA_IMZA
}

export SFBETA_IMZA="${SFBETA_IMZA:-}"
case "${1:-}" in
  sakla)
    parola
    [ ! -f "$SIFRELI" ] || hata "Şifreli anahtar zaten var."
    [ -f "$ONBELLEK" ] || hata "Önbellekte anahtar yok."
    dogrula "$ONBELLEK"
    mkdir -p "$(dirname "$SIFRELI")"
    aes -in "$ONBELLEK" -out "$SIFRELI"
    # Geri açılabildiğini görmeden saklanmış sayma.
    deneme=$(mktemp)
    aes -d -in "$SIFRELI" -out "$deneme"
    cmp -s "$ONBELLEK" "$deneme" || hata "Şifreli anahtar geri açılamadı."
    rm -f "$deneme"
    chmod 644 "$SIFRELI"
    echo "Anahtar şifrelendi ve geri açılabildiği doğrulandı."
    ;;
  hazirla)
    hedef="$2"
    mkdir -p "$(dirname "$hedef")"
    if [ -f "$SIFRELI" ]; then
      parola
      aes -d -in "$SIFRELI" -out "$hedef" 2>/dev/null ||
        hata "SFBETA_IMZA yanlış: imza anahtarı açılamadı."
    elif [ -f "$ONBELLEK" ]; then
      cp "$ONBELLEK" "$hedef"
    else
      hata "İmza anahtarı bulunamadı. Yeni anahtar üretilmez, derleme durduruldu."
    fi
    dogrula "$hedef"
    echo "İmza anahtarı doğru."
    ;;
  denetle)
    shift
    araclar=$(ls -d "$ANDROID_HOME"/build-tools/* | sort -V | tail -1)
    for apk in "$@"; do
      bulunan=$("$araclar/apksigner" verify --print-certs "$apk" |
        sed -n 's/.*certificate SHA-256 digest: *//p' | sort -u)
      [ "$bulunan" = "$BEKLENEN" ] ||
        hata "$apk başka anahtarla imzalanmış. Yayınlanmadı."
      echo "$apk: imza doğru."
    done
    ;;
  *) hata "Kullanım: imza.sh sakla | hazirla <dosya> | denetle <apk>..." ;;
esac
