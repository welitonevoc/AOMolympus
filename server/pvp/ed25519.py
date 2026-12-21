"""Minimal RFC 8032 Ed25519 implementation with zero external dependencies."""
import hashlib
import secrets

_Q = 2**255 - 19
_L = 2**252 + 27742317777372353535851937790883648493


def _inv(z):
    return pow(z, _Q - 2, _Q)


_D = (-121665 * _inv(121666)) % _Q
_I = pow(2, (_Q - 1) // 4, _Q)


def _xrecover(y):
    xx = (y * y - 1) * _inv(_D * y * y + 1) % _Q
    x = pow(xx, (_Q + 3) // 8, _Q)
    if (x * x - xx) % _Q != 0:
        x = (x * _I) % _Q
    if x % 2 != 0:
        x = _Q - x
    return x


_BY = (4 * _inv(5)) % _Q
_BX = _xrecover(_BY)
_B = (_BX % _Q, _BY % _Q, 1, (_BX * _BY) % _Q)
_IDENT = (0, 1, 1, 0)


def _edwards_add(p, q):
    x1, y1, z1, t1 = p
    x2, y2, z2, t2 = q
    a = ((y1 - x1) * (y2 - x2)) % _Q
    b = ((y1 + x1) * (y2 + x2)) % _Q
    c = (2 * _D * t1 * t2) % _Q
    d = (2 * z1 * z2) % _Q
    e = (b - a) % _Q
    f = (d - c) % _Q
    g = (d + c) % _Q
    h = (b + a) % _Q
    return ((e * f) % _Q, (g * h) % _Q, (f * g) % _Q, (e * h) % _Q)


def _scalarmult(p, e):
    res = _IDENT
    addend = p
    while e > 0:
        if e & 1:
            res = _edwards_add(res, addend)
        addend = _edwards_add(addend, addend)
        e >>= 1
    return res


def _encode_point(p):
    x, y, z, _ = p
    zi = _inv(z)
    x = (x * zi) % _Q
    y = (y * zi) % _Q
    s = bytearray(y.to_bytes(32, "little"))
    s[31] |= (x & 1) << 7
    return bytes(s)


def _decode_point(s):
    if len(s) != 32:
        raise ValueError("invalid point length")
    y = int.from_bytes(s, "little") & ((1 << 255) - 1)
    if y >= _Q:
        raise ValueError("y out of range")
    sign_bit = s[31] >> 7
    x = _xrecover(y)
    if x == 0 and sign_bit == 1:
        raise ValueError("invalid x")
    if (x & 1) != sign_bit:
        x = _Q - x
    p = (x, y, 1, (x * y) % _Q)
    if ((_Q - x * x + y * y - 1 - _D * x * x * y * y) % _Q) != 0:
        raise ValueError("point not on curve")
    return p


def _clamp_scalar(digest):
    a = bytearray(digest[:32])
    a[0] &= 248
    a[31] &= 127
    a[31] |= 64
    return int.from_bytes(a, "little")


def _hint(data):
    return int.from_bytes(hashlib.sha512(data).digest(), "little")


def generate_keypair():
    seed = secrets.token_bytes(32)
    h = hashlib.sha512(seed).digest()
    a = _clamp_scalar(h)
    pub = _encode_point(_scalarmult(_B, a))
    return seed.hex(), pub.hex()


def public_key_from_seed(seed_hex):
    h = hashlib.sha512(bytes.fromhex(seed_hex)).digest()
    a = _clamp_scalar(h)
    return _encode_point(_scalarmult(_B, a)).hex()


def sign(seed_hex, message):
    if isinstance(message, str):
        message = message.encode("utf-8")
    seed = bytes.fromhex(seed_hex)
    if len(seed) != 32:
        raise ValueError("seed must be 32 bytes")
    h = hashlib.sha512(seed).digest()
    a = _clamp_scalar(h)
    prefix = h[32:]
    pub = _encode_point(_scalarmult(_B, a))
    r = _hint(prefix + message) % _L
    r_enc = _encode_point(_scalarmult(_B, r))
    k = _hint(r_enc + pub + message) % _L
    s = (r + k * a) % _L
    return (r_enc + s.to_bytes(32, "little")).hex()


def verify(pubkey_hex, message, sig_hex):
    try:
        if isinstance(message, str):
            message = message.encode("utf-8")
        pub = bytes.fromhex(pubkey_hex)
        sig = bytes.fromhex(sig_hex)
        if len(pub) != 32 or len(sig) != 64:
            return False
        a_pt = _decode_point(pub)
        r_bytes = sig[:32]
        r_pt = _decode_point(r_bytes)
        s = int.from_bytes(sig[32:], "little")
        if s >= _L:
            return False
        k = _hint(r_bytes + pub + message) % _L
        lhs = _encode_point(_scalarmult(_B, s))
        rhs = _encode_point(_edwards_add(r_pt, _scalarmult(a_pt, k)))
        return lhs == rhs
    except (ValueError, TypeError):
        return False
