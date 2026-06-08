#!/usr/bin/env bash
# TECH ACS — Servidor de medição de velocidade (estilo Flashman)
# Ubuntu 20.04/22.04 ou Debian 10/11
set -euo pipefail

MEASURE_ROOT="${MEASURE_ROOT:-/etc/nginx/flash-measure-data}"
HTTP_PORT="${HTTP_PORT:-80}"

if [[ ${EUID:-$(id -u)} -eq 0 ]]; then
  SUDO=""
elif command -v sudo >/dev/null 2>&1; then
  SUDO="sudo"
else
  echo "Erro: execute como root ou instale sudo."
  exit 1
fi

echo "==> Instalando nginx..."
if command -v apt-get >/dev/null 2>&1; then
  ${SUDO} apt-get update -qq
  ${SUDO} apt-get install -y nginx curl
elif command -v yum >/dev/null 2>&1; then
  ${SUDO} yum install -y epel-release || true
  ${SUDO} yum install -y nginx curl
else
  echo "Distribuição não suportada. Instale nginx manualmente."
  exit 1
fi

echo "==> Criando arquivos de medição em ${MEASURE_ROOT}..."
${SUDO} mkdir -p "${MEASURE_ROOT}/tr069"
for i in 1 2 3; do
  ${SUDO} dd if=/dev/urandom of="${MEASURE_ROOT}/file${i}.bin" bs=1M count=50 status=none
done

fileSizes=(512 1920 6400 19200 32000 64000 192000 320000 448000 640000 1920000)
for size in "${fileSizes[@]}"; do
  ${SUDO} dd if=/dev/urandom of="${MEASURE_ROOT}/tr069/file_${size}KB.bin" bs=1K count="$size" status=none
done

echo "==> Configurando nginx..."
${SUDO} tee /etc/nginx/sites-available/techacs-measure >/dev/null <<EOF
server {
  listen ${HTTP_PORT};
  autoindex on;
  client_max_body_size 2g;

  location /measure {
    alias ${MEASURE_ROOT}/;
    sendfile_max_chunk 1m;
  }

  location /measure/tr069 {
    alias ${MEASURE_ROOT}/tr069/;
    sendfile_max_chunk 1m;
  }

  location / {
    return 403;
  }
}
EOF

${SUDO} mkdir -p /etc/nginx/sites-enabled
${SUDO} ln -sf /etc/nginx/sites-available/techacs-measure /etc/nginx/sites-enabled/techacs-measure
${SUDO} rm -f /etc/nginx/sites-enabled/default

${SUDO} nginx -t
${SUDO} systemctl enable nginx
${SUDO} systemctl restart nginx

SERVER_IP=$(curl -s ifconfig.me 2>/dev/null || hostname -I | awk '{print $1}')
echo ""
echo "Servidor pronto!"
echo "  Browser: http://${SERVER_IP}:${HTTP_PORT}/measure/tr069/"
echo "  TR-069:  http://${SERVER_IP}:${HTTP_PORT}/measure/tr069/file_64000KB.bin"
echo ""
echo "No TECH ACS → Configurações → Speed Test:"
echo "  URL base: http://${SERVER_IP}:${HTTP_PORT}/measure/tr069"
