class_name AomScxLoader
extends RefCounted
## Loader nativo de cenários originais do Age of Mythology (.scx / .scn, formato l33t/zlib).
## Permite carregar diretamente cenários de fundo do menu, tutoriais, campanhas e cenários externos
## sem conversão prévia para JSON.


static func load_scenario(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_warning("AomScxLoader: arquivo não encontrado: %s" % path)
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var packed: PackedByteArray = file.get_buffer(file.get_length())
	return parse_bytes(packed, path)


static func parse_bytes(packed: PackedByteArray, source_label: String = "") -> Dictionary:
	if packed.size() < 8:
		return {}
	if packed[0] != 0x6C or packed[1] != 0x33 or packed[2] != 0x33 or packed[3] != 0x74: # "l33t"
		push_warning("AomScxLoader: cabeçalho l33t inválido em %s" % source_label)
		return {}
	var expected_size: int = packed.decode_u32(4)
	if expected_size <= 0 or expected_size > 128 * 1024 * 1024:
		return {}
	var compressed: PackedByteArray = packed.slice(8)
	var data: PackedByteArray = compressed.decompress(expected_size, FileAccess.COMPRESSION_DEFLATE)
	if data.size() != expected_size:
		push_warning("AomScxLoader: falha ao descomprimir %s (%d/%d bytes)" % [source_label, data.size(), expected_size])
		return {}

	var names: Array[String] = _read_proto_table(data)
	if names.is_empty():
		return {}
	var objects: Array[Dictionary] = _read_objects(data, names)
	var terrain: Dictionary = _read_terrain(data)
	var cameras: Array = _read_camera_cuts(data)

	var summary: Dictionary = {}
	for obj: Dictionary in objects:
		var t: String = String(obj.get("type", ""))
		summary[t] = int(summary.get(t, 0)) + 1

	return {
		"source": source_label,
		"object_count": objects.size(),
		"objects": objects,
		"camera_cuts": cameras,
		"object_summary": summary,
		"terrain": terrain,
	}


static func _find_bytes(haystack: PackedByteArray, needle: PackedByteArray, start: int = 0) -> int:
	var hlen: int = haystack.size()
	var nlen: int = needle.size()
	if nlen == 0 or start + nlen > hlen:
		return -1
	var first: int = needle[0]
	var limit: int = hlen - nlen + 1
	var i: int = maxi(0, start)
	while i < limit:
		if haystack[i] == first:
			var matched: bool = true
			for j: int in range(1, nlen):
				if haystack[i + j] != needle[j]:
					matched = false
					break
			if matched:
				return i
		i += 1
	return -1


static func _ascii_clean(bytes: PackedByteArray) -> String:
	var s: String = ""
	for b: int in bytes:
		if b == 0:
			break
		if b >= 32 and b < 127:
			s += char(b)
	return s


static func _read_proto_table(data: PackedByteArray) -> Array[String]:
	var names: Array[String] = []
	var hawk: PackedByteArray = "Hawk".to_ascii_buffer()
	hawk.append(0)
	var hawk_pos: int = _find_bytes(data, hawk, 0)
	if hawk_pos < 8:
		return names
	var pos: int = hawk_pos - 4
	var count: int = data.decode_u32(pos - 4)
	if count <= 0 or count > 8192:
		return names
	for _i: int in range(count):
		if pos + 4 > data.size():
			break
		var ln: int = data.decode_u32(pos)
		if ln <= 0 or ln >= 1024 or pos + 4 + ln > data.size():
			return []
		pos += 4
		var raw_str: PackedByteArray = data.slice(pos, pos + ln)
		while not raw_str.is_empty() and raw_str[raw_str.size() - 1] == 0:
			raw_str.resize(raw_str.size() - 1)
		names.append(_ascii_clean(raw_str))
		pos += ln
	return names


static func _read_objects(data: PackedByteArray, names: Array[String]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var z1_marker := PackedByteArray([0, 0, 0, 0x5A, 0x31]) # "\0\0\0Z1"
	var z1_pos: int = _find_bytes(data, z1_marker, 0)
	if z1_pos < 0 or z1_pos + 13 > data.size():
		return out
	var pos: int = z1_pos + 9
	var count: int = data.decode_u32(pos)
	if count < 0 or count > 50000:
		return out
	var enp_marker := PackedByteArray([0x45, 0x4E, 0x50]) # "ENP" (The Titans .scx)
	var enh_marker := PackedByteArray([0x45, 0x4E, 0x48]) # "ENH" (AoM base .scn / .aomscn)
	var marker: PackedByteArray = enp_marker
	var shift: int = 0
	if _find_bytes(data, enp_marker, pos) < 0 and _find_bytes(data, enh_marker, pos) >= 0:
		marker = enh_marker
		shift = -8
	for _i: int in range(count):
		var found: int = _find_bytes(data, marker, pos)
		if found < 0 or found + 3 + 93 + shift > data.size():
			break
		pos = found + 3
		var name_len_off: int = 89 + shift
		var name_start_off: int = 93 + shift
		var name_len: int = data.decode_u32(pos + name_len_off)
		if name_len <= 0 or name_len >= 1024 or pos + name_start_off + name_len + 16 > data.size():
			continue
		var tail: int = pos + name_start_off + name_len
		var type_id: int = data.decode_u32(tail)
		var px: float = data.decode_float(pos + 35 + shift)
		var py: float = data.decode_float(pos + 39 + shift)
		var pz: float = data.decode_float(pos + 43 + shift)
		var rot: Array[float] = []
		for r: int in range(9):
			rot.append(data.decode_float(pos + 47 + shift + r * 4))
		var sx: float = data.decode_float(tail + 4)
		var sy: float = data.decode_float(tail + 8)
		var sz: float = data.decode_float(tail + 12)
		var raw_name: PackedByteArray = data.slice(pos + name_start_off, tail)
		while not raw_name.is_empty() and raw_name[raw_name.size() - 1] == 0:
			raw_name.resize(raw_name.size() - 1)
		var obj_type: String = names[type_id] if (type_id >= 0 and type_id < names.size()) else ""
		out.append({
			"id": data.decode_s32(pos - 13) if pos >= 13 else 0,
			"player": data.decode_s32(pos + 11),
			"name": _ascii_clean(raw_name),
			"type_id": type_id,
			"type": obj_type,
			"position": [px, py, pz],
			"rotation": rot,
			"scale": [sx, sy, sz],
		})
	return out


static func _read_terrain(data: PackedByteArray) -> Dictionary:
	# Procura a assinatura exata do cabeçalho de terreno seguida por "TT" + u32(cells+4) + u32(cells)
	var tt_marker := PackedByteArray([0x54, 0x54]) # "TT"
	var search_from: int = 0
	var width: int = 0
	var height: int = 0
	var cell_size: float = 2.0
	var height_scale: float = 1.0
	var tt_pos: int = -1
	while true:
		var cand: int = _find_bytes(data, tt_marker, search_from)
		if cand < 0 or cand + 10 > data.size():
			break
		search_from = cand + 1
		var block_len: int = data.decode_u32(cand + 2)
		var count: int = data.decode_u32(cand + 6)
		if count > 64 and count <= 1048576 and block_len == count + 4:
			# Confirma width, height, cell_size, height_scale nos 16 bytes imediatamente anteriores
			if cand >= 16:
				var w: int = data.decode_u32(cand - 16)
				var h: int = data.decode_u32(cand - 12)
				var cs: float = data.decode_float(cand - 8)
				var hs: float = data.decode_float(cand - 4)
				if w > 0 and h > 0 and w * h == count and cs > 0.0 and cs <= 16.0:
					width = w
					height = h
					cell_size = cs
					height_scale = hs
					tt_pos = cand
					break
	if tt_pos < 0 or width <= 0 or height <= 0:
		return {}

	var cells: int = width * height
	var vertices: int = (width + 1) * (height + 1)
	var off: int = tt_pos + 10
	var groups: Array[int] = []
	for i: int in range(cells):
		groups.append(int(data[off + i]))
	off += cells

	var ts_pos: int = _find_bytes(data, PackedByteArray([0x54, 0x53]), off)
	var types: Array[int] = []
	if ts_pos >= 0 and ts_pos + 10 + cells <= data.size():
		off = ts_pos + 10
		for i: int in range(cells):
			types.append(int(data[off + i]))
		off += cells

	var wc_pos: int = _find_bytes(data, PackedByteArray([0x57, 0x43]), off)
	var water_colors: Array[int] = []
	if wc_pos >= 0 and wc_pos + 10 + vertices * 4 <= data.size():
		off = wc_pos + 10
		for i: int in range(vertices):
			water_colors.append(data.decode_u32(off + i * 4))
		off += vertices * 4

	var wt_pos: int = _find_bytes(data, PackedByteArray([0x57, 0x54]), off)
	var water_types: Array[int] = []
	if wt_pos >= 0 and wt_pos + 10 + cells <= data.size():
		off = wt_pos + 10
		for i: int in range(cells):
			water_types.append(int(data[off + i]))
		off += cells

	var elevations: Array[float] = []
	var water_heights: Array[float] = []
	if off + vertices * 8 <= data.size():
		for i: int in range(vertices):
			elevations.append(data.decode_float(off + i * 4))
		off += vertices * 4
		for i: int in range(vertices):
			water_heights.append(data.decode_float(off + i * 4))

	return {
		"width": width,
		"height": height,
		"cell_size": cell_size,
		"height_scale": height_scale,
		"groups": groups,
		"types": types,
		"water_types": water_types,
		"water_colors": water_colors,
		"elevations": elevations,
		"water_heights": water_heights,
	}


static func _read_camera_cuts(data: PackedByteArray) -> Array:
	var cameras: Array = []
	var needle := PackedByteArray([0x76, 0x00, 0x65, 0x00, 0x63, 0x00, 0x74, 0x00, 0x6F, 0x00, 0x72, 0x00, 0x28, 0x00]) # "vector(" UTF-16LE
	var pos: int = 0
	var data_size: int = data.size()
	while true:
		var found: int = _find_bytes(data, needle, pos)
		if found < 0:
			break
		pos = found + needle.size()
		# Le apenas pares UTF-16LE ASCII imprimiveis (32..126) ate terminador NUL (0x0000) ou byte nao-ASCII
		var end: int = mini(data_size, found + 512)
		var cursor: int = found
		var cut: Array = []
		while cursor + needle.size() <= end and cut.size() < 4:
			var v_start: int = _find_bytes(data, needle, cursor)
			if v_start < 0 or v_start >= end:
				break
			var c: int = v_start + needle.size()
			var inner: String = ""
			var closed: bool = false
			while c + 1 < end:
				var lo: int = data[c]
				var hi: int = data[c + 1]
				c += 2
				if hi != 0 or lo == 0:
					break
				if lo == 0x29: # ")"
					closed = true
					break
				if lo >= 32 and lo < 127:
					inner += char(lo)
				else:
					break
			if not closed:
				cursor = c
				continue
			var parts: PackedStringArray = inner.split(",")
			if parts.size() >= 3:
				cut.append([
					parts[0].strip_edges().to_float(),
					parts[1].strip_edges().to_float(),
					parts[2].strip_edges().to_float(),
				])
			cursor = c
		if cut.size() == 4:
			cameras.append(cut)
			pos = cursor
	return cameras
