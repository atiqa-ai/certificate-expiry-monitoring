#!/usr/bin/env bash
# Generate ONLY local lab certificates. Never pass production paths or names.
set -euo pipefail
cd "$(dirname "$0")/.."
umask 077
mkdir -p runtime/{tls,cert-files,private}
chmod 755 runtime/tls runtime/cert-files
chmod 700 runtime/private
ca=runtime/cert-files/lab-ca.pem
cakey=runtime/private/lab-ca.key
work=$(mktemp -d runtime/private/work.XXXXXX)
trap 'rm -rf -- "$work"' EXIT
fail() { echo "ERROR: $*" >&2; exit 1; }
init_ca() {
  if [[ -e $ca || -e $cakey ]]; then
    [[ -s $ca && -s $cakey ]] || fail 'Incomplete lab CA; inspect runtime files before continuing.'
    openssl x509 -in "$ca" -noout -checkend 2592000 >/dev/null || fail 'Lab CA has <=30 days left; rotate it in a fresh lab.'
    return
  fi
  openssl req -x509 -newkey rsa:2048 -nodes -sha256 -days 365 \
    -subj '/CN=Certificate Monitoring Lab Root CA' \
    -addext 'basicConstraints=critical,CA:TRUE' \
    -addext 'keyUsage=critical,keyCertSign,cRLSign' \
    -keyout "$work/ca.key" -out "$work/ca.pem" 2>/dev/null
  install -m 600 "$work/ca.key" "$cakey"
  install -m 644 "$work/ca.pem" "$ca"
}
endpoint() {
  local slug=$1 days=$2
  case "$slug" in public|s3|vault|consul|nomad) ;; *) fail 'Unknown endpoint';; esac
  openssl req -new -newkey rsa:2048 -nodes -sha256 -subj "/CN=$slug.cert.test" \
    -keyout "$work/$slug.key" -out "$work/$slug.csr" 2>/dev/null
  printf 'basicConstraints=critical,CA:FALSE\nkeyUsage=critical,digitalSignature,keyEncipherment\nextendedKeyUsage=serverAuth\nsubjectAltName=DNS:%s.cert.test\n' "$slug" > "$work/$slug.ext"
  openssl x509 -req -in "$work/$slug.csr" -CA "$ca" -CAkey "$cakey" \
    -set_serial "0x$(openssl rand -hex 16)" -days "$days" -sha256 \
    -extfile "$work/$slug.ext" -out "$work/$slug.pem" 2>/dev/null
  openssl verify -CAfile "$ca" -verify_hostname "$slug.cert.test" "$work/$slug.pem" >/dev/null
  install -m 600 "$work/$slug.key" "runtime/tls/$slug.key.new"
  install -m 644 "$work/$slug.pem" "runtime/tls/$slug.pem.new"
  mv "runtime/tls/$slug.key.new" "runtime/tls/$slug.key"
  mv "runtime/tls/$slug.pem.new" "runtime/tls/$slug.pem"
  echo "Generated endpoint $slug: $days days"
}
file_cert() {
  local slug=$1 days=$2
  case "$slug" in backup-client|nomad-client) ;; *) fail 'Unknown certificate-file sample';; esac
  openssl req -x509 -newkey rsa:2048 -nodes -sha256 -days "$days" \
    -subj "/CN=$slug.cert.test" -addext 'basicConstraints=critical,CA:FALSE' \
    -addext 'extendedKeyUsage=clientAuth' -keyout "$work/$slug.key" \
    -out "$work/$slug.pem" 2>/dev/null
  install -m 644 "$work/$slug.pem" "runtime/cert-files/$slug.pem.new"
  mv "runtime/cert-files/$slug.pem.new" "runtime/cert-files/$slug.pem"
  echo "Generated self-signed file $slug: $days days (private key discarded)"
}
mode=${1:-init}
case "$mode" in
  init)
    [[ $# -le 1 ]] || fail 'Usage: generate-certificates.sh init'
    init_ca
    for slug in public s3 vault consul nomad; do
      if [[ -e runtime/tls/$slug.pem || -e runtime/tls/$slug.key ]]; then
        [[ -s runtime/tls/$slug.pem && -s runtime/tls/$slug.key ]] || fail "Incomplete $slug pair"
        openssl verify -CAfile "$ca" -verify_hostname "$slug.cert.test" "runtime/tls/$slug.pem" >/dev/null
        [[ $(openssl x509 -in "runtime/tls/$slug.pem" -pubkey -noout) == $(openssl pkey -in "runtime/tls/$slug.key" -pubout) ]] || fail "Key mismatch: $slug"
      else endpoint "$slug" 30; fi
    done
    for slug in backup-client nomad-client; do
      [[ -s runtime/cert-files/$slug.pem ]] || file_cert "$slug" 30
    done
    ;;
  endpoint|file)
    [[ $# == 3 ]] || fail 'Usage: generate-certificates.sh endpoint|file NAME DAYS'
    [[ $3 =~ ^[0-9]+$ ]] && (( 10#$3 >= 1 && 10#$3 <= 30 )) || fail 'Days must be 1–30'
    init_ca
    if [[ $mode == endpoint ]]; then endpoint "$2" "$3"; else file_cert "$2" "$3"; fi
    ;;
  *) fail 'Unknown operation';;
esac
