# Ficha Completa de Unidade — Mirmidão (`myrmidon`)

> **Civilização:** Gregos — **Exclusivo de Zeus** (`greek` / `zeus_major`) | **Classe:** Infantaria de Elite (`infantry`) | **Edifício:** Fortaleza (`Fortress`) | **Era mínima:** Era 3 (Heroica)

---

## 1. Como é Montado (Esqueleto + Malha + Acessórios)

- **Pacote:** `models/civilizations/greek/myrmidon/`
- **Malha base (`myrmidon_base.glb`):**
  - Tamanho: `17.72 KB` | **143 triângulos** (`453` vértices) | Dimensões: `0.77 x 1.79 x 0.81`
  - Texturas: `Infantry G Myrmidon Iron` (corpo/armadura) + `Infantry G Myrmidon Head Iron` (elmo/cabeça)
  - Animação por **morph targets** (`.glb` separado por ação; 0 ossos de skinning)
- **Sockets disponíveis:** `LEFTHAND_Socket`, `RIGHTHAND_Socket`, `TOPOFHEAD_Socket`
- **Acessórios (`accessories/`):**
  - `RIGHTHAND_Socket` → `attachments_g_sword_standard.glb` (Espada grega)
  - `LEFTHAND_Socket` → `attachments_g_shield_large_copper.glb` (Escudo grego grande)
  - `TOPOFHEAD_Socket` → `infantry_g_myrmidon_head_iron.glb` (Elmo de ferro dos Mirmidões)

---

## 2. Animações

- **No pacote (`animations/`):**
  - Ocioso: `idle.glb`
  - Andando: `walk.glb`
  - Atacando: `attack.glb`
  - Morrendo: `death.glb`
- **No catálogo AoM original (`/sdcard/Extraido/anim2/myrmidon_anim.txt`):** `Idle`, `Bored`, `Attack`, `Death`, `Walk`, `Flail` (arremesso), `Cinematic`. *(Não possui `Run` separado; usa `Walk`.)*
  - **Cutscenes de Campanha (`anim Cinematic`):**
    - `Myrmidon_x03comehere` (Missão `x03` — *The New Atlantis*)
    - `Myrmidon_x03youtell` (Missão `x03` — *The New Atlantis*)

---

## 3. Poderes e Sinergias Divinas

- **Habilidade passiva:** Bônus de dano **+100% contra unidades não-gregas** (ou bônus contra arqueiros/cavalaria conforme balanceamento AoM: The Titans) e ataque divino/penetrante alto.
- **Poderes/Tecnologias que o afetam:**
  - **Zeus (Exclusivo):** *Olympic Parentage* (+25% HP).
  - **Atena:** *Aegis Shield* (+armadura Pierce).
  - **Ares:** *Deimos Sword of Dread* (+dano de infantaria).

---

## 4. Stats Base e Evolução das Armaduras

- **Custo:** `70 Comida` + `50 Ouro` + `5 Favor` | **População:** `3`
- **HP Base:** `120` | **Velocidade:** `4.2`
- **Dano Base:** `12 Hack`
- **Armadura Base:** `40% Hack` / `20% Pierce` / `99% Crush`
- **Evolução de Linha:** Unidade única da Fortaleza (não tem Medium/Heavy/Champion — já nasce em nível elite).
- **Evolução de Armadura & Armas (Forja / Armory):**
  - *Copper / Bronze / Iron Weapons* (+10% dano por nível)
  - *Copper / Bronze / Iron Shields* (+10% armadura Pierce por nível)
  - *Copper / Bronze / Iron Mail* (+10% armadura Hack por nível)

---

## 5. Áudio / Sons (`sounds/`)

- **Áudio oficial:** `sounds/myrmidon_snds.xml` (`myrmidon_snds.xmb`) — falas de seleção/movimento/ataque e efeitos de espada/escudo.
