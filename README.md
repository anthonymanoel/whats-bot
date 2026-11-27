# WhatsApp Email Digest (Evolution API + Docker)

Self-hosted WhatsApp gateway using **Evolution API v2** (Baileys under the hood) on Docker Compose.

## 1. Start the Stack

```bash
cp .env.example .env
# Edit .env with your API key, DB password, and WhatsApp number
docker compose up -d
```

## 2. Connect Your WhatsApp Number (QR Code)

1. Open the Evolution Manager UI in your browser:
   - Local machine: `http://localhost:8080/manager`
   - From another device on your LAN: `http://<ubuntu-server-ip>:8080/manager`
2. Log in using `AUTHENTICATION_API_KEY` from `.env`.
3. Create (or open) the instance named `digest` (or run `./send_whatsapp.sh --create`).
4. On your phone, open **WhatsApp → Linked Devices → Link a Device** and scan the QR code.

## 3. Verify & Send a Test Message

```bash
./send_whatsapp.sh --status
./send_whatsapp.sh "Hello! WhatsApp digest is live."
```

## Stopping / Starting Whenever You Want

```bash
docker compose stop    # pause containers
docker compose start   # resume containers (WhatsApp session persists)
```
