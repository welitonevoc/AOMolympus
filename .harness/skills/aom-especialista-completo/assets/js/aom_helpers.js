/* AoM Helpers - Utilitários JavaScript para tooling web de Age of Mythology
 * Use em visualizadores HTML, conversores, validadores web.
 * Não depende de bibliotecas externas.
 */

const AOMH = (() => {

  // ---------- Constantes ----------
  const CULTURES = {
    0: "Greek", 1: "Egyptian", 2: "Norse", 3: "Atlantean", 4: "Chinese",
  };

  const AGES = {
    1: "Archaic", 2: "Classical", 3: "Heroic", 4: "Mythic", 5: "Titan",
  };

  const RESOURCES = {
    0: "Food", 1: "Wood", 2: "Gold", 3: "Favor", 4: "Population",
  };

  const UNIT_STATES = {
    1: "Alive", 2: "Dead", 3: "Any", 4: "Building", 5: "Idle",
    6: "Garrisoned", 7: "InCombat",
  };

  const MOVEMENT_TYPES = {
    land: "Terrestre", air: "Aérea", water: "Aquática",
    amphibious: "Anfíbia", fly: "Voo",
  };

  // ---------- Conversões ----------
  const TILE_TO_METER = 4;

  function tilesToMeters(tiles) { return tiles * TILE_TO_METER; }
  function metersToTiles(meters) { return meters / TILE_TO_METER; }

  // Mapa 256x256 tiles = 1024x1024 metros
  function tilesToFraction(tiles, mapTiles = 256) {
    return tiles / mapTiles;
  }
  function fractionToTiles(frac, mapTiles = 256) {
    return frac * mapTiles;
  }

  // ---------- Formatadores ----------
  function formatCost(costObj) {
    const parts = [];
    if (costObj.food > 0) parts.push(`${costObj.food} Food`);
    if (costObj.wood > 0) parts.push(`${costObj.wood} Wood`);
    if (costObj.gold > 0) parts.push(`${costObj.gold} Gold`);
    if (costObj.favor > 0) parts.push(`${costObj.favor} Favor`);
    return parts.length ? parts.join(" + ") : "Grátis";
  }

  function formatHP(hp) {
    return hp >= 1000 ? (hp / 1000).toFixed(1) + "k" : hp.toFixed(0);
  }

  function cultureName(id) {
    return CULTURES[id] ?? `Unknown(${id})`;
  }

  function ageName(id) {
    return AGES[id] ?? `Unknown(${id})`;
  }

  // ---------- Validadores ----------
  function isValidDbid(id) {
    return Number.isInteger(id) && id > 0 && id < 10000000;
  }

  function isValidCulture(id) {
    return id in CULTURES;
  }

  function isValidAge(id) {
    return id in AGES;
  }

  // ---------- Análise de Balance ----------
  function computeCostPerHP(units) {
    return units
      .filter(u => u.hp > 50 && u.total_cost > 0)
      .map(u => ({ ...u, cost_per_hp: u.total_cost / u.hp }))
      .sort((a, b) => a.cost_per_hp - b.cost_per_hp);
  }

  function detectOutliers(units, field = "hp", k = 1.5) {
    const values = units.map(u => u[field]).filter(v => v > 0).sort((a, b) => a - b);
    if (values.length < 4) return [];
    const q1 = values[Math.floor(values.length / 4)];
    const q3 = values[Math.floor(3 * values.length / 4)];
    const iqr = q3 - q1;
    const lower = q1 - k * iqr;
    const upper = q3 + k * iqr;
    return units.filter(u => u[field] < lower || u[field] > upper);
  }

  // ---------- Export ----------
  function toCSV(records, fields) {
    if (!records.length) return "";
    const header = fields.join(",");
    const rows = records.map(r =>
      fields.map(f => {
        const v = r[f] ?? "";
        return String(v).includes(",") ? `"${String(v).replace(/"/g, '""')}"` : v;
      }).join(",")
    );
    return [header, ...rows].join("\n");
  }

  return {
    CULTURES, AGES, RESOURCES, UNIT_STATES, MOVEMENT_TYPES,
    TILE_TO_METER,
    tilesToMeters, metersToTiles,
    tilesToFraction, fractionToTiles,
    formatCost, formatHP, cultureName, ageName,
    isValidDbid, isValidCulture, isValidAge,
    computeCostPerHP, detectOutliers,
    toCSV,
  };

})();

// Export para uso em Node.js (se disponível)
if (typeof module !== 'undefined' && module.exports) {
  module.exports = AOMH;
}
