# Ficha Completa de Unidade — Peltasta (`peltast`)

> **Civilização:** Gregos (`greek`) | **Classe:** Arqueiro Anti-Arqueiro (`archer`) | **Edifício:** Arquearia (`Archery Range`) | **Era mínima:** Era 3 (Heroica)

---

## 1. Como é Montado (Esqueleto + Malha + Acessórios)

- **Pacote:** `models/civilizations/greek/peltast/`
- **Malha base (`peltast_base.glb`):**
  - Texturas: `Archer G Peltast Standard` (corpo) + `Archer G Peltast Cape Standard` (capa) + `Archer G Peltast Head Standard` (cabeça/elmo)
  - Animação por **morph targets** (`.glb` separado por ação)
- **Acessórios:** Dardo/azagaia de arremesso + escudo leve (pelta)

---

## 2. Animações

- **No catálogo AoM original (`/sdcard/Extraido/anim2/peltast_anim.txt`):** `Idle`, `Bored`, `walk`, `RangedAttack`, `Death`, `Flail`. *(Não possui `Run` separado nem `Cinematic`.)*

---

## 3. Poderes e Sinergias Divinas

- **Habilidade passiva:** Bônus massivo de **+150% (2.5x) contra Arqueiros** (`AbstractArcher`).
- **Poderes/Tecnologias que o afetam:**
  - **Apolo:** *Sun Ray* (+10% alcance e +10% dano).
  - **Ártemis:** *Shafts of Plague* (+15% dano Pierce + veneno).

---

## 4. Stats Base e Evolução das Armaduras

- **Custo:** `50 Comida` + `35 Ouro` | **População:** `2`
- **HP Base:** `75` | **Velocidade:** `4.5` | **Alcance:** `14`
- **Dano Base:** `5 Pierce` (com bônus 2.5x contra Arqueiros)
- **Armadura Base:** `10% Hack` / `45% Pierce` / `99% Crush`
- **Evolução de Linha (Arquearia):** *Medium → Heavy → Champion Peltast*
- **Evolução de Armadura & Armas (Forja / Armory):**
  - *Copper / Bronze / Iron Weapons* (+10% dano por nível)
  - *Copper / Bronze / Iron Shields* (+10% armadura Pierce por nível)
  - *Copper / Bronze / Iron Mail* (+10% armadura Hack por nível)

---

## 5. Cutscenes de Campanha & Áudio (`sounds/`)

- **Cutscenes (`anim Cinematic`):** nenhuma cutscene exclusiva em `/sdcard/Extraido/anim2/peltast_anim.txt`.
- **Áudio oficial:** `sounds/peltast_snds.xml` (`peltast_snds.xmb`).
