"""Gera os 6 modelos add-on de carteira aberta (.zft + .ztyp) para o VISE (mods/stream/addon/).

Cada marca (menos Redwood, que ja e a carteira aberta original do jogo) recebe uma copia da
`prop_am_cigarette_packet_open_01a.#ft` com apenas os 6 TextureReference (pal, ab, nm, pal, ma, s4)
apontando para as texturas originais daquela marca, e um `.ztyp` de 1 arquetipo (fragmento,
assetType=1) clonado de `am_ld_ped.#typ`. Nenhum arquivo do jogo vai para o repositorio: o script
gera tudo localmente a partir dos arquivos extraidos da copia do proprio jogador.

Uso:
    python -I gerar_carteiras.py --donor <pasta com ._ft e ._typ> --out <pasta mods/stream/addon>
"""
from __future__ import annotations

import argparse
import pathlib
import struct
import sys

# --- Hashes (JOAAT32 e MurmurHash3_x64_128 low64, case-insensitive ASCII) ---

def joaat(text: str) -> int:
    h = 0
    for c in text.lower().encode("ascii"):
        h = (h + c) & 0xFFFFFFFF
        h = (h + (h << 10)) & 0xFFFFFFFF
        h ^= h >> 6
    h = (h + (h << 3)) & 0xFFFFFFFF
    h ^= h >> 11
    return (h + (h << 15)) & 0xFFFFFFFF


def meta_hash(text: str) -> int:
    h = 0
    for c in text.encode("ascii"):
        h = (h + c) & 0xFFFFFFFF
        h = (h + (h << 10)) & 0xFFFFFFFF
        h ^= h >> 6
    h = (h + (h << 3)) & 0xFFFFFFFF
    h ^= h >> 11
    return (h + (h << 15)) & 0xFFFFFFFF


def _rotl64(x: int, r: int) -> int:
    return ((x << r) | (x >> (64 - r))) & 0xFFFFFFFFFFFFFFFF


def _fmix64(k: int) -> int:
    k ^= k >> 33
    k = (k * 0xFF51AFD7ED558CCD) & 0xFFFFFFFFFFFFFFFF
    k ^= k >> 33
    k = (k * 0xC4CEB9FE1A85EC53) & 0xFFFFFFFFFFFFFFFF
    k ^= k >> 33
    return k


def mm3_64(text: str) -> int:
    data = text.lower().encode("ascii")
    n = len(data)
    c1 = 0x87C37B91114253D5
    c2 = 0x4CF5AD432745937F
    h1 = 0
    h2 = 0
    nblocks = n // 16
    for i in range(nblocks):
        k1, k2 = struct.unpack_from("<QQ", data, i * 16)
        k1 = (k1 * c1) & 0xFFFFFFFFFFFFFFFF
        k1 = _rotl64(k1, 31)
        k1 = (k1 * c2) & 0xFFFFFFFFFFFFFFFF
        h1 ^= k1
        h1 = _rotl64(h1, 27)
        h1 = (h1 + h2) & 0xFFFFFFFFFFFFFFFF
        h1 = (h1 * 5 + 0x52DCE729) & 0xFFFFFFFFFFFFFFFF

        k2 = (k2 * c2) & 0xFFFFFFFFFFFFFFFF
        k2 = _rotl64(k2, 33)
        k2 = (k2 * c1) & 0xFFFFFFFFFFFFFFFF
        h2 ^= k2
        h2 = _rotl64(h2, 31)
        h2 = (h2 + h1) & 0xFFFFFFFFFFFFFFFF
        h2 = (h2 * 5 + 0x38495AB5) & 0xFFFFFFFFFFFFFFFF

    tail = data[nblocks * 16 :]
    k1 = 0
    k2 = 0
    rem = len(tail)
    if rem >= 15: k2 ^= tail[14] << 48
    if rem >= 14: k2 ^= tail[13] << 40
    if rem >= 13: k2 ^= tail[12] << 32
    if rem >= 12: k2 ^= tail[11] << 24
    if rem >= 11: k2 ^= tail[10] << 16
    if rem >= 10: k2 ^= tail[9] << 8
    if rem >= 9:
        k2 ^= tail[8]
        k2 = (k2 * c2) & 0xFFFFFFFFFFFFFFFF
        k2 = _rotl64(k2, 33)
        k2 = (k2 * c1) & 0xFFFFFFFFFFFFFFFF
        h2 ^= k2
    if rem >= 8: k1 ^= tail[7] << 56
    if rem >= 7: k1 ^= tail[6] << 48
    if rem >= 6: k1 ^= tail[5] << 40
    if rem >= 5: k1 ^= tail[4] << 32
    if rem >= 4: k1 ^= tail[3] << 24
    if rem >= 3: k1 ^= tail[2] << 16
    if rem >= 2: k1 ^= tail[1] << 8
    if rem >= 1:
        k1 ^= tail[0]
        k1 = (k1 * c1) & 0xFFFFFFFFFFFFFFFF
        k1 = _rotl64(k1, 31)
        k1 = (k1 * c2) & 0xFFFFFFFFFFFFFFFF
        h1 ^= k1

    h1 ^= n
    h2 ^= n
    h1 = (h1 + h2) & 0xFFFFFFFFFFFFFFFF
    h2 = (h2 + h1) & 0xFFFFFFFFFFFFFFFF
    h1 = _fmix64(h1)
    h2 = _fmix64(h2)
    h1 = (h1 + h2) & 0xFFFFFFFFFFFFFFFF
    return h1


