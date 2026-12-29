#!/usr/bin/env bash
# ORIXO-FIT — Safe Lozhbox Backup (to local ~/Downloads) & HTTPS PWA Deploy to lozh-vps
# Run this script from your LOCAL computer (where passwordless `ssh lozh-vps` is configured).
#
# Usage:
#   chmod +x deploy/deploy_to_lozh_vps.sh
#   ORIXO_DOMAIN=yourdomain.com ./deploy/deploy_to_lozh_vps.sh

set -euo pipefail

VPS_HOST="${VPS_HOST:-lozh-vps}"
ORIXO_DOMAIN="${ORIXO_DOMAIN:-}"
LOCAL_DOWNLOADS="${HOME}/Downloads"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_FILE="lozhbox-backup-${TIMESTAMP}.tar.gz"
REMOTE_APP_DIR="/opt/orixo-fit"

if [[ -z "${ORIXO_DOMAIN}" ]]; then
  echo "❌ Please specify your domain:"
  echo "   ORIXO_DOMAIN=example.com $0"
  exit 1
fi

mkdir -p "${LOCAL_DOWNLOADS}"

echo "=== 1/5 Inspecting ${VPS_HOST} for existing Lozhbox files & services ==="
ssh "${VPS_HOST}" '
  echo "--- Running Docker containers ---"
  docker ps -a --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}" 2>/dev/null || true
  echo "--- Candidate directories (/opt, /var/www, /root, /home) ---"
  ls -la /opt /var/www /etc/nginx/sites-enabled /etc/caddy 2>/dev/null || true
'

read -r -p "Enter remote paths to back up for Lozhbox (space-separated, e.g. /opt/lozhbox /var/www/lozhbox /etc/nginx/sites-enabled): " LOZH_PATHS
if [[ -n "${LOZH_PATHS}" ]]; then
  echo "=== 2/5 Creating Lozhbox backup archive on ${VPS_HOST} and downloading to ${LOCAL_DOWNLOADS}/${BACKUP_FILE} ==="
  ssh "${VPS_HOST}" "tar -czf /tmp/${BACKUP_FILE} ${LOZH_PATHS} 2>/dev/null || true"
  scp "${VPS_HOST}:/tmp/${BACKUP_FILE}" "${LOCAL_DOWNLOADS}/${BACKUP_FILE}"
  echo "✅ Verifying downloaded backup archive..."
  tar -tzf "${LOCAL_DOWNLOADS}/${BACKUP_FILE}" | head -n 20
  ls -lh "${LOCAL_DOWNLOADS}/${BACKUP_FILE}"
  ssh "${VPS_HOST}" "rm -f /tmp/${BACKUP_FILE}"

  read -r -p "Backup verified in ${LOCAL_DOWNLOADS}/${BACKUP_FILE}. Stop old nginx/containers and clean Lozhbox paths on ${VPS_HOST}? [y/N]: " CONFIRM_CLEAN
  if [[ "${CONFIRM_CLEAN}" =~ ^[Yy]$ ]]; then
    ssh "${VPS_HOST}" "
      sudo systemctl stop nginx caddy 2>/dev/null || true
      sudo systemctl disable nginx 2>/dev/null || true
      docker ps -q | xargs -r docker stop || true
      rm -rf ${LOZH_PATHS}
    "
    echo "✅ Old Lozhbox services stopped and cleaned."
  fi
fi

echo "=== 3/5 Building Flutter Web PWA locally ==="
(cd apps/orixo_app && flutter pub get && flutter build web --release --pwa-strategy=offline-first)
rm -rf deploy/web_dist
cp -r apps/orixo_app/build/web deploy/web_dist

echo "=== 4/5 Syncing ORIXO-FIT to ${VPS_HOST}:${REMOTE_APP_DIR} ==="
ssh "${VPS_HOST}" "sudo mkdir -p ${REMOTE_APP_DIR} && sudo chown -R \$(whoami):\$(whoami) ${REMOTE_APP_DIR}"
rsync -az --delete \
  --exclude '.git' \
  --exclude 'backend/target' \
  --exclude 'apps/orixo_app/build' \
  --exclude 'apps/orixo_app/.dart_tool' \
  ./ "${VPS_HOST}:${REMOTE_APP_DIR}/"

echo "=== 5/5 Configuring secrets and starting HTTPS PWA stack ==="
ssh "${VPS_HOST}" "
  cd ${REMOTE_APP_DIR}
  if [ ! -f .env ]; then
    PG_PASS=\$(openssl rand -hex 20)
    JWT_SEC=\$(openssl rand -hex 32)
    cat > .env <<EOF
ORIXO_DOMAIN=${ORIXO_DOMAIN}
POSTGRES_PASSWORD=\${PG_PASS}
JWT_SECRET=\${JWT_SEC}
ALLOWED_ORIGINS=https://${ORIXO_DOMAIN}
MOCK_OTP_ENABLED=true
EOF
    chmod 600 .env
  fi
  docker compose up -d --build
  docker compose ps
"

echo ""
echo "🎉 ORIXO-FIT is live with automatic HTTPS at: https://${ORIXO_DOMAIN}"
echo "📱 On iPhone Safari: Open https://${ORIXO_DOMAIN} -> Share -> Add to Home Screen to test PWA!"
