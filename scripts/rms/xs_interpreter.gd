class_name XsInterpreter
extends RefCounted
## Interpretador leve de XS (Age of Mythology Random Map Script) em GDScript 2.0.
## Suporta:
## - Tipos: int, float, bool, string, void, const
## - Controle de fluxo: if / else if / else, for, while, break, return
## - Operadores: +, -, *, /, %, ==, !=, <, <=, >, >=, &&, ||, !, ++, --, +=, -=
## - Chamadas nativas delegadas para um objeto `host` (RmsRuntime).

enum TokType {
	EOF, IDENT, INT, FLOAT, STRING,
	LPAREN, RPAREN, LBRACE, RBRACE, COMMA, SEMI,
	ASSIGN, PLUS_ASSIGN, MINUS_ASSIGN, PLUS_PLUS, MINUS_MINUS,
	PLUS, MINUS, STAR, SLASH, PERCENT,
	EQ, NEQ, LT, LTE, GT, GTE, AND, OR, BANG
}

class Token:
	var type: int
	var value: Variant
	var line: int
	func _init(p_type: int, p_val: Variant, p_line: int) -> void:
		type = p_type
		value = p_val
		line = p_line

var _tokens: Array[Token] = []
var _pos: int = 0
var _host: Object = null
var _scopes: Array[Dictionary] = []
var _constants: Dictionary = {}
var _break_flag: bool = false
var _return_flag: bool = false
var _return_val: Variant = null

func execute_file(path: String, host: Object, constants: Dictionary = {}) -> bool:
	if not FileAccess.file_exists(path):
		push_error("[XsInterpreter] Arquivo não encontrado: %s" % path)
		return false
	var src := FileAccess.get_file_as_string(path)
	return execute_source(src, host, constants)

func execute_source(src: String, host: Object, constants: Dictionary = {}) -> bool:
	_host = host
	_constants = constants.duplicate()
	_scopes.clear()
	_scopes.append({})
	_break_flag = false
	_return_flag = false
	_return_val = null
	_tokens = _tokenize(src)
	_pos = 0

	# Encontra `void main(void)` ou `void main()` e executa o bloco
	while _peek().type != TokType.EOF:
		if _peek().type == TokType.IDENT and String(_peek().value) == "void":
			_advance()
			if _peek().type == TokType.IDENT and String(_peek().value) == "main":
				_advance()
				_expect(TokType.LPAREN)
				if _peek().type == TokType.IDENT and String(_peek().value) == "void":
					_advance()
				_expect(TokType.RPAREN)
				_exec_block()
				return true
		else:
			_advance()
	push_error("[XsInterpreter] Função main() não encontrada.")
	return false

# ── Lexer ────────────────────────────────────────────────────────────────────

