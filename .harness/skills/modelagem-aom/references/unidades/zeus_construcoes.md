# Construções de Zeus & Evoluções (`greek` / `zeus_major`)

> **Fonte:** `models/civilizations/greek/cidade/` e `/sdcard/Extraido/data2/` (`protox.xmb`, `techtreex.xmb`)

---

## 1. Econômicas & População

| Construção | Era | O que faz / Treina / Pesquisa | Evoluções |
|---|---|---|---|
| **Centro Urbano** (`Town Center`) | Era 1+ | Treina **Aldeão** e os **4 Heróis** (Jasão, Odisseu, Héracles, Belerofonte). Avança de Era (Clássica, Heroica, Mítica). | **Fortified Town Center** (Era 3/4, +HP e flechas) |
| **Casa** (`House`) | Era 1 | +10 População (máx. 10 casas). | HP aumenta com avanços de Era |
| **Celeiro** (`Granary`) | Era 1 | Ponto de entrega de Alimento. Pesquisa **Husbandry** (coleta de rebanho) e **Plow / Irrigation** (fazendas). | — |
| **Armazém** (`Storehouse`) | Era 1 | Ponto de entrega de Madeira e Ouro. Pesquisa **Hand Axe / Bow Saw / Carpenters** (madeira) e **Pickaxe / Shaft Mine / Quarry** (ouro). | — |
| **Fazenda** (`Farm`) | Era 1 | Gera Alimento infinito (1 aldeão por fazenda). | Melhora com *Plow*, *Irrigation*, *Flood Control* |
| **Mercado** (`Market`) | Era 3 | Treina **Caravana de Comércio**. Troca recursos e pesquisa **Coinage** (+ouro em rotas) e **Tax Collectors**. | — |

---

## 2. Militares & Tecnológicas

| Construção | Era | O que faz / Treina / Pesquisa | Evoluções |
|---|---|---|---|
| **Quartel** (`Military Academy`) | Era 2 | Treina **Hoplita** e **Hipaspista**. Pesquisa *Medium / Heavy / Champion* para ambos. | — |
| **Arquearia** (`Archery Range`) | Era 2 | Treina **Toxotes** e **Peltasta**. Pesquisa *Medium / Heavy / Champion* para ambos. | — |
| **Estábulo** (`Stable`) | Era 2 | Treina **Hippeus** e **Pródromo**. Pesquisa *Medium / Heavy / Champion* para ambos. | — |
| **Forja** (`Armory`) | Era 2 | Pesquisa melhorias globais de ataque e armadura: **Copper → Bronze → Iron** (*Weapons*, *Mail*, *Shields*) + **Burning Pitch** e **Ballistics**. | — |
| **Templo** (`Temple`) | Era 1 | Gera Favor (adoração). Treina **Pégaso, Minotauro, Centauro, Mantícora, Hidra, Medusa, Colosso**. Pesquisa tecnologias míticas dos Deuses Menores. | — |
| **Fortaleza** (`Fortress`) | Era 3 | Dispara flechas defensivas. Treina **Mirmidão** (exclusivo Zeus), **Petrobolos** e **Helepolis**. Pesquisa **Engineers** (cerco) e **Draft Horses**. | — |
| **Doca** (`Dock`) | Era 1 | Treina **Barco de Pesca, Transporte, Trirreme, Penteconter, Juggernaut, Cila, Carcinos**. Pesquisa *Purse Seine*, *Salt Amphora*, *Heavy/Champion Warships*. | — |

---

## 3. Defensivas & Especiais

| Construção | Era | O que faz / Evoluções |
|---|---|---|
| **Torre de Vigia** (`Tower`) | Era 1 | Dispara flechas. Evolui: **Sentry Tower → Watch Tower → Guard Tower → Ballista Tower** + *Crenellations*. |
| **Muralha & Portão** (`Wall / Gate`) | Era 1 | Bloqueia passagem. Evolui: **Wooden Wall → Stone Wall → Fortified Wall → Citadel**. |
| **Farol** (`Lighthouse`) | Era 3 | Revela grande área no mar/costa (visão pura). |
| **Maravilha** (`Wonder`) | Era 4 | Vitória por Maravilha (10 minutos) ou bônus em modos especiais. |
| **Portão do Titã** (`Titan Gate`) | Era 5 | Após escavação pelos aldeões, invoca o **Titã Grego** (`titan_greek`). |

---

## 4. Árvore Completa de Evoluções (Custos & Bônus)

