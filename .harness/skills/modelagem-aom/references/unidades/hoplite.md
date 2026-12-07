# Ficha Completa de Unidade — Hoplita (`hoplite`)

> **Civilização:** Gregos (`greek`) | **Classe:** Infantaria (`infantry`) | **Edifício:** Quartel (`Barracks`) | **Era mínima:** Era 2 (Clássica)

---

## 1. Como é Montado (Esqueleto + Malha + Acessórios)

- **Pacote:** `models/civilizations/greek/hoplite/`
- **Malha base (`hoplite_base.glb`):**
  - Tamanho: `15.03 KB` | **140 triângulos** (`394` vértices) | Dimensões: `0.73 x 1.75 x 0.65`
  - Textura da pele/armadura: `Infantry G Hoplite Standard` (UV=True, Direct3D/glTF)
  - Animação por **morph targets** (`.glb` separado por ação; 0 ossos de skinning)
- **Sockets disponíveis:** `LEFTHAND_Socket`, `RIGHTHAND_Socket`, `TOPOFHEAD_Socket`
- **Acessórios (`accessories/`):**
  - `RIGHTHAND_Socket` → `attachments_a_spear_copper.glb` (Lança de cobre/bronze)
  - `LEFTHAND_Socket` → `attachments_g_shield_large_copper.glb` (Escudo hoplita grande)
  - `TOPOFHEAD_Socket` → `infantry_g_hoplite_head_standard.glb` (Cabeça + elmo grego)

---

## 2. Animações

- **No pacote (`animations/`):**
  - Ocioso: `idle.glb`
  - Andando: `walk.glb`
  - Atacando: `attack.glb`
  - Morrendo: `death.glb`
- **No catálogo AoM original (`hoplite_anim.txt`):** `Idle`, `Bored`, `Walk`, `Attack`, `Death`, `Flail` (arremesso), `Garrison`. *(Não possui `Run` separado; usa `Walk`.)*

---

## 3. Poderes e Sinergias Divinas

- **Habilidade passiva:** Bônus de dano **+50% contra Cavalaria** (`AbstractCavalry`).
- **Poderes/Tecnologias que o afetam:**
  - **Zeus:** *Olympic Parentage* (+25% HP para infantaria).
  - **Atena:** *Sarissa* (+alcance/dano de lança para Hoplitas).
  - **Ares:** *Deimos Sword of Dread* / *Phobos' Spear of Panic* (bônus de ataque para infantaria).

---

## 4. Stats Base e Evolução das Armaduras

- **Custo:** `50 Comida` + `40 Ouro` | **População:** `2`
- **HP Base:** `115` | **Velocidade:** `4.0`
- **Dano Base:** `8 Hack`
- **Armadura Base:** `35% Hack` / `15% Pierce` / `99% Crush` (escudo pesado)
- **Evolução de Linha (Quartel):**
  1. **Medium Hoplite** (Era 3): +10% HP, +10% Ataque
  2. **Heavy Hoplite** (Era 3/4): +15% HP, +15% Ataque, armadura visual aprimorada
  3. **Champion Hoplite** (Era 4): +20% HP, +20% Ataque, visual de elite
- **Evolução de Armadura & Armas (Forja / Armory):**
  - *Copper / Bronze / Iron Weapons* (+10% dano por nível)
  - *Copper / Bronze / Iron Shields* (+10% armadura Pierce por nível)
  - *Copper / Bronze / Iron Mail* (+10% armadura Hack por nível)

---

## 5. Cutscenes de Campanha & Áudio (`sounds/`)

- **Cutscenes (`anim Cinematic`):** presente em `/sdcard/Extraido/anim2/hoplite_anim.txt` (`CinematicLogic` / cenas de campanha).
- **Áudio oficial:** `sounds/hoplite_snds.xml` (`hoplite_snds.xmb`) — falas de seleção/movimento/ataque e efeitos de lança/escudo.
