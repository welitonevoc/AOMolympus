# Deploy Gratuito do Backend PVP — Age of Mythology: Olympus

O backend (`app.py`, `arena.py`, `ed25519.py`) usa apenas Python puro (zero dependências `pip`).

## Opção 1 — Teste imediato entre 2 aparelhos (sem cartão, $0)
Use **Cloudflare Tunnel** no PC ou no próprio aparelho host:

```bash
cd server/pvp
python3 app.py
# Em outro terminal:
cloudflared tunnel --url http://127.0.0.1:8765
```

O `cloudflared` imprime uma URL HTTPS pública (ex.: `https://xxxxx.trycloudflare.com`).
No Godot (em ambos os aparelhos), salve em `user://pvp_config.json`:

```json
{
  "api_url": "https://xxxxx.trycloudflare.com"
}
```

(Ou defina a variável de ambiente `OLYMPUS_PVP_URL`.)

## Opção 2 — Hospedagem 24/7 grátis (Render / Koyeb / Fly.io)
O arquivo [Dockerfile](Dockerfile) já está pronto para qualquer host Docker gratuito:

- **Build:** `server/pvp/Dockerfile` (contexto `server/pvp`)
- **Health check:** `GET /health`
- **Porta:** detecta automaticamente `PORT` (padrão `8765`)
- **Variáveis recomendadas:**
  - `OLYMPUS_PVP_HOST=0.0.0.0`
  - `OLYMPUS_PVP_TRUST_PROXY=1`
  - `OLYMPUS_PVP_CORS_ORIGIN=*`
  - `OLYMPUS_STUN_URLS=stun:stun.l.google.com:19302`
  - `OLYMPUS_TURN_URL=turn:openrelay.metered.ca:80` *(opcional, conta grátis Metered.ca)*
  - `OLYMPUS_TURN_USER=<usuario>`
  - `OLYMPUS_TURN_PASS=<senha>`

> **Atenção:** em planos gratuitos com disco efêmero (Render Free), o arquivo SQLite é apagado ao reiniciar o container. Para persistência definitiva sem custo, use a Opção 3.

## Opção 3 — 24/7 grátis com SQLite persistente + TURN próprio (Oracle Cloud Always Free)
1. Crie uma VM ARM gratuita (Ubuntu) na Oracle Cloud.
2. Suba o container com volume persistente:
   ```bash
   docker build -t olympus-pvp server/pvp
   docker run -d --restart unless-stopped \
     -p 8765:8765 -v /opt/olympus-data:/data \
     --name olympus-pvp olympus-pvp
   ```
3. Coloque **Caddy** na frente para HTTPS automático e, se quiser TURN próprio, instale `coturn` na mesma VM.
