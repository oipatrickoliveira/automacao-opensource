# 🏠 Casa Conectada Open Source

Ambiente completo e modular em **Docker Compose** para controlar uma casa conectada 100% open source, capaz de conversar com praticamente todos os protocolos, dispositivos e aplicativos do mercado.

---

## 🧩 Arquitetura

O ambiente usa o **Home Assistant** como hub central e adiciona pontes universais para que dispositivos de diferentes fabricantes funcionem juntos localmente:

| Serviço | Porta padrão | Perfil Docker | Função |
| --- | --- | --- | --- |
| **Home Assistant** | `8123` | padrão | Hub central, dashboards, automações e 2.500+ integrações |
| **Eclipse Mosquitto** | `1883` / `9001` | padrão | Broker MQTT universal (com WebSockets e autenticação) |
| **Node-RED** | `1880` | padrão | Fluxos visuais, webhooks, APIs externas, Telegram, WhatsApp, etc. |
| **ESPHome** | `6052` | padrão | Criação e gerenciamento de firmware para placas ESP8266/ESP32 |
| **Matter Server** | `5580` | `matter` | Suporte nativo ao padrão universal Matter |
| **Zigbee2MQTT** | `8080` | `zigbee` | Ponte para dispositivos Zigbee (Aqara, Hue, IKEA, Sonoff, Tuya, Xiaomi) |
| **Z-Wave JS UI** | `8091` | `zwave` | Ponte para dispositivos Z-Wave |

---

## 🚀 Como iniciar rapidamente

1. **Prepare o ambiente** (cria `.env`, pastas, templates e credenciais MQTT):

```bash
./scripts/setup.sh
```

2. **Edite o arquivo `.env`** e troque as senhas padrão (`MQTT_PASSWORD` e `NODERED_CREDENTIAL_SECRET`). Se for usar Zigbee ou Z-Wave, ajuste também `ZIGBEE_ADAPTER` ou `ZWAVE_ADAPTER`.

3. **Suba os serviços principais**:

```bash
docker compose up -d
```

4. **Ative protocolos adicionais** quando tiver o hardware (ou quiser usar Matter):

```bash
# Somente Matter
docker compose --profile matter up -d

# Matter + Zigbee
docker compose --profile matter --profile zigbee up -d

# Tudo (Matter + Zigbee + Z-Wave)
docker compose --profile matter --profile zigbee --profile zwave up -d
```

5. **Acesse os painéis no navegador**:
   - Home Assistant: `http://localhost:8123`
   - Node-RED: `http://localhost:1880`
   - ESPHome: `http://localhost:6052`
   - Zigbee2MQTT: `http://localhost:8080`
   - Z-Wave JS UI: `http://localhost:8091`

---

## 🔌 Como conectar todos os tipos de dispositivos e apps

### 1. Assistentes de voz e ecossistemas
- **Apple HomeKit (iPhone / iPad / HomePod / Siri)**: descomente o bloco `homekit:` em `data/homeassistant/configuration.yaml` (ou adicione a integração *HomeKit Bridge* pela interface) e escaneie o QR Code no app Casa da Apple.
- **Google Home e Amazon Alexa**: use o **Matter Server** (ativado com `--profile matter`) para parear dispositivos compatíveis, ou conecte via *Nabu Casa* / integração *Matter Bridge* / *emulated_hue*.

### 2. Dispositivos Wi-Fi comerciais
Instale diretamente em **Configurações → Dispositivos e Serviços** no Home Assistant:
- **Shelly, Philips Hue, TP-Link Kasa/Tapo, Sonos, Chromecast, Spotify, LG ThinQ, Samsung SmartThings, Yeelight, Broadlink**, entre outros.
- **Tuya / Smart Life**: use a integração oficial *Tuya* ou, para controle 100% local, instale **HACS** + *LocalTuya* / *Tuya Local*.
- **Sonoff / eWeLink**: use *Sonoff LAN* (via HACS) ou firmware open source (**Tasmota** / **ESPHome**) via MQTT.

### 3. Dispositivos Zigbee e Z-Wave
- Conecte um dongle USB Zigbee (ex: Sonoff Zigbee 3.0 USB Dongle Plus) ou Z-Wave.
- Descubra o caminho exato com:
  ```bash
  ls -l /dev/serial/by-id/
  ```
- Configure `ZIGBEE_ADAPTER` / `ZWAVE_ADAPTER` no `.env` e suba com `--profile zigbee` ou `--profile zwave`.
- Todos os dispositivos pareados aparecem automaticamente no Home Assistant via **MQTT Discovery**.

### 4. Dispositivos DIY e sensores customizados
- Use o **ESPHome** (`http://localhost:6052`) para criar firmwares YAML para ESP32/ESP8266 sem programar.
- Ou publique direto no broker **Mosquitto** (`mqtt://IP_DO_SERVIDOR:1883`) usando as credenciais do `.env`.

### 5. Aplicativos externos, mensageiros e webhooks
- Use o **Node-RED** (`http://localhost:1880`) para criar integrações visuais com:
  - Telegram, WhatsApp, Discord, Slack, E-mail
  - APIs REST, bancos de dados (InfluxDB, PostgreSQL), planilhas e webhooks personalizados.

---

## 🔒 Dicas de segurança e acesso remoto

- **Não exponha portas diretamente no roteador.**
- Para acesso remoto seguro fora de casa, prefira **Tailscale**, **WireGuard** ou **Cloudflare Tunnel**.
- Mantenha `MQTT_PASSWORD` e `NODERED_CREDENTIAL_SECRET` fortes e únicos no arquivo `.env` (o `.env` já está no `.gitignore`).
- Faça backup periódico da pasta `data/`.

---

## 🛠️ Comandos úteis

```bash
# Ver status dos containers
docker compose ps

# Ver logs em tempo real
docker compose logs -f homeassistant

# Atualizar imagens
docker compose pull && docker compose up -d

# Parar tudo
docker compose down
```
