#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Backup da Casa Conectada Open Source
# Gera um arquivo .tar.gz com timestamp contendo a pasta data/ e o .env.
# ==============================================================================

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

BACKUP_DIR="${BACKUP_DIR:-./backups}"
DATA_DIR="${DATA_DIR:-./data}"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
OUT_FILE="${BACKUP_DIR}/casa-conectada-${TIMESTAMP}.tar.gz"

mkdir -p "$BACKUP_DIR"

if [ ! -d "$DATA_DIR" ]; then
  echo "Erro: Diretório de dados '${DATA_DIR}' não encontrado. Execute ./scripts/setup.sh primeiro."
  exit 1
fi

echo "==> Gerando backup em ${OUT_FILE}..."
ITEMS=("$DATA_DIR")
if [ -f .env ]; then
  ITEMS+=(".env")
fi

tar -czf "$OUT_FILE" "${ITEMS[@]}"
echo "==> Backup concluído com sucesso! ($(du -h "$OUT_FILE" | cut -f1))"