# --- RSC8 writer (loose uncompressed resource for VISE mods/stream/addon/) ---

RSC8_MAGIC = 0x38435352
PAGE_SIZE = 0x10000
SYSTEM_SIZE_MASK = 0x7FFFFFF0
GRAPHICS_SIZE_MASK = 0xFFFFFFF0


def rsc8_pad(section: bytes, size_mask: int) -> bytes:
    alignment = PAGE_SIZE if len(section) > PAGE_SIZE else 16
    size = len(section) + (-len(section) % alignment)
    if size > size_mask:
        raise ValueError(f"section too large ({size:#x} > {size_mask:#x})")
    return bytes(section) + bytes(size - len(section))


def rsc8_pack(system: bytes, graphics: bytes, sys_flags: int, gfx_flags: int) -> bytes:
    sys_p = rsc8_pad(system, SYSTEM_SIZE_MASK)
    gfx_p = rsc8_pad(graphics, GRAPHICS_SIZE_MASK)
    version = 0x1F00 | ((sys_flags & 0xF) << 4) | (gfx_flags & 0xF)
    sf = (sys_flags & 0x8000000F) | len(sys_p)
    gf = (gfx_flags & 0xF) | len(gfx_p)
    return struct.pack("<4I", RSC8_MAGIC, version, sf, gf) + sys_p + gfx_p


# --- Donor constants (GTA VI 1.0.2.1, verified from levels.rpf) ---

DONOR_MODEL = "prop_am_cigarette_packet_open_01a"
FT_SYS_FLAGS = 0x00002696
FT_GFX_FLAGS = 0x0000B602
FT_SYS_SIZE = FT_SYS_FLAGS & 0x7FFFFFF0  # 0x2690 = 9872
FT_GFX_SIZE = FT_GFX_FLAGS & 0xFFFFFFF0  # 0xB600 = 46592

TYP_SYS_FLAGS = 0x00041DE0
TYP_GFX_FLAGS = 0x00000003

# 6 TextureReference records inside prop_am_cigarette_packet_open_01a.#ft system part:
# (slot_name, nh_off, key_off, stock_nh, stock_key)
# Note: pal (0x2528 & 0x2588) is an embedded 69x1 RGBA8 palette at gfx+0xB400 (8 variants x 8 cols + 5 pad).
# Col 0 = outer tint, col 1 = inner gold foil/filters (255,222,120), col 2 = white paper (255,255,255).
FT_PAL_GFX_OFF = 0xB400
FT_SLOTS = (
    ("pal",  0x2528, 0x2538, 0x294BB11B, 0x0799548F65C3A713),
    ("ab",   0x2548, 0x2558, 0x743B1B21, 0x9D1E3A291B5DEB33),
    ("tint", 0x2568, 0x2578, 0xB2307B84, 0x59932052CC65CBEE),
    ("pal",  0x2588, 0x2598, 0x294BB11B, 0x0799548F65C3A713),
    ("ma",   0x25A8, 0x25B8, 0xD41ECA9B, 0x3450B4C4EF5F8723),
    ("nm",   0x25C8, 0x25D8, 0xF3638A24, 0x2705F7211EFB04DC),
)

