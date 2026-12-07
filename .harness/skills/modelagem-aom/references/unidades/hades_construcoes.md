# Construções & Evoluções — Hades (`hades_major`)

> Referência completa de todas as construções de **Hades**, suas evoluções de era, tecnologias internas, estrutura 3D, animações, texturas e ícones.
> **Bônus Passivo de Hades:** Todas as construções possuem **+20% HP**; Arqueiros e Torres possuem **+15% de ataque**.

---

## 1. Construções Econômicas & Civis
| Construção | Era | Função Principal | Bônus / Evoluções |
| :--- | :--- | :--- | :--- |
| **Centro Urbano** (`Town Center`) | Era 1 | Treina Aldeões e Heróis; ponto de entrega de recursos; avança de Era. | `+20% HP` (Hades); ataque à distância contra inimigos próximos. |
| **Casa** (`House`) | Era 1 | `+10` População (máximo 10 casas = `+100` pop). | `+20% HP` (Hades). |
| **Celeiro** (`Granary`) | Era 1 | Ponto de entrega de **Comida** (caça, frutas, fazendas). | Pesquisas de coleta de Comida. |
| **Armazém** (`Storehouse`) | Era 1 | Ponto de entrega de **Madeira** e **Ouro**. | Pesquisas de coleta de Madeira e Ouro. |
| **Fazenda** (`Farm`) | Era 2 | Fonte infinita de **Comida** (1 Aldeão por fazenda). | Melhorada por `Plow` → `Irrigation` → `Flood Control`. |
| **Mercado** (`Market`) | Era 3 | Troca recursos; treina **Caravanas de Comércio** (`Caravan`). | `Coinage`, `Tax Collectors`. |
| **Doca** (`Dock`) | Era 1 | Treina Barcos de Pesca, Transporte e Navios de Guerra/Míticos. | `Purse Seine`, `Salt Amphora`, `Enclosed Deck`, `Heavy/Champion Warships`. |

---

## 2. Construções Militares & Míticas
| Construção | Era | Unidades / Tecnologias | Bônus Hades |
| :--- | :--- | :--- | :--- |
| **Quartel** (`Military Academy`) | Era 2 | Treina **Hoplita** e **Hipaspista**. | Evoluções `Medium` → `Heavy` → `Champion`. |
| **Arquearia** (`Archery Range`) | Era 2 | Treina **Toxotes** e **Peltasta**. | `+15%` ataque (Hades) + `Medium` → `Heavy` → `Champion`. |
| **Estábulo** (`Stable`) | Era 2 | Treina **Hippikon** e **Prodromos**. | `Medium` → `Heavy` → `Champion`. |
| **Forja** (`Armory`) | Era 2 | Melhorias globais de ataque e armadura humana + `Ballistics` / `Burning Pitch`. | `Forge of Olympus` (se escolher **Hefesto**). |
| **Templo** (`Temple`) | Era 1 | Gera **Favor** (Aldeões rezando) + **Sombra de Hades**; treina Unidades Míticas. | Tecnologias Míticas dos deuses menores de Hades. |
| **Fortaleza** (`Fortress`) | Era 3 | Treina **Gastraphetes** *(exclusivo de Hades)*, **Petrobolos** e **Helepolis**. | `+15%` ataque de torre + `Engineers`, `Draft Horses`. |

---

## 3. Construções Defensivas & Era 5
| Construção | Era | Função |
| :--- | :--- | :--- |
| **Torre de Vigia** (`Sentry Tower`) | Era 1 | Defesa fixa; `+20% HP` e `+15%` ataque (Hades). Evolui: `Watch Tower` → `Guard Tower` → `Ballista Tower`. |
| **Muralha & Portão** (`Wall` / `Gate`) | Era 1 | Bloqueio de terreno; `+20% HP` (Hades). Evolui: `Wooden` → `Stone` → `Fortified` → `Citadel`. |
| **Maravilha** (`Wonder`) | Era 5 | Vitória por Maravilha (10 min de contagem regressiva). |
| **Portão do Titã** (`Titan Gate`) | Era 5 | Invoca o **Titã Grego** após pesquisa de `Secrets of the Titans`. |

