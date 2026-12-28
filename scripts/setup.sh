#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Script de inicialização da Casa Conectada Open Source
# Prepara .env, diretórios persistentes, templates e credenciais MQTT.
# ==============================================================================

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "==> Verificando Docker e Docker Compose..."
if ! command -v docker >/dev/null 2>&1; then
  echo "Erro: Docker não encontrado. Instale o Docker antes de continuar."
  exit 1
fi
if ! docker compose version >/dev/null 2>&1; then
  echo "Erro: Plugin 'docker compose' não encontrado."
  exit 1
fi

if [ ! -f .env ]; then
  echo "==> Criando arquivo .env a partir de .env.example com senhas aleatórias..."
  cp .env.example .env
  GEN_SECRET() {
    if command -v openssl >/dev/null 2>&1; then
      openssl rand -hex 24
    else
      head -c 24 /dev/urandom | od -An -tx1 | tr -d ' \n'
    fi
  }
  RAND_MQTT="$(GEN_SECRET)"
  RAND_NR="$(GEN_SECRET)"
  sed -i "s|MQTT_PASSWORD=troque_esta_senha_forte|MQTT_PASSWORD=${RAND_MQTT}|g" .env
  sed -i "s|NODERED_CREDENTIAL_SECRET=troque_por_uma_chave_secreta_aleatoria|NODERED_CREDENTIAL_SECRET=${RAND_NR}|g" .env
  echo "    .env gerado com senhas fortes em $(pwd)/.env"
fi

# Carrega variáveis do .env
set -a
# shellcheck disable=SC1091
source .env
set +a

DATA_DIR="${DATA_DIR:-./data}"

echo "==> Criando diretórios persistentes em ${DATA_DIR}..."
mkdir -p \
  "${DATA_DIR}/homeassistant" \
  "${DATA_DIR}/mosquitto/config" \
  "${DATA_DIR}/mosquitto/data" \
  "${DATA_DIR}/mosquitto/log" \
  "${DATA_DIR}/nodered" \
  "${DATA_DIR}/esphome" \
  "${DATA_DIR}/matter-server/credentials" \
  "${DATA_DIR}/zigbee2mqtt" \
  "${DATA_DIR}/zwave"

# Copia configuração inicial do Home Assistant se não existir
if [ ! -f "${DATA_DIR}/homeassistant/configuration.yaml" ]; then
  echo "==> Copiando configuration.yaml inicial do Home Assistant..."
  cp config/homeassistant/configuration.yaml.example "${DATA_DIR}/homeassistant/configuration.yaml"
  touch "${DATA_DIR}/homeassistant/automations.yaml" \
        "${DATA_DIR}/homeassistant/scripts.yaml" \
        "${DATA_DIR}/homeassistant/scenes.yaml"
fi

# Copia configuração inicial do Zigbee2MQTT se não existir
if [ ! -f "${DATA_DIR}/zigbee2mqtt/configuration.yaml" ]; then
  echo "==> Copiando configuration.yaml inicial do Zigbee2MQTT..."
  cp config/zigbee2mqtt/configuration.yaml.example "${DATA_DIR}/zigbee2mqtt/configuration.yaml"
  if [ -n "${MQTT_USER:-}" ] && [ -n "${MQTT_PASSWORD:-}" ]; then
    sed -i "s|user: smart_home|user: ${MQTT_USER}|g" "${DATA_DIR}/zigbee2mqtt/configuration.yaml"
    sed -i "s|password: troque_esta_senha_forte|password: ${MQTT_PASSWORD}|g" "${DATA_DIR}/zigbee2mqtt/configuration.yaml"
  fi
fi

# Gera arquivo de senha do Mosquitto usando o container oficial
PASSWD_FILE="${DATA_DIR}/mosquitto/config/passwd"
if [ ! -f "$PASSWD_FILE" ]; then
  echo "==> Gerando credenciais MQTT para o usuário '${MQTT_USER:-smart_home}'..."
  docker run --rm \
    -v "${ROOT_DIR}/${DATA_DIR#./}/mosquitto/config:/mosquitto/config/auth" \
    eclipse-mosquitto:2 \
    mosquitto_passwd -b -c /mosquitto/config/auth/passwd "${MQTT_USER:-smart_home}" "${MQTT_PASSWORD:-troque_esta_senha_forte}"
  echo "    Arquivo criado em: ${PASSWD_FILE}"
fi

echo ""
echo "==> Ambiente pronto!"
echo ""
echo "Próximos passos:"
echo "  1. Subir os serviços principais (Home Assistant, Mosquitto, Node-RED, ESPHome):"
echo "       docker compose up -d"
echo ""
echo "  2. (Opcional) Subir com suporte a Matter, Zigbee e/ou Z-Wave:"
echo "       docker compose --profile matter --profile zigbee --profile zwave up -d"
echo ""
echo "  3. Acessar os painéis:"
echo "       - Home Assistant: http://localhost:${HOMEASSISTANT_PORT:-8123}"
echo "       - Node-RED:       http://localhost:${NODERED_PORT:-1880}"
echo "       - ESPHome:        http://localhost:${ESPHOME_PORT:-6052}"
echo "       - Zigbee2MQTT:    http://localhost:${ZIGBEE2MQTT_PORT:-8080} (com --profile zigbee)"
echo "       - Z-Wave JS UI:   http://localhost:${ZWAVE_UI_PORT:-8091} (com --profile zwave)"