### 4.1 Avanços de Era (Centro Urbano)
| Transição | Deuses Menores de Zeus | Custo | Bônus |
|---|---|---|---|
| **Era 1 → Era 2 (Clássica)** | **Atena** ou **Hermes** | `400 Comida` | Libera Quartel, Arquearia, Estábulo, Forja + Poder Divino |
| **Era 2 → Era 3 (Heroica)** | **Apolo** ou **Dionísio** | `800 Comida + 500 Ouro` | Libera Fortaleza, Mercado + Poder Divino |
| **Era 3 → Era 4 (Mítica)** | **Hera** ou **Hefesto** | `1000 Comida + 1000 Ouro` | Libera Maravilha, Portão do Titã + Poder Divino |
| **Era 4 → Era 5 (Titã)** | *Secrets of the Titans* | `800 Comida + 800 Madeira + 800 Ouro + 50 Favor` | Libera construção do **Portão do Titã** |

### 4.2 Evolução de Unidades (Quartel, Arquearia, Estábulo, Doca)
- **Medium** (Era 3): `150 Madeira + 150 Ouro` → **+10% HP, +10% Ataque**
- **Heavy** (Era 3/4): `300 Madeira + 300 Ouro` → **+15% HP, +15% Ataque** + visual aprimorado
- **Champion** (Era 4): `500 Madeira + 500 Ouro` → **+20% HP, +20% Ataque** + visual de elite

### 4.3 Forja (`Armory` — Global para Humanos)
- **Armas (*Copper → Bronze → Iron Weapons*):** +10% dano por nível (`200/300/400` recursos).
- **Escudos (*Copper → Bronze → Iron Shields*):** +10% armadura Pierce por nível.
- **Armaduras (*Copper → Bronze → Iron Mail*):** +10% armadura Hack por nível.
- **Burning Pitch** (Era 3): +25% dano contra edifícios para arqueiros e torres.
- **Ballistics** (Era 3): projéteis de arqueiros e torres acertam alvos em movimento.

### 4.4 Tecnologias Míticas de Zeus (Templo)
- **Zeus:** *Olympic Parentage* (+25% HP para heróis e infantaria).
- **Atena:** *Aegis Shield* (+10% armadura Pierce) · *Sarissa* (+alcance Hoplita) · *Labyrinth of Minos* (+HP Minotauro).
- **Hermes:** *Winged Messenger* (+velocidade Pégaso) · *Sylvan Lore* (+velocidade Centauro) · *Spirited Charge* (+dano Cavalaria).
- **Apolo:** *Sun Ray* (+10% alcance e dano Arqueiros/Mantícora) · *Temple of Healing* (Templo cura aliados).
- **Dionísio:** *Bacchanalia* (+5% HP todas unidades) · *Thracian Horses* (+20% HP Cavalaria).
- **Hera:** *Monstrous Rage* (+25% dano Unidades Míticas) · *Athenian Wall* (+HP edifícios).
- **Hefesto:** *Forge of Olympus* (pesquisas da Forja 50% mais baratas) · *Hand/Shoulder of Talos* (+HP/armadura Colosso).

---

## 5. Estrutura 3D, Construção, Destruição & Texturas (`models/civilizations/greek/cidade/`)

| Construção | Malha Base | Texturas | Animações (`build` / `death` / `idle`) |
|---|---|---|---|
| `academy` | 220t (284.59 KB) | Building Attachments, Building G RoofAge1, Building G WallsAge1 | death.glb, idle.glb |
| `archery_range` | 177t (281.31 KB) | Building Attachments, Building G WallsAge1, Building G RoofAge1 | death.glb, idle.glb |
| `destroyed_buildings_large` | 283t (239.13 KB) | building g fortresswall destructed, building g fortresswall2 Destructed | idle.glb |
| `destruicao_fortaleza` | 1239t (533.41 KB) | Building Attachments | estático |
| `destruicao_maravilha` | 1273t (480.38 KB) | Building G Zues Wonder | estático |
| `destruicao_torre` | 264t (179.8 KB) | Building G Towers | estático |
| `fortress` | 504t (301.05 KB) | Building Attachments, Building G FortressWall, Building G FortressWall2 | attack.glb, death.glb, idle.glb |
| `granary` | 241t (359.41 KB) | Building Attachments, building E Age2 accessories, building E Props | death.glb, idle.glb |
| `misc_stairs` | 1104t (73.01 KB) | World G ZuesStairs | idle.glb |
| `ruins` | 166t (23.48 KB) | Building G Ruins | idle.glb |
| `santuario_grego` | 140t (48.65 KB) | building x shrine | estático |
| `stable` | 303t (286.82 KB) | Building Attachments, Building G WallsAge1, Building G RoofAge1 | death.glb, idle.glb |
| `storehouse` | 142t (98.23 KB) | Building G Age0 | death.glb, idle.glb |
| `temple_underworld` | 1016t (154.67 KB) | World G Hades Temple | death.glb, idle.glb |
| `town_center` | 406t (215.33 KB) | Building Attachments, Building G SettlementAge1, Building G SettlementFence | estático |

