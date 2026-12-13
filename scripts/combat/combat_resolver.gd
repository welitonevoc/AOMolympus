class_name CombatResolver
extends RefCounted
## Motor de regras de combate e formacoes taticas de Age of Mythology: Olympus.
## Triangulo classico: Infantaria > Cavalaria > Arqueiros > Infantaria.
## Herois multiplicam dano contra Unidades Miticas (2.75x); Cerco destroi estruturas (3.0x).


static func get_counter_multiplier(attacker_role: String, defender_role: String, target_is_building: bool) -> float:
	# Titãs e poderes divinos transcendem a matriz convencional
	if attacker_role == "titan":
		if target_is_building:
			return 3.5
		if defender_role in ["infantry", "archer", "cavalry", "worker"]:
			return 2.5
		if defender_role == "myth":
			return 2.0
		return 1.5

	# Mapeamento para a OlympusCombatMatrix
	var atk_c := OlympusCombatMatrix.parse_unit_class(attacker_role)
	var def_c := OlympusCombatMatrix.UnitClass.BUILDING if target_is_building else OlympusCombatMatrix.parse_unit_class(defender_role)

	if OlympusCombatMatrix.CLASS_MULTIPLIERS.has(atk_c):
		var inner: Dictionary = OlympusCombatMatrix.CLASS_MULTIPLIERS[atk_c]
		if inner.has(def_c):
			return float(inner[def_c])

	return 1.0


static func compute_aom_damage(
	hack_attack: float,
	pierce_attack: float,
	crush_attack: float,
	divine_attack: float,
	attacker_role: String,
	attacker_formation: String,
	defender_role: String,
	defender_hack_armor: float,
	defender_pierce_armor: float,
	defender_crush_armor: float,
	defender_formation: String,
	target_is_building: bool = false
) -> float:
	var atk_form: Dictionary = PantheonCatalog.get_formation(attacker_formation)
	var def_form: Dictionary = PantheonCatalog.get_formation(defender_formation)

	var atk_mult: float = float(atk_form.get("attack_mult", 1.0))
	if GameState.is_wonder_age and (attacker_role == "myth" or attacker_role == "titan"):
		atk_mult *= 1.50

	var counter_mult: float = get_counter_multiplier(attacker_role, defender_role, target_is_building)
	var form_armor: float = 0.0 if target_is_building else float(def_form.get("armor_bonus", 0.0))

	var atk_c: OlympusCombatMatrix.UnitClass = OlympusCombatMatrix.parse_unit_class(attacker_role)
	var def_c: OlympusCombatMatrix.UnitClass = OlympusCombatMatrix.UnitClass.BUILDING if target_is_building else OlympusCombatMatrix.parse_unit_class(defender_role)

	return OlympusCombatMatrix.compute_multichannel_damage(
		atk_c,
		def_c,
		hack_attack * atk_mult,
		pierce_attack * atk_mult,
		crush_attack * atk_mult,
		divine_attack * atk_mult,
		defender_hack_armor + form_armor,
		defender_pierce_armor + form_armor,
		defender_crush_armor,
		counter_mult
	)


static func compute_damage(
	base_attack: float,
	attacker_role: String,
	attacker_formation: String,
	defender_role: String,
	defender_armor: float,
	defender_formation: String,
	target_is_building: bool = false
) -> float:
	return compute_aom_damage(
		base_attack,
		0.0,
		0.0,
		0.0,
		attacker_role,
		attacker_formation,
		defender_role,
		defender_armor,
		defender_armor,
		0.0,
		defender_formation,
		target_is_building
	)


static func compute_formation_offsets(
	formation_id: String,
	count: int,
	facing_dir: Vector3 = Vector3.FORWARD
) -> Array[Vector3]:
	var offsets: Array[Vector3] = []
	if count <= 0:
		return offsets
	if count == 1:
		offsets.append(Vector3.ZERO)
		return offsets

	var fwd := Vector3(facing_dir.x, 0.0, facing_dir.z)
	if fwd.length_squared() < 0.001:
		fwd = Vector3(0.0, 0.0, -1.0)
	fwd = fwd.normalized()
	var right := Vector3(-fwd.z, 0.0, fwd.x)

	var local_pts: Array[Vector2] = []
	match formation_id:
		"line":
			var spacing_l: float = 1.65
			for i in range(count):
				var x_l: float = (float(i) - float(count - 1) * 0.5) * spacing_l
				local_pts.append(Vector2(x_l, 0.0))
		"staggered":
			var cols_s: int = maxi(2, int(ceil(sqrt(float(count)) * 1.3)))
			for i in range(count):
				var row_s: int = i / cols_s
				var col_s: int = i % cols_s
				var stagger_x: float = 1.15 if (row_s % 2 == 1) else 0.0
				var x_s: float = (float(col_s) - float(cols_s - 1) * 0.5) * 2.35 + stagger_x
				var z_s: float = -float(row_s) * 2.25
				local_pts.append(Vector2(x_s, z_s))
		"phalanx":
			var cols_p: int = maxi(2, int(ceil(sqrt(float(count)) * 1.2)))
			for i in range(count):
				var row_p: int = i / cols_p
				var col_p: int = i % cols_p
				var x_p: float = (float(col_p) - float(cols_p - 1) * 0.5) * 1.25
				var z_p: float = -float(row_p) * 1.25
				local_pts.append(Vector2(x_p, z_p))
		"wedge":
			local_pts.append(Vector2(0.0, 0.0))
			for i in range(1, count):
				var rank: int = int((i + 1) / 2)
				var side: float = -1.0 if (i % 2 == 1) else 1.0
				local_pts.append(Vector2(side * float(rank) * 1.45, -float(rank) * 1.55))
		"column":
			# Fila indiana estreita com 2 colunas compactas para vaus, pontes e gargalos
			var cols_c: int = 2 if count > 4 else 1
			for i in range(count):
				var row_c: int = i / cols_c
				var col_c: int = i % cols_c
				var x_c: float = (float(col_c) - float(cols_c - 1) * 0.5) * 1.2
				var z_c: float = -float(row_c) * 1.55
				local_pts.append(Vector2(x_c, z_c))
		_:
			var cols_b: int = maxi(1, int(ceil(sqrt(float(count)))))
			for i in range(count):
				var row_b: int = i / cols_b
				var col_b: int = i % cols_b
				var x_b: float = (float(col_b) - float(cols_b - 1) * 0.5) * 1.65
				var z_b: float = -float(row_b) * 1.65
				local_pts.append(Vector2(x_b, z_b))

	for pt in local_pts:
		offsets.append(right * pt.x + fwd * pt.y)
	return offsets