# Stock brand textures verified against GTA VI 1.0.2.1 ttdb_props_*.ttpf pools.
# Sphynx 01c (cyan blue / BR Derby) and 01d (peach orange / BR Free) use their own pre-colored _ab sheets
# (also used on prop_am_display_tobacco_02a), so all 6 brands work cleanly with neutral white col-0 palette
# in both stock GTA VI and custom texture packs without inheriting Redwood's gold/red embedded palette.
BRANDS: dict[str, dict[str, tuple[int, int]]] = {
    "cig_open_cardiaque": {
        "ab":   (0xCFFD3CEF, 0x989518C53D65B964), # prop_am_cigarettes_cardiaque_01a_ab
        "tint": (0x1F3AC51D, 0xBCB67201D9FED3AF),
        "ma":   (0x2D746190, 0xEC50E19DE69AD7E7), # prop_am_cigarettes_cardiaque_01a_ma
        "nm":   (0x8900994B, 0x7FB8BCEF56D87767), # prop_am_cigarettes_cardiaque_01a_nm
    },
    "cig_open_sphynx_c": {
        "ab":   (0x309C5EBB, 0x85C442F45FB7CBBB), # prop_am_cigarettes_sphynx_01c_ab (blue / BR Derby)
        "tint": (0xF71BCBDB, 0x3B945B04B5C0F989),
        "ma":   (0x08D86F54, 0xCE0D93C68AB0EBF1), # prop_am_cigarettes_sphynx_01a_ma
        "nm":   (0xE37CA341, 0x1CFD7A392CEFEB08), # prop_am_cigarettes_sphynx_01a_nm
    },
    "cig_open_sphynx_d": {
        "ab":   (0x9ADB2875, 0x7B67964FFE455093), # prop_am_cigarettes_sphynx_01d_ab (orange / BR Free)
        "tint": (0xF71BCBDB, 0x3B945B04B5C0F989),
        "ma":   (0x08D86F54, 0xCE0D93C68AB0EBF1), # prop_am_cigarettes_sphynx_01a_ma
        "nm":   (0xE37CA341, 0x1CFD7A392CEFEB08), # prop_am_cigarettes_sphynx_01a_nm
    },
    "cig_open_sphynx_a": {
        "ab":   (0xD54A0B50, 0x7BE04CE8327514F1), # prop_am_cigarettes_sphynx_01a_ab (white / BR Bill)
        "tint": (0xF71BCBDB, 0x3B945B04B5C0F989),
        "ma":   (0x08D86F54, 0xCE0D93C68AB0EBF1), # prop_am_cigarettes_sphynx_01a_ma
        "nm":   (0xE37CA341, 0x1CFD7A392CEFEB08), # prop_am_cigarettes_sphynx_01a_nm
    },
    "cig_open_no13": {
        "ab":   (0x79A4A978, 0x71372BEB2B555D26), # prop_am_cigarettes_no_13_01a_ab (BR Gift)
        "tint": (0x8F9848BA, 0xC34628E33FA55272),
        "ma":   (0xA2A5EED5, 0xD3FEBF7470054476), # prop_am_cigarettes_no_13_01a_ma
        "nm":   (0x9FAFF6DE, 0xE3A5FAB40CF8EF78), # prop_am_cigarettes_no_13_01a_nm
    },
    "cig_open_debonaire": {
        "ab":   (0x1509878E, 0x3E21747328C2110A), # prop_am_cigarettes_debonaire_01a_ab (BR Classic)
        "tint": (0xAF284930, 0xA410498E86582FE0),
        "ma":   (0x9F4CA975, 0xB743A38439F653E3), # prop_am_cigarettes_debonaire_01a_ma
        "nm":   (0xAB71BEA3, 0xBF650EAB570D8D77), # prop_am_cigarettes_debonaire_01a_nm
    },
}


# --- Fragment .zft patcher ---

def build_zft(donor_ft: bytes, model_name: str, textures: dict[str, tuple[int, int]], col0_rgba: tuple[int, int, int, int] = (255, 255, 255, 255)) -> bytes:
    if len(donor_ft) != FT_SYS_SIZE + FT_GFX_SIZE:
        raise ValueError(
            f"donor .#ft size {len(donor_ft)} != expected {FT_SYS_SIZE + FT_GFX_SIZE}"
        )
    sys_buf = bytearray(donor_ft[:FT_SYS_SIZE])
    gfx_buf = bytearray(donor_ft[FT_SYS_SIZE:])
    # Give each add-on its own unique embedded palette name and patch col 0 of all 8 tint rows in gfx+0xB400
    # so it keeps col 1 (gold inner foil/filters) & col 2 (white paper) without inheriting Redwood's gold/red tint.
    pal_name = f"{model_name}_pal"
    pal_pair = (joaat(pal_name), mm3_64(pal_name))
    for row in range(8):
        off = FT_PAL_GFX_OFF + row * 32
        gfx_buf[off : off + 4] = bytes(col0_rgba)
    for slot, nh_off, key_off, old_nh, old_key in FT_SLOTS:
        got_nh = struct.unpack_from("<I", sys_buf, nh_off)[0]
        got_key = struct.unpack_from("<Q", sys_buf, key_off)[0]
        if got_nh != old_nh or got_key != old_key:
            raise ValueError(
                f"unexpected donor slot {slot} at {nh_off:#x}/{key_off:#x}: "
                f"got ({got_nh:#x}, {got_key:#x}), expected ({old_nh:#x}, {old_key:#x})"
            )
        new_nh, new_key = pal_pair if slot == "pal" else textures[slot]
        struct.pack_into("<I", sys_buf, nh_off, new_nh)
        struct.pack_into("<Q", sys_buf, key_off, new_key)
    return rsc8_pack(bytes(sys_buf), bytes(gfx_buf), FT_SYS_FLAGS, FT_GFX_FLAGS)


# --- Fragment .ztyp patcher (CBaseArchetypeDef assetType=1) ---

META_BASE = 0x50000000
GTA6_TAG = b"0DRP\x7a\x00\x00\x00"
BLOCK_MASK = (1 << 20) - 1
OFFSET_MASK = (1 << 36) - 1
POINTER_BLOCK_TYPE = 7