---

## 4. Árvore Completa de Evoluções (Deuses Menores de Hades)

### Avanço de Era (Centro Urbano)
- **Era 1 → Era 2 (Clássica):** **Atena** *(Restoration)* ou **Ares** *(Pestilence)* — `400 Comida`.
- **Era 2 → Era 3 (Heroica):** **Apolo** *(Underworld Passage)* ou **Afrodite** *(Curse)* — `800 Comida, 500 Ouro`.
- **Era 3 → Era 4 (Mítica):** **Hefesto** *(Plenty)* ou **Ártemis** *(Earthquake)* — `1000 Comida, 1000 Ouro`.

### Tecnologias Míticas de Hades (Templo & Forja)
- **Hades:** *Vaults of Erebus* (gera ouro continuamente no Cofre).
- **Atena:** *Aegis Shield* (`+10%` armadura Pierce) · *Sarissa* (`+alcance` Hoplita) · *Labyrinth of Minos* (`+HP` Minotauro).
- **Ares:** *Deimos Sword of Dread* (`+15%` dano Hoplita) · *Phobos' Spear of Panic* (`+HP` Hipaspista) · *Enyo's Bow of Horror* (`+dano` Toxotes) · *Will of Kronos* (`+HP` Ciclope).
- **Apolo:** *Sun Ray* (`+10%` alcance e dano Arqueiros/Mantícora) · *Temple of Healing* (Templo cura aliados).
- **Afrodite:** *Golden Apples* (Aldeões geram Favor 25% mais rápido) · *Divine Blood* (`+15%` HP/velocidade de Aldeões) · *Roar of Orthus* (`+HP/dano` Leão de Nemeia).
- **Hefesto:** *Forge of Olympus* (pesquisas da Forja 50% mais baratas) · *Hand/Shoulder of Talos* (`+HP/armadura` Colosso).
- **Ártemis:** *Shafts of Plague* (`+15%` dano Arqueiros) · *Trierarch* (`+HP` Navios) · *Flames of Typhon* (`+HP/dano` Quimera).

---

## 5. Estrutura 3D, Animações, Texturas & Ícones
- **Malha & Texturas:** Segue o pacote modular grego (`models/civilizations/greek/cidade/<construcao>/<construcao>_base.glb`) com variação de bandeira/emblema escuro/púrpura de **Hades** (`hades_major`).
- **Construção & Destruição:** Andaimes de madeira progressivos na construção (`build_01` → `build_03`) e desabamento com fumaça/poeira na destruição (`collapse`).
- **Ícones das Tecnologias:** Cada construção exibe seus ícones de pesquisa com tooltip de custo (`Comida / Madeira / Ouro / Favor`) e bônus exato na unidade.

---

## 6. Ícones & Texturas de Evolução
- **Evoluções de Unidade (`Medium` → `Heavy` → `Champion`):** Cada nível troca o ícone da barra de treinamento e aplica o sufixo visual correspondente na armadura/elmo (`bronze` → `iron` → `champion`).
- **Melhorias da Forja (`Copper` → `Bronze` → `Iron`):** Ícones progressivos de espada, malha e escudo; aplicam bônus globais em todas as unidades humanas.

---

## 7. Ícones & Efeitos Detalhados por Construção

### Centro Urbano (`Town Center`)
- **Avanço de Era:** Ícones dos deuses menores (*Atena / Ares* → *Apolo / Afrodite* → *Hefesto / Ártemis*).
- **Watch Tower / Guard Tower / Ballista Tower** (evolução compartilhada com Torres) e **Town Watch** (`+alcance` de visão).

