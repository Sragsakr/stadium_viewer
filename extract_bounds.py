"""
extract_bounds.py
-----------------
بيقرأ GLB file ويطلع zone bounds جاهزة للـ Flutter JS code
مع tolerance تلقائي لكل dimension
"""

import json
import struct
import sys
import os

# ── Tolerance per axis ────────────────────────────────────────────────────────
# بيتضاف على الـ min/max عشان الـ tap detection يشتغل صح
# لو الـ mesh رفيع (زي الـ parking) بيضيف tolerance أكبر
DEFAULT_PAD = 0.15  # padding افتراضي لكل جانب
THIN_PAD = 0.20  # padding للـ meshes الرفيعة (أقل من 0.1 في أي dimension)


def compute_padding(size):
    """لو الـ mesh رفيع جداً — يعطي padding أكبر"""
    return THIN_PAD if size < 0.1 else DEFAULT_PAD


def extract_glb_bounds(glb_path):
    with open(glb_path, "rb") as f:
        magic = struct.unpack("<I", f.read(4))[0]
        version = struct.unpack("<I", f.read(4))[0]
        length = struct.unpack("<I", f.read(4))[0]

        if magic != 0x46546C67:
            print("❌ Not a valid GLB file!")
            return

        json_len = struct.unpack("<I", f.read(4))[0]
        json_type = struct.unpack("<I", f.read(4))[0]
        json_data = json.loads(f.read(json_len).decode("utf-8").rstrip())

    meshes = json_data.get("meshes", [])
    accessors = json_data.get("accessors", [])

    if not meshes:
        print("❌ No meshes found in GLB!")
        return

    print(f"✅ Found {len(meshes)} meshes\n")
    print("=" * 60)

    js_zones = []
    dart_zones = []
    unknown = []

    for mesh in meshes:
        name = mesh.get("name", "unknown")
        prims = mesh.get("primitives", [])
        if not prims:
            continue

        pos_idx = prims[0].get("attributes", {}).get("POSITION")
        if pos_idx is None:
            unknown.append(name)
            continue

        acc = accessors[pos_idx]
        mn = acc.get("min")
        mx = acc.get("max")

        if mn is None or mx is None:
            unknown.append(name)
            continue

        x_min, y_min, z_min = mn[0], mn[1], mn[2]
        x_max, y_max, z_max = mx[0], mx[1], mx[2]

        # ── حساب الـ size لكل dimension ──────────────────────────────────────
        x_size = x_max - x_min
        y_size = y_max - y_min
        z_size = z_max - z_min

        # ── إضافة tolerance مناسب ────────────────────────────────────────────
        px = compute_padding(x_size)
        py = compute_padding(y_size)
        pz = compute_padding(z_size)

        x_min_p = round(x_min - px, 3)
        x_max_p = round(x_max + px, 3)
        y_min_p = round(y_min - py, 3)
        y_max_p = round(y_max + py, 3)
        z_min_p = round(z_min - pz, 3)
        z_max_p = round(z_max + pz, 3)

        print(f"  mesh: {name}")
        print(
            f"    x: [{x_min:.3f}, {x_max:.3f}]  →  [{x_min_p}, {x_max_p}]  (pad: ±{px})"
        )
        print(
            f"    y: [{y_min:.3f}, {y_max:.3f}]  →  [{y_min_p}, {y_max_p}]  (pad: ±{py})"
        )
        print(
            f"    z: [{z_min:.3f}, {z_max:.3f}]  →  [{z_min_p}, {z_max_p}]  (pad: ±{pz})"
        )
        print()

        js_zones.append(
            f"  {{ name: '{name}',\n"
            f"    x:[{x_min_p}, {x_max_p}],\n"
            f"    y:[{y_min_p}, {y_max_p}],\n"
            f"    z:[{z_min_p}, {z_max_p}] }},"
        )

        dart_zones.append(
            f"  ZoneBounds(name: '{name}', "
            f"xMin: {x_min_p}, xMax: {x_max_p}, "
            f"yMin: {y_min_p}, yMax: {y_max_p}, "
            f"zMin: {z_min_p}, zMax: {z_max_p}),"
        )

    if unknown:
        print(f"⚠️  Meshes without bounds: {unknown}\n")

    output_js = "const zones = [\n" + "\n".join(js_zones) + "\n];"

    js_path = glb_path.replace(".glb", "_zones.js")
    with open(js_path, "w") as f:
        f.write(output_js)

    print("=" * 60)
    print(f"\n✅ JS zones saved to: {js_path}")
    print(f"   Tolerance applied: default=±{DEFAULT_PAD}, thin mesh=±{THIN_PAD}\n")
    print("── JS zones (copy into relatedJs) ──────────────────────────\n")
    print(output_js)
    print("\n── Dart zones (for reference) ──────────────────────────────\n")
    print("\n".join(dart_zones))


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python3 extract_bounds.py path/to/model.glb")
        print("Example: python3 extract_bounds.py assets/stadium.glb")
        sys.exit(1)

    path = sys.argv[1]
    if not os.path.exists(path):
        print(f"❌ File not found: {path}")
        sys.exit(1)

    extract_glb_bounds(path)