def build_ztyp(donor_typ: bytes, new_model: str) -> bytes:
    if donor_typ[0x10:0x18] != GTA6_TAG:
        raise ValueError("donor .#typ is not a GTA VI meta resource (missing 0DRP tag)")
    s = bytearray(donor_typ)

    def u16(o: int) -> int: return struct.unpack_from("<H", s, o)[0]
    def u32(o: int) -> int: return struct.unpack_from("<I", s, o)[0]
    def u64(o: int) -> int: return struct.unpack_from("<Q", s, o)[0]

    root_block = u64(0x20) & BLOCK_MASK
    n_structs, n_blocks = u16(0x48), u16(0x4C)
    structs: dict[int, tuple[int, dict[int, int]]] = {}
    sp = u64(0x28) - META_BASE
    for i in range(n_structs):
        a = sp + i * 32
        ep, count = u64(a + 0x10) - META_BASE, u16(a + 0x1E)
        fields: dict[int, int] = {}
        for e in range(count):
            q = ep + e * 16
            name = u32(q)
            if name != 0x100:
                fields[name] = struct.unpack_from("<i", s, q + 4)[0]
        structs[u32(a)] = (u32(a + 0x18), fields)

    bp = u64(0x38) - META_BASE
    blocks = []
    for i in range(n_blocks):
        a = bp + i * 16
        blocks.append((u32(a), u32(a + 4), u64(a + 8) - META_BASE))

    def where(packed: int, size: int = 1) -> int:
        block, offset = packed & BLOCK_MASK, (packed >> 20) & OFFSET_MASK
        _, length, at = blocks[block - 1]
        if offset + size > length or at + offset + size > len(s):
            raise ValueError(f"packed pointer {packed:#x} out of range")
        return at + offset

    def field_off(struct_name: str, field_name: str) -> int:
        return structs[meta_hash(struct_name)][1][meta_hash(field_name)]

    if blocks[root_block - 1][0] != meta_hash("CMapTypes"):
        raise ValueError("root block is not CMapTypes")
    f_arch = field_off("CMapTypes", "archetypes")
    arr = where(u64(0x20), f_arch + 16) + f_arch
    items_ptr, count = u64(arr), u16(arr + 8)
    items = where(items_ptr, count * 8)
    if blocks[(items_ptr & BLOCK_MASK) - 1][0] != POINTER_BLOCK_TYPE:
        raise ValueError("archetypes list is not a pointer block")

    old32, old64 = joaat(DONOR_MODEL), mm3_64(DONOR_MODEL)
    new32, new64 = joaat(new_model), mm3_64(new_model)
    f_name = field_off("CBaseArchetypeDef", "name")
    f_asset = field_off("CBaseArchetypeDef", "assetName")
    f_guid = field_off("CBaseArchetypeDef", "guid")
    f_id = field_off("CBaseArchetypeDef", "id")

    found_p = None
    for k in range(count):
        p = u64(items + k * 8)
        if u32(where(p) + f_name) == old32:
            found_p = p
            break
    if found_p is None:
        raise ValueError(f"{DONOR_MODEL} not found among {count} archetypes")

    # Single-archetype list (same convention as VISE map_types.make())
    struct.pack_into("<Q", s, items, found_p)
    struct.pack_into("<HH", s, arr + 8, 1, 1)

    at = where(found_p, 184)
    # Fragment (assetType=1) CBaseArchetypeDef hash fields:
    # +0x08 (u64) & +0x28 (u64): mm3_64(model)
    # +0x20 (u64): 0 for fragments
    if u64(at + 0x20) != 0:
        raise ValueError(f"expected fragment +0x20 == 0, got {u64(at + 0x20):#x}")
    for off64 in (0x08, 0x28):
        if u64(at + off64) != old64:
            raise ValueError(f"expected {old64:#x} at +{off64:#x}, got {u64(at + off64):#x}")
        struct.pack_into("<Q", s, at + off64, new64)

    # +0x74, +0x78 (name), +0x80 (physicsDictionary), +0x88 (assetName): joaat(model)
    for off32 in (0x74, f_name, 0x80, f_asset):
        if u32(at + off32) != old32:
            raise ValueError(f"expected {old32:#x} at +{off32:#x}, got {u32(at + off32):#x}")
        struct.pack_into("<I", s, at + off32, new32)

    guid = mm3_64("vise-addon:" + new_model)
    struct.pack_into("<Q", s, at + f_guid, guid)
    struct.pack_into("<Q", s, at + f_id, guid)

    return rsc8_pack(bytes(s), b"", TYP_SYS_FLAGS, TYP_GFX_FLAGS)


def find_donor_file(donor_dir: pathlib.Path, stem: str, suffixes: tuple[str, ...]) -> pathlib.Path:
    for suf in suffixes:
        cand = donor_dir / f"{stem}{suf}"
        if cand.is_file():
            return cand
    raise FileNotFoundError(f"could not find {stem} with any of {suffixes} in {donor_dir}")


def main() -> int:
    ap = argparse.ArgumentParser(description="Gera os 6 add-ons de carteira aberta (.zft + .ztyp) para o VISE.")
    ap.add_argument("--donor", required=True, help="Pasta com prop_am_cigarette_packet_open_01a._ft e am_ld_ped._typ")
    ap.add_argument("--out", required=True, help="Pasta de saida (ex: <jogo>/mods/stream/addon)")
    args = ap.parse_args()

    donor_dir = pathlib.Path(args.donor)
    out_dir = pathlib.Path(args.out)
    out_dir.mkdir(parents=True, exist_ok=True)

    ft_path = find_donor_file(donor_dir, DONOR_MODEL, ("._ft", ".#ft", ".yft"))
    typ_path = find_donor_file(donor_dir, "am_ld_ped", ("._typ", ".#typ", ".ytyp"))
    donor_ft = ft_path.read_bytes()
    donor_typ = typ_path.read_bytes()

    for name, textures in BRANDS.items():
        zft = build_zft(donor_ft, name, textures)
        ztyp = build_ztyp(donor_typ, name)
        (out_dir / f"{name}.zft").write_bytes(zft)
        (out_dir / f"{name}.ztyp").write_bytes(ztyp)
        print(f"OK {name:20s} mm3_64=0x{mm3_64(name):016X} joaat=0x{joaat(name):08X}  zft={len(zft)}B  ztyp={len(ztyp)}B")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