func _tokenize(src: String) -> Array[Token]:
	var out: Array[Token] = []
	var i := 0
	var n := src.length()
	var line := 1
	while i < n:
		var ch: String = String(src[i])
		if ch == "\n":
			line += 1
			i += 1
		elif ch in [" ", "\t", "\r"]:
			i += 1
		elif ch == "/" and i + 1 < n and src[i + 1] == "/":
			i += 2
			while i < n and src[i] != "\n":
				i += 1
		elif ch == "/" and i + 1 < n and src[i + 1] == "*":
			i += 2
			while i + 1 < n and not (src[i] == "*" and src[i + 1] == "/"):
				if src[i] == "\n":
					line += 1
				i += 1
			i += 2
		elif ch == "\"":
			i += 1
			var s := ""
			while i < n and src[i] != "\"":
				if src[i] == "\\" and i + 1 < n:
					i += 1
				s += src[i]
				i += 1
			i += 1
			out.append(Token.new(TokType.STRING, s, line))
		elif _is_digit(ch) or (ch == "." and i + 1 < n and _is_digit(src[i + 1])):
			var num_str := ""
			var is_float := false
			while i < n and (_is_digit(src[i]) or src[i] == "."):
				if src[i] == ".":
					is_float = true
				num_str += src[i]
				i += 1
			if is_float:
				out.append(Token.new(TokType.FLOAT, float(num_str), line))
			else:
				out.append(Token.new(TokType.INT, int(num_str), line))
		elif _is_alpha(ch):
			var id := ""
			while i < n and (_is_alpha(src[i]) or _is_digit(src[i])):
				id += src[i]
				i += 1
			out.append(Token.new(TokType.IDENT, id, line))
		else:
			var two := src.substr(i, 2) if i + 1 < n else ""
			if two == "==": out.append(Token.new(TokType.EQ, two, line)); i += 2
			elif two == "!=": out.append(Token.new(TokType.NEQ, two, line)); i += 2
			elif two == "<=": out.append(Token.new(TokType.LTE, two, line)); i += 2
			elif two == ">=": out.append(Token.new(TokType.GTE, two, line)); i += 2
			elif two == "&&": out.append(Token.new(TokType.AND, two, line)); i += 2
			elif two == "||": out.append(Token.new(TokType.OR, two, line)); i += 2
			elif two == "++": out.append(Token.new(TokType.PLUS_PLUS, two, line)); i += 2
			elif two == "--": out.append(Token.new(TokType.MINUS_MINUS, two, line)); i += 2
			elif two == "+=": out.append(Token.new(TokType.PLUS_ASSIGN, two, line)); i += 2
			elif two == "-=": out.append(Token.new(TokType.MINUS_ASSIGN, two, line)); i += 2
			else:
				match ch:
					"(": out.append(Token.new(TokType.LPAREN, ch, line))
					")": out.append(Token.new(TokType.RPAREN, ch, line))
					"{": out.append(Token.new(TokType.LBRACE, ch, line))
					"}": out.append(Token.new(TokType.RBRACE, ch, line))
					",": out.append(Token.new(TokType.COMMA, ch, line))
					";": out.append(Token.new(TokType.SEMI, ch, line))
					"=": out.append(Token.new(TokType.ASSIGN, ch, line))
					"+": out.append(Token.new(TokType.PLUS, ch, line))
					"-": out.append(Token.new(TokType.MINUS, ch, line))
					"*": out.append(Token.new(TokType.STAR, ch, line))
					"/": out.append(Token.new(TokType.SLASH, ch, line))
					"%": out.append(Token.new(TokType.PERCENT, ch, line))
					"<": out.append(Token.new(TokType.LT, ch, line))
					">": out.append(Token.new(TokType.GT, ch, line))
					"!": out.append(Token.new(TokType.BANG, ch, line))
				i += 1
	out.append(Token.new(TokType.EOF, "", line))
	return out

func _is_digit(c: String) -> bool:
	return c >= "0" and c <= "9"

func _is_alpha(c: String) -> bool:
	return (c >= "a" and c <= "z") or (c >= "A" and c <= "Z") or c == "_"

func _peek(offset: int = 0) -> Token:
	var idx := _pos + offset
	if idx >= _tokens.size():
		return _tokens[_tokens.size() - 1]
	return _tokens[idx]

func _advance() -> Token:
	var t := _peek()
	if _pos < _tokens.size() - 1:
		_pos += 1
	return t

func _expect(t_type: int) -> Token:
	var t := _peek()
	if t.type != t_type:
		push_warning("[XsInterpreter] Linha %d: esperado token %d, encontrado %s" % [t.line, t_type, str(t.value)])
	else:
		_advance()
	return t

# ── Escopos ──────────────────────────────────────────────────────────────────

func _push_scope() -> void:
	_scopes.append({})

func _pop_scope() -> void:
	if _scopes.size() > 1:
		_scopes.pop_back()

func _declare_var(vname: String, val: Variant) -> void:
	_scopes[_scopes.size() - 1][vname] = val

func _set_var(vname: String, val: Variant) -> void:
	for i in range(_scopes.size() - 1, -1, -1):
		if _scopes[i].has(vname):
			_scopes[i][vname] = val
			return
	_scopes[_scopes.size() - 1][vname] = val

func _get_var(vname: String) -> Variant:
	if _constants.has(vname):
		return _constants[vname]
	for i in range(_scopes.size() - 1, -1, -1):
		if _scopes[i].has(vname):
			return _scopes[i][vname]
	return 0

# ── Executor de Statements ───────────────────────────────────────────────────

func _exec_block() -> void:
	_expect(TokType.LBRACE)
	_push_scope()
	while _peek().type != TokType.RBRACE and _peek().type != TokType.EOF:
		if _break_flag or _return_flag:
			_skip_until_rbrace()
			break
		_exec_stmt()
	_pop_scope()
	if _peek().type == TokType.RBRACE:
		_advance()

func _skip_until_rbrace() -> void:
	var depth := 1
	while _peek().type != TokType.EOF and depth > 0:
		var t := _peek()
		if t.type == TokType.LBRACE:
			depth += 1
			_advance()
		elif t.type == TokType.RBRACE:
			depth -= 1
			if depth == 0:
				return
			_advance()
		else:
			_advance()

