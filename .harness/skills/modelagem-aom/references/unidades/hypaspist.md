# Ficha Completa de Unidade — Hipaspista (`hypaspist`)

> **Civilização:** Gregos (`greek`) | **Classe:** Infantaria Anti-Infantaria (`infantry`) | **Edifício:** Quartel (`Barracks`) | **Era mínima:** Era 2 (Clássica)

---

## 1. Como é Montado (Esqueleto + Malha + Acessórios)

- **Pacote:** `models/civilizations/greek/hypaspist/`
- **Malha base (`hypaspist_base.glb`):**
  - Tamanho: `17.66 KB` | **154 triângulos** (`657` vértices) | Dimensões: `1.06 x 1.78 x 0.54`
  - Texturas: `Infantry G Hypaspist Standard` (corpo/armadura) + `Infantry G Hypaspist Cape` (capa)
  - Animação por **morph targets** (`.glb` separado por ação; 0 ossos de skinning)
- **Sockets disponíveis:** `LEFTHAND_Socket`, `RIGHTHAND_Socket`, `TOPOFHEAD_Socket`
- **Acessórios (`accessories/`):**
  - `RIGHTHAND_Socket` → `attachments_g_sword_standard.glb` (Espada grega)
  - `LEFTHAND_Socket` → `attachments_g_shield_large_copper.glb` (Escudo grego grande)
  - `TOPOFHEAD_Socket` → `infantry_g_hypaspist_head_standard.glb` (Cabeça + elmo)

---

## 2. Animações

- **No pacote (`animations/`):**
  - Ocioso: `idle.glb`
  - Andando: `walk.glb`
  - Atacando: `attack.glb`
  - Morrendo: `death.glb`
- **No catálogo AoM original (`/sdcard/Extraido/anim2/hypaspist_anim.txt`):** `Idle`, `Walk`, `Attack`, `Death`, `Bored`, `Flail` (arremesso). *(Não possui `Run` separado; usa `Walk`.)*

---

## 3. Poderes e Sinergias Divinas

- **Habilidade passiva:** Bônus de dano **+100% (2.0x) contra Infantaria** (`AbstractInfantry`).
- **Poderes/Tecnologias que o afetam:**
  - **Zeus:** *Olympic Parentage* (+25% HP para infantaria).
  - **Atena:** *Aegis Shield* (+armadura Pierce).
  - **Ares:** *Deimos Sword of Dread* (+dano para infantaria).

---

## 4. Stats Base e Evolução das Armaduras

- **Custo:** `50 Comida` + `35 Ouro` | **População:** `2`
- **HP Base:** `100` | **Velocidade:** `4.3`
- **Dano Base:** `6 Hack` (com bônus 2x contra Infantaria)
- **Armadura Base:** `35% Hack` / `10% Pierce` / `99% Crush`
- **Evolução de Linha (Quartel):**
  1. **Medium Hypaspist** (Era 3): +10% HP, +10% Ataque
  2. **Heavy Hypaspist** (Era 3/4): +15% HP, +15% Ataque, armadura aprimorada
  3. **Champion Hypaspist** (Era 4): +20% HP, +20% Ataque, visual de elite
- **Evolução de Armadura & Armas (Forja / Armory):**
  - *Copper / Bronze / Iron Weapons* (+10% dano por nível)
  - *Copper / Bronze / Iron Shields* (+10% armadura Pierce por nível)
  - *Copper / Bronze / Iron Mail* (+10% armadura Hack por nível)

---

## 5. Cutscenes de Campanha & Áudio (`sounds/`)

- **Cutscenes (`anim Cinematic`):** nenhuma cutscene exclusiva em `/sdcard/Extraido/anim2/hypaspist_anim.txt`.
- **Áudio oficial:** `sounds/hypaspist_snds.xml` (`hypaspist_snds.xmb`) — falas de seleção/movimento/ataque e efeitos de espada/escudo.
