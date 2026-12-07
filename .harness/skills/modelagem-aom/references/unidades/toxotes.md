# Ficha Completa de Unidade — Toxotes (`toxotes`)

> **Civilização:** Gregos (`greek`) | **Classe:** Arqueiro (`archer`) | **Edifício:** Arquearia (`Archery Range`) | **Era mínima:** Era 2 (Clássica)

---

## 1. Como é Montado (Esqueleto + Malha + Acessórios)

- **Pacote:** `models/civilizations/greek/toxotes/`
- **Malha base (`toxotes_base.glb`):**
  - Tamanho: `14.40 KB` | **140 triângulos** (`402` vértices) | Dimensões: `0.63 x 1.72 x 0.85`
  - Textura: `Archer G Toxotes Standard` (corpo) + `Attachments A Arrow map` (flecha no ataque)
  - Animação por **morph targets** (`.glb` separado por ação; 0 ossos de skinning)
- **Sockets disponíveis:** `LEFTHAND_Socket`, `RIGHTHAND_Socket`, `TOPOFHEAD_Socket`
- **Acessórios (`accessories/`):**
  - `LEFTHAND_Socket` → `attachments_a_bow.glb` (Arco)
  - `RIGHTHAND_Socket` → `attachments_g_shield_small_copper.glb` (Escudo pequeno)
  - `TOPOFHEAD_Socket` → `archer_g_toxotes_head_standard.glb` (Cabeça + elmo)

---

## 2. Animações

- **No pacote (`animations/`):**
  - Ocioso: `idle.glb`
  - Andando: `walk.glb`
  - Atacando: `attack.glb` (disparo de arco)
  - Morrendo: `death.glb`
- **No catálogo AoM original (`/sdcard/Extraido/anim2/toxotes_anim.txt`):** `Idle`, `walk`, `RangedAttack`, `Death`, `Bored`, `Flail`, `Cinematic`. *(Não possui `Run` separado; usa `walk`.)*

---

## 3. Poderes e Sinergias Divinas

- **Habilidade passiva:** Arqueiro de longo alcance versátil, forte contra Infantaria.
- **Poderes/Tecnologias que o afetam:**
  - **Apolo:** *Sun Ray* (+10% alcance e +10% dano para arqueiros).
  - **Ártemis:** *Shafts of Plague* (+15% dano Pierce + dano de veneno).

---

## 4. Stats Base e Evolução das Armaduras

- **Custo:** `55 Madeira` + `35 Ouro` | **População:** `2`
- **HP Base:** `65` | **Velocidade:** `4.0` | **Alcance:** `16`
- **Dano Base:** `6 Pierce`
- **Armadura Base:** `10% Hack` / `20% Pierce` / `99% Crush`
- **Evolução de Linha (Arquearia):** *Medium → Heavy → Champion Toxotes*
- **Evolução de Armadura & Armas (Forja / Armory):**
  - *Copper / Bronze / Iron Weapons* (+10% dano por nível)
  - *Copper / Bronze / Iron Shields* (+10% armadura Pierce por nível)
  - *Copper / Bronze / Iron Mail* (+10% armadura Hack por nível)

---

## 5. Cutscenes de Campanha & Áudio (`sounds/`)

- **Cutscenes (`anim Cinematic`):** presente em `/sdcard/Extraido/anim2/toxotes_anim.txt`.
- **Áudio oficial:** `sounds/toxotes_snds.xml` (`toxotes_snds.xmb`).
