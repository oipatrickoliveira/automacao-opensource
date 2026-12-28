#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Preparação automática de VPS Ubuntu/Debian para Casa Conectada Open Source
# Instala Docker (se necessário), configura firewall básico (UFW) e prepara
# os arquivos do projeto com ./scripts/setup.sh.
# ==============================================================================

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "==> 1. Atualizando pacotes do sistema..."
sudo apt-get update -y
sudo apt-get install -y ca-certificates curl gnupg openssl ufw

if ! command -v docker >/dev/null 2>&1; then
  echo "==> 2. Instalando Docker e Docker Compose..."
  curl -fsSL https://get.docker.com | sh
  sudo usermod -aG docker "$USER" || true
  echo "    Docker instalado com sucesso."
else
  echo "==> 2. Docker já está instalado."
fi

echo "==> 3. Configurando firewall UFW (mantendo apenas SSH aberto para a internet)..."
sudo ufw allow OpenSSH
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw --force enable

echo "==> 4. Executando setup inicial do projeto..."
./scripts/setup.sh

echo ""
echo "==> VPS pronta!"
echo ""
echo "Próximos passos:"
echo "  1. Gere uma chave de autenticação em https://login.tailscale.com/admin/settings/keys"
echo "  2. Cole a chave no arquivo .env em TS_AUTHKEY=tskey-auth-..."
echo "  3. Suba tudo com Tailscale:"
echo "       docker compose --profile tailscale up -d"
echo ""
echo "  4. Acesse seus painéis pelo IP privado do Tailscale (ex: http://casa-conectada:8123)"
echo "     (Nenhuma porta web precisa ser aberta na internet!)"