func _exec_stmt() -> void:
	var t := _peek()
	if t.type == TokType.SEMI:
		_advance()
		return
	if t.type == TokType.LBRACE:
		_exec_block()
		return
	if t.type == TokType.IDENT:
		var kw := String(t.value)
		if kw == "const":
			_advance()
			_exec_var_decl()
			return
		if kw in ["int", "float", "bool", "string"]:
			_exec_var_decl()
			return
		if kw == "if":
			_exec_if()
			return
		if kw == "for":
			_exec_for()
			return
		if kw == "while":
			_exec_while()
			return
		if kw == "break":
			_advance()
			if _peek().type == TokType.SEMI:
				_advance()
			_break_flag = true
			return
		if kw == "return":
			_advance()
			if _peek().type != TokType.SEMI:
				_return_val = _eval_expr()
			if _peek().type == TokType.SEMI:
				_advance()
			_return_flag = true
			return
	_eval_expr()
	if _peek().type == TokType.SEMI:
		_advance()

func _exec_var_decl() -> void:
	var typ := String(_advance().value)
	var vname := String(_expect(TokType.IDENT).value)
	var val: Variant = 0
	match typ:
		"float": val = 0.0
		"bool": val = false
		"string": val = ""
	if _peek().type == TokType.ASSIGN:
		_advance()
		val = _eval_expr()
		match typ:
			"int": val = int(val)
			"float": val = float(val)
			"bool": val = _to_bool(val)
			"string": val = str(val)
	if _peek().type == TokType.SEMI:
		_advance()
	_declare_var(vname, val)

func _exec_if() -> void:
	_advance() # if
	_expect(TokType.LPAREN)
	var cond := _to_bool(_eval_expr())
	_expect(TokType.RPAREN)
	if cond:
		_exec_stmt()
		while _peek().type == TokType.IDENT and String(_peek().value) == "else":
			_advance()
			_skip_stmt()
	else:
		_skip_stmt()
		if _peek().type == TokType.IDENT and String(_peek().value) == "else":
			_advance()
			_exec_stmt()

func _skip_stmt() -> void:
	if _peek().type == TokType.LBRACE:
		_advance()
		_skip_until_rbrace()
		if _peek().type == TokType.RBRACE:
			_advance()
		return
	if _peek().type == TokType.IDENT and String(_peek().value) == "if":
		_advance()
		_skip_parens()
		_skip_stmt()
		if _peek().type == TokType.IDENT and String(_peek().value) == "else":
			_advance()
			_skip_stmt()
		return
	if _peek().type == TokType.IDENT and String(_peek().value) in ["for", "while"]:
		_advance()
		_skip_parens()
		_skip_stmt()
		return
	while _peek().type != TokType.SEMI and _peek().type != TokType.EOF:
		_advance()
	if _peek().type == TokType.SEMI:
		_advance()

func _skip_parens() -> void:
	if _peek().type != TokType.LPAREN:
		return
	_advance()
	var depth := 1
	while _peek().type != TokType.EOF and depth > 0:
		if _peek().type == TokType.LPAREN: depth += 1
		elif _peek().type == TokType.RPAREN: depth -= 1
		_advance()

