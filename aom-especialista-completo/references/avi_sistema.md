# Vídeos e Cinemáticas — Pasta `avi/` — Age of Mythology

**Arquivos fonte:**
- `E:\Age of Mythology\avi\` — Vídeos `.bik` (Bink) + playlists `.aom`
- `E:\Age of Mythology\avi\clip\` — Subpasta com `clip.txt`

---

## Estrutura da pasta

| Arquivo | Tamanho | Tipo | Descrição |
|---------|---------|------|-----------|
| `aom logo.bik` | 13.3 MB | Vídeo Bink | Logo inicial do Age of Mythology |
| `aomcinematic.aom` | 17 bytes | Playlist .aom | Aponta para `avi\introcg.bik` |
| `aomxcinematic.aom` | 18 bytes | Playlist .aom | Aponta para `avi\xintrocg.bik` |
| `credits.aom` | 17 bytes | Playlist .aom | Aponta para `avi\credits.bik` |
| `credits.bik` | 87.2 MB | Vídeo Bink | Créditos do jogo base (EE) |
| `introcg.bik` | 54.7 MB | Vídeo Bink | Cinemática de introdução (EE) |
| `outtakes.bik` | 19.7 MB | Vídeo Bink | Cenas extras / bloopers |
| `playlist.aom` | 35 bytes | Playlist .aom | Sequência: `AOM LOGO.bik` → `introcg.bik` |
| `xcredits.aom` | 18 bytes | Playlist .aom | Aponta para `avi\xcredits.bik` |
| `xcredits.bik` | 50.3 MB | Vídeo Bink | Créditos da expansão (The Titans) |
| `xintrocg.bik` | 21.9 MB | Vídeo Bink | Cinemática de introdução (Titans) |
| `xplaylist.aom` | 36 bytes | Playlist .aom | Sequência: `AOM LOGO.bik` → `xintrocg.bik` |
| `clip/clip.txt` | 6 bytes | Texto | Conteúdo: `clip` |

---

## Formato `.aom` (Playlist de Cinemática)

Arquivos `.aom` são playlists de texto simples que listam caminhos relativos para arquivos `.bik`.

### Exemplo: `playlist.aom`
```
avi\AOM LOGO.bik
avi\introcg.bik
```

### Exemplo: `xplaylist.aom`
```
avi\AOM LOGO.bik
avi\xintrocg.bik
```

### Exemplo: `aomcinematic.aom`
```
avi\introcg.bik
```

**Formato:** Uma linha por vídeo, caminho relativo a partir da pasta `avi/`.

---

## Formato `.bik` (Bink Video)

- Codec: Bink Video (RAD Game Tools)
- Usado em: Cinemáticas, créditos, logos, introduções
- Não é nativo do Godot 4.x — requer conversão para WebM/MP4 (Theora/VP8/H.264)

---

## Uso no jogo

| Playlist .aom | Vídeos reproduzidos | Contexto |
|--------------|---------------------|----------|
| `playlist.aom` | Logo → Intro CG | Inicialização do jogo (EE) |
| `xplaylist.aom` | Logo → Intro CG (Titans) | Inicialização do jogo (The Titans) |
| `aomcinematic.aom` | Intro CG | Cinemática standalone |
| `aomxcinematic.aom` | Intro CG (Titans) | Cinemática standalone (Titans) |
| `credits.aom` | Créditos EE | Créditos do jogo base |
| `xcredits.aom` | Créditos Titans | Créditos da expansão |

---

## Pipeline para Godot 4.x

1. Os arquivos `.bik` não são nativos do Godot — converter para WebM (VP8/VP9) ou MP4 (H.264)
2. Usar ferramenta como FFmpeg ou Rad Video Tools (Bink → formato moderno)
3. Importar no Godot como `VideoStream` / `VideoPlayer` ou `VideoStreamPlayer`
4. Recriar playlists `.aom` como `AnimationPlayer` ou script GDScript que sequencia vídeos

### Exemplo de conversão
```bash
ffmpeg -i "introcg.bik" -c:v libvpx-vp9 -c:a libopus "introcg.webm"
ffmpeg -i "credits.bik" -c:v libvpx-vp9 -c:a libopus "credits.webm"
```

### Exemplo de uso no Godot (GDScript)
```gdscript
extends VideoStreamPlayer

var playlist = ["res://videos/aom_logo.webm", "res://videos/introcg.webm"]
var current = 0

func _ready():
    play()
    # Conectar sinal de fim de vídeo para tocar o próximo
    finished.connect(_on_video_finished)

func _on_video_finished():
    current += 1
    if current < playlist.size():
        stream = load(playlist[current])
        play()
```

---

## Armadilhas Conhecidas

1. **`.bik` não é reproduzível nativamente** no Godot 4.x — requer conversão prévia
2. **Arquivos `.aom` são playlists de texto** — não contêm vídeo, apenas referências
3. **Tamanhos grandes** — `credits.bik` (87 MB) e `introcg.bik` (54 MB) podem impactar o tamanho do APK Android
4. **Subpasta `clip/`** — contém apenas `clip.txt` (6 bytes, conteúdo: `clip`), parece ser resíduo de desenvolvimento

---

## Referências

- **RAD Game Tools Bink Video** — Formato `.bik`
- **Godot 4.x VideoStreamPlayer** — Reprodução de vídeo no motor
- **FFmpeg** — Conversão de `.bik` para WebM/MP4