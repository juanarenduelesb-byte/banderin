#!/usr/bin/env bash
# Validación antes de subir cualquier cambio: datos de la web (igual que la actualización diaria) + salud rápida.
# Uso: bash agentes/tools/validar.sh   (sale con error si algo falla)
set -euo pipefail
cd "$(dirname "$0")/../.."
git fetch -q origin main || true
git show origin/main:site/data.js > /tmp/banderin_prev_data.js 2>/dev/null || cp site/data.js /tmp/banderin_prev_data.js
node pipeline/validate.mjs site/data.js site/pasados.js /tmp/banderin_prev_data.js
python3 agentes/tools/comprobar.py --rapido
# Ningún secreto en el repositorio (es público): claves privadas, tokens y la llave service_role de Supabase.
if git grep -nIE '(sb_secret_[A-Za-z0-9_-]{10,}|"role"\s*:\s*"service_role"|eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9\.eyJpc3MiOiJzdXBhYmFzZSIs[A-Za-z0-9_-]*cm9sZSI6InNlcnZpY2Vfcm9sZS|sk_live_[A-Za-z0-9]{10,}|sk-ant-[A-Za-z0-9_-]{10,}|ghp_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY-----[A-Za-z0-9+/=]|xox[bp]-[A-Za-z0-9-]{10,})' -- . ':!site/vendor/*' ':!agentes/tools/validar.sh'; then
  echo "🔴 Hay algo que parece un secreto en el repositorio. Quítalo antes de subir."; exit 1
fi
echo "✅ Validación correcta"