### Celeiro (`Granary`) & Armazém (`Storehouse`)
- **Caça / Frutas (`Hunting Dogs`):** `+20%` velocidade de coleta de caça.
- **Fazenda (`Plow` → `Irrigation` → `Flood Control`):** `+10% / +15% / +20%` velocidade de coleta em Fazendas.
- **Madeira (`Hand Axe` → `Bow Saw` → `Carpenters`):** `+10% / +15% / +20%` velocidade de corte de madeira.
- **Ouro (`Pickaxe` → `Shaft Mine` → `Quarry`):** `+10% / +15% / +20%` velocidade de mineração de ouro.

### Forja (`Armory`) — Melhorias Globais de Combate
- **Copper → Bronze → Iron Weapons:** `+10%` de dano por nível para **todas** as unidades humanas.
- **Copper → Bronze → Iron Shields:** `+10%` de armadura **Pierce** por nível para **todas** as unidades humanas.
- **Copper → Bronze → Iron Mail:** `+10%` de armadura **Hack** por nível para **todas** as unidades humanas.
- **Burning Pitch:** `+25%` de dano contra edifícios para Arqueiros, Torres e Navios.
- **Ballistics:** Projéteis de Arqueiros, Torres e Centros Urbanos acertam alvos em movimento com precisão.
- **Forge of Olympus** *(se escolher Hefesto na Era 4)*: pesquisas da Forja `50%` mais baratas.

### Quartel, Arquearia & Estábulo
- **Medium → Heavy → Champion (`Hoplite` / `Hypaspist` / `Toxotes` / `Peltast` / `Hippikon` / `Prodromos`):** `+10% / +15% / +20%` de **HP** e **Ataque** + evolução visual da armadura.

### Fortaleza (`Fortress`) & Mercado (`Market`)
- **Gastraphetes** *(exclusivo de Hades)*: Arqueiro pesado com `+15%` ataque passivo de Hades.
- **Engineers** (`Fortress`): `+25%` de dano e `+2` de alcance para `Petrobolos` e `Helepolis`.
- **Draft Horses** (`Fortress`): `+20%` de velocidade para armas de cerco.
- **Coinage** (`Market`): `+20%` de ouro gerado pelas Caravanas de Comércio.
- **Tax Collectors** (`Market`): reduz taxa de troca no Mercado.

### Doca (`Dock`)
- **Purse Seine:** `+30%` velocidade de coleta dos Barcos de Pesca.
- **Salt Amphora:** `+30%` velocidade de coleta e `+10` capacidade dos Barcos de Pesca.
- **Enclosed Deck:** `+5` capacidade de transporte nos Navios de Transporte.
- **Heavy Warships → Champion Warships:** `+15% / +20%` HP e Ataque para `Trirreme`, `Penteconter` e `Juggernaut`.

### Muralhas & Torres
- **Stone Wall → Fortified Wall → Citadel:** aumenta progressivamente o HP e a armadura das Muralhas e Portões (somado ao `+20%` HP passivo de Hades).
- **Crenellations:** `+2` de alcance e `+20%` de dano para todas as Torres (somado ao `+15%` de ataque passivo de Hades).

### Templo (`Temple`) — Gerais & Míticas
- **Omniscience** (Era 4): revela todas as unidades inimigas no minimapa/mapa.
- **Secrets of the Titans** (Era 5): libera a construção do **Portão do Titã**.
- **Tecnologias Míticas de Hades:** *Vaults of Erebus* (Hades), *Aegis Shield / Sarissa / Labyrinth of Minos* (Atena), *Deimos Sword / Phobos' Spear / Enyo's Bow / Will of Kronos* (Ares), *Sun Ray / Temple of Healing* (Apolo), *Golden Apples / Divine Blood / Roar of Orthus* (Afrodite), *Forge of Olympus / Hand of Talos / Shoulder of Talos* (Hefesto), *Shafts of Plague / Trierarch / Flames of Typhon* (Ártemis).