func _exec_for() -> void:
	_advance() # for
	_expect(TokType.LPAREN)
	_push_scope()
	var loop_var: String = ""
	if _peek().type != TokType.SEMI:
		if _peek().type == TokType.IDENT and String(_peek().value) in ["int", "float", "bool", "string"]:
			if _pos + 1 < _tokens.size() and _tokens[_pos + 1].type == TokType.IDENT:
				loop_var = String(_tokens[_pos + 1].value)
			_exec_var_decl()
		else:
			if _peek().type == TokType.IDENT:
				loop_var = String(_peek().value)
			_eval_expr()
			if _peek().type == TokType.SEMI:
				_advance()
	else:
		_advance()

	var cond_pos := _pos
	var xs_shorthand := _peek().type in [TokType.LT, TokType.LTE, TokType.GT, TokType.GTE, TokType.EQ, TokType.NEQ]
	var xs_op := _peek().type if xs_shorthand else TokType.EOF
	var cond_ok := true
	if xs_shorthand:
		cond_ok = _eval_xs_for_cond(loop_var)
	elif _peek().type != TokType.SEMI:
		cond_ok = _to_bool(_eval_expr())

	var has_step := false
	var step_pos := _pos
	if _peek().type == TokType.SEMI:
		_advance()
		has_step = true
		step_pos = _pos

	# Avança até RPAREN para achar o início do corpo
	var depth := 1
	while _peek().type != TokType.EOF and depth > 0:
		if _peek().type == TokType.LPAREN: depth += 1
		elif _peek().type == TokType.RPAREN:
			depth -= 1
			if depth == 0:
				_advance()
				break
		_advance()
	var body_pos := _pos

	var guard := 0
	while cond_ok and guard < 10000:
		guard += 1
		_pos = body_pos
		_exec_stmt()
		if _break_flag:
			_break_flag = false
			break
		if _return_flag:
			break
		if has_step:
			_pos = step_pos
			if _peek().type != TokType.RPAREN:
				_eval_expr()
		elif xs_shorthand and loop_var != "":
			var cur: Variant = _get_var(loop_var)
			if xs_op == TokType.GT or xs_op == TokType.GTE:
				_set_var(loop_var, cur - 1)
			else:
				_set_var(loop_var, cur + 1)
		_pos = cond_pos
		cond_ok = true
		if xs_shorthand:
			cond_ok = _eval_xs_for_cond(loop_var)
		elif _peek().type != TokType.SEMI:
			cond_ok = _to_bool(_eval_expr())

	_pos = body_pos
	_skip_stmt()
	_pop_scope()

func _eval_xs_for_cond(loop_var: String) -> bool:
	var op := _peek().type
	_advance()
	var rhs: Variant = _eval_expr()
	var lhs: Variant = _get_var(loop_var)
	match op:
		TokType.LT: return float(lhs) < float(rhs)
		TokType.LTE: return float(lhs) <= float(rhs)
		TokType.GT: return float(lhs) > float(rhs)
		TokType.GTE: return float(lhs) >= float(rhs)
		TokType.EQ: return lhs == rhs
		TokType.NEQ: return lhs != rhs
	return false

func _exec_while() -> void:
	_advance() # while
	_expect(TokType.LPAREN)
	var cond_pos := _pos
	var cond_ok := _to_bool(_eval_expr())
	_expect(TokType.RPAREN)
	var body_pos := _pos
	var guard := 0
	while cond_ok and guard < 10000:
		guard += 1
		_pos = body_pos
		_exec_stmt()
		if _break_flag:
			_break_flag = false
			break
		if _return_flag:
			break
		_pos = cond_pos
		cond_ok = _to_bool(_eval_expr())
	_pos = body_pos
	_skip_stmt()

# ── Avaliador de Expressões ──────────────────────────────────────────────────

func _eval_expr() -> Variant:
	return _eval_assign()

func _eval_assign() -> Variant:
	if _peek().type == TokType.IDENT and _peek(1).type in [TokType.ASSIGN, TokType.PLUS_ASSIGN, TokType.MINUS_ASSIGN]:
		var vname := String(_advance().value)
		var op := _advance().type
		var rhs: Variant = _eval_assign()
		var cur: Variant = _get_var(vname)
		var res: Variant = rhs
		if op == TokType.PLUS_ASSIGN:
			if cur is String or rhs is String:
				res = str(cur) + str(rhs)
			else:
				res = _to_num(cur) + _to_num(rhs)
		elif op == TokType.MINUS_ASSIGN:
			res = _to_num(cur) - _to_num(rhs)
		_set_var(vname, res)
		return res
	return _eval_or()

func _eval_or() -> Variant:
	var left: Variant = _eval_and()
	while _peek().type == TokType.OR:
		_advance()
		var right: Variant = _eval_and()
		left = _to_bool(left) or _to_bool(right)
	return left

func _eval_and() -> Variant:
	var left: Variant = _eval_eq()
	while _peek().type == TokType.AND:
		_advance()
		var right: Variant = _eval_eq()
		left = _to_bool(left) and _to_bool(right)
	return left

func _eval_eq() -> Variant:
	var left: Variant = _eval_rel()
	while _peek().type in [TokType.EQ, TokType.NEQ]:
		var op := _advance().type
		var right: Variant = _eval_rel()
		if op == TokType.EQ:
			left = (left == right)
		else:
			left = (left != right)
	return left

func _eval_rel() -> Variant:
	var left: Variant = _eval_add()
	while _peek().type in [TokType.LT, TokType.LTE, TokType.GT, TokType.GTE]:
		var op := _advance().type
		var right: Variant = _eval_add()
		var lf: float = _to_num(left)
		var rf: float = _to_num(right)
		match op:
			TokType.LT: left = (lf < rf)
			TokType.LTE: left = (lf <= rf)
			TokType.GT: left = (lf > rf)
			TokType.GTE: left = (lf >= rf)
	return left