---

## 6. Ícones Oficiais de Evoluções & Tecnologias (`/sdcard/Extraido/textures/`)

| Arquivo de Ícone |
|---|


| Evolução / Tecnologia | Padrão de Textura / Ícone no Catálogo (`textures.md`) |
|---|---|
| **Copper / Bronze / Iron** (Unidades) | `textures/* copper.ddt`, `textures/* bronze.ddt`, `textures/* iron.ddt` |
| **Ícones de Tecnologias & Poderes** | Referenciados por `<icon>` dentro de `/sdcard/Extraido/data2/techtreex.xmb` |

---

## 7. Ícones & Efeitos Detalhados por Construção (O que cada tecnologia melhora)

### Centro Urbano (`Town Center`)
- **Age 2 / 3 / 4 (`Classical / Heroic / Mythic Age`):** Avança de Era, libera novas construções, unidades e Poderes Divinos.
- **Fortified Town Center:** `+50% HP` e `+20% ataque` do Centro Urbano.
- **Watch Tower / Guard Tower / Ballista Tower** (Era 2/3/4): `+HP`, `+alcance` e `+dano` em todas as Torres.

### Celeiro (`Granary`) & Armazém (`Storehouse`)
- **Husbandry** (`Granary`): `+10%` coleta de animais/rebanho e `+5` capacidade de carga dos Aldeões.
- **Plow → Irrigation → Flood Control** (`Granary`): `+10% / +15% / +20%` velocidade de coleta em Fazendas.
- **Hand Axe → Bow Saw → Carpenters** (`Storehouse`): `+10% / +15% / +20%` coleta de Madeira.
- **Pickaxe → Shaft Mine → Quarry** (`Storehouse`): `+10% / +15% / +20%` coleta de Ouro.

### Forja (`Armory`) — Melhorias Globais de Combate
- **Copper → Bronze → Iron Weapons:** `+10%` de dano por nível para **todas** as unidades humanas (Infantaria, Arqueiros, Cavalaria).
- **Copper → Bronze → Iron Shields:** `+10%` de armadura **Pierce** por nível para **todas** as unidades humanas.
- **Copper → Bronze → Iron Mail:** `+10%` de armadura **Hack** por nível para **todas** as unidades humanas.
- **Burning Pitch:** `+25%` de dano contra edifícios para Arqueiros, Torres e Navios.
- **Ballistics:** Projéteis de Arqueiros, Torres e Centros Urbanos acertam alvos em movimento com precisão.

### Quartel, Arquearia & Estábulo
- **Medium → Heavy → Champion (Hoplite / Hypaspist / Toxotes / Peltast / Hippikon / Prodromos):** `+10% / +15% / +20%` de **HP** e **Ataque** da respectiva unidade + evolução visual da armadura.

### Fortaleza (`Fortress`) & Mercado (`Market`)
- **Engineers** (`Fortress`): `+25%` de dano e `+2` de alcance para Petrobolos e Helepolis.
- **Draft Horses** (`Fortress`): `+20%` de velocidade para armas de cerco.
- **Coinage** (`Market`): `+20%` de ouro gerado pelas Caravanas de Comércio.
- **Tax Collectors** (`Market`): reduz taxa de troca no Mercado.

### Doca (`Dock`)
- **Purse Seine:** `+30%` velocidade de coleta dos Barcos de Pesca.
- **Salt Amphora:** `+30%` velocidade de coleta e `+10` capacidade dos Barcos de Pesca.
- **Enclosed Deck:** `+5` capacidade de transporte nos Navios de Transporte.
- **Heavy Warships → Champion Warships:** `+15% / +20%` HP e Ataque para Trirreme, Penteconter e Juggernaut.

### Muralhas & Torres
- **Stone Wall → Fortified Wall → Citadel:** aumenta progressivamente o HP e a armadura das Muralhas e Portões.
- **Crenellations:** `+2` de alcance e `+20%` de dano para todas as Torres.

### Templo (`Temple`) — Gerais & Míticas
- **Omniscience** (Era 4): revela todas as unidades inimigas no minimapa/mapa.
- **Secrets of the Titans** (Era 5): libera a construção do **Portão do Titã**.
- **Tecnologias Míticas de Zeus:** *Olympic Parentage* (Zeus), *Aegis Shield / Sarissa / Labyrinth of Minos* (Atena), *Winged Messenger / Sylvan Lore / Spirited Charge* (Hermes), *Sun Ray / Temple of Healing* (Apolo), *Bacchanalia / Thracian Horses* (Dionísio), *Monstrous Rage / Athenian Wall* (Hera), *Forge of Olympus / Hand of Talos / Shoulder of Talos* (Hefesto).
