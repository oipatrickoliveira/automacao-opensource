# ☁️ Deploy na Nuvem (VPS Gratuita + Tailscale)

Se você ainda não tem um servidor local (Raspberry Pi ou Mini PC), pode rodar a **Casa Conectada Open Source** na nuvem de forma gratuita usando uma VPS (ex.: **Oracle Cloud Free Tier**) protegida por **Tailscale** — sem expor portas na internet e sem precisar mexer no roteador da sua casa.

---

## 1. Criar a VPS gratuita (Oracle Cloud Free Tier)

1. Crie uma conta em [oracle.com/cloud/free](https://www.oracle.com/cloud/free/).
2. Crie uma instância **VM.Standard.A1.Flex** (ARM, até 4 OCPUs e 24 GB de RAM grátis) ou **VM.Standard.E2.1.Micro** (x86) com **Ubuntu 22.04 / 24.04**.
3. Baixe a chave SSH gerada durante a criação.
4. Conecte-se à VPS pelo terminal:
   ```bash
   ssh -i /caminho/da/chave.key ubuntu@IP_PUBLICO_DA_VPS
   ```

---

## 2. Configurar a VPS automaticamente

Dentro da VPS, clone o repositório e rode o script pronto:

```bash
git clone https://github.com/oipatrickoliveira/automacao-opensource.git
cd automacao-opensource
chmod +x scripts/setup-vps.sh
./scripts/setup-vps.sh
```

Esse script:
- Instala o **Docker** e **Docker Compose** (se não estiverem instalados).
- Configura o firewall **UFW** bloqueando acessos externos (deixa só o SSH aberto).
- Gera automaticamente o `.env` com senhas fortes e as credenciais do Mosquitto.

---

## 3. Ativar o Tailscale (rede privada segura)

1. Crie uma conta gratuita em [tailscale.com](https://tailscale.com).
2. No painel do Tailscale, vá em **Settings → Keys → Generate auth key**.
3. No seu arquivo `.env` na VPS, preencha:
   ```env
   TS_AUTHKEY=tskey-auth-sua-chave-aqui
   TS_HOSTNAME=casa-conectada
   ```
4. Suba o ambiente com o perfil `tailscale`:
   ```bash
   docker compose --profile tailscale up -d
   ```

---

## 4. Acessar com segurança (sem abrir portas!)

Instale o aplicativo **Tailscale** no seu celular e/ou computador com a mesma conta. Depois, acesse diretamente pelo nome privado:

- **Home Assistant**: `http://casa-conectada:8123`
- **Node-RED**: `http://casa-conectada:1880`
- **ESPHome**: `http://casa-conectada:6052`

*(Todos os tráfegos passam criptografados dentro da sua rede Tailscale.)*

---

## 5. Limitação importante sobre dispositivos locais

Como a VPS está na nuvem:
- **Funciona direto:** Tuya/Smart Life (nuvem), Sonoff/eWeLink (nuvem), SmartThings, LG ThinQ, Spotify, Telegram, webhooks, Node-RED, dashboards e APIs.
- **Precisa de hardware em casa (futuro):** dongles USB Zigbee/Z-Wave ou controle 100% local de lâmpadas sem nuvem. Quando você tiver um Raspberry Pi/PC antigo em casa, basta instalar o Tailscale nele como **Subnet Router** ou migrar a pasta `data/` com o `./scripts/backup.sh`.