func _eval_add() -> Variant:
	var left: Variant = _eval_mul()
	while _peek().type in [TokType.PLUS, TokType.MINUS]:
		var op := _advance().type
		var right: Variant = _eval_mul()
		if op == TokType.PLUS:
			if left is String or right is String:
				left = str(left) + str(right)
			elif left is int and right is int:
				left = int(left) + int(right)
			else:
				left = _to_num(left) + _to_num(right)
		else:
			if left is int and right is int:
				left = int(left) - int(right)
			else:
				left = _to_num(left) - _to_num(right)
	return left

func _eval_mul() -> Variant:
	var left: Variant = _eval_unary()
	while _peek().type in [TokType.STAR, TokType.SLASH, TokType.PERCENT]:
		var op := _advance().type
		var right: Variant = _eval_unary()
		match op:
			TokType.STAR:
				left = (int(left) * int(right)) if (left is int and right is int) else (_to_num(left) * _to_num(right))
			TokType.SLASH:
				var rf: float = _to_num(right)
				if rf == 0.0:
					left = 0
				elif left is int and right is int:
					left = int(left) / int(right)
				else:
					left = _to_num(left) / rf
			TokType.PERCENT:
				var ri: int = int(_to_num(right))
				left = int(_to_num(left)) % ri if ri != 0 else 0
	return left

func _eval_unary() -> Variant:
	if _peek().type == TokType.MINUS:
		_advance()
		var v: Variant = _eval_unary()
		return -int(v) if v is int else -_to_num(v)
	if _peek().type == TokType.BANG:
		_advance()
		return not _to_bool(_eval_unary())
	if _peek().type == TokType.PLUS_PLUS and _peek(1).type == TokType.IDENT:
		_advance()
		var id_p := String(_advance().value)
		var nv: Variant = _to_num(_get_var(id_p)) + 1
		_set_var(id_p, nv)
		return nv
	if _peek().type == TokType.MINUS_MINUS and _peek(1).type == TokType.IDENT:
		_advance()
		var id_m := String(_advance().value)
		var nv2: Variant = _to_num(_get_var(id_m)) - 1
		_set_var(id_m, nv2)
		return nv2
	return _eval_primary()

func _eval_primary() -> Variant:
	var t := _peek()
	if t.type == TokType.INT or t.type == TokType.FLOAT or t.type == TokType.STRING:
		_advance()
		return t.value
	if t.type == TokType.LPAREN:
		_advance()
		var val: Variant = _eval_expr()
		_expect(TokType.RPAREN)
		return val
	if t.type == TokType.IDENT:
		var id := String(_advance().value)
		if id == "true": return true
		if id == "false": return false
		if _peek().type == TokType.LPAREN:
			_advance()
			var args: Array = []
			if _peek().type != TokType.RPAREN:
				args.append(_eval_expr())
				while _peek().type == TokType.COMMA:
					_advance()
					args.append(_eval_expr())
			_expect(TokType.RPAREN)
			return _call_builtin_or_host(id, args)
		if _peek().type == TokType.PLUS_PLUS:
			_advance()
			var cur: Variant = _get_var(id)
			_set_var(id, cur + 1)
			return cur
		if _peek().type == TokType.MINUS_MINUS:
			_advance()
			var cur: Variant = _get_var(id)
			_set_var(id, cur - 1)
			return cur
		return _get_var(id)
	_advance()
	return 0

func _call_builtin_or_host(fn_name: String, args: Array) -> Variant:
	if fn_name == "sqrt" and args.size() >= 1:
		return sqrt(_to_num(args[0]))
	if fn_name == "PlayerNameString" or fn_name == "PlayerIDNameString":
		return "Player %s" % (str(args[0]) if args.size() >= 1 else "1")
	if _host != null and _host.has_method(fn_name):
		return _host.callv(fn_name, args)
	return 0


func _to_num(v: Variant) -> float:
	if v == null:
		return 0.0
	if v is bool:
		return 1.0 if v else 0.0
	if v is int or v is float:
		return float(v)
	if v is String:
		return float(v) if v.is_valid_float() else 0.0
	return 0.0

func _to_bool(v: Variant) -> bool:
	if v == null:
		return false
	if v is bool:
		return v
	if v is int or v is float:
		return v != 0
	if v is String:
		return not v.is_empty()
	return true
