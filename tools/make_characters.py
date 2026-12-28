"""Builds the realistic people the game uses, from MakeHuman (MPFB) assets. All source assets are CC0.

Needs Blender 4.2+ with the MPFB extension and these MakeHuman asset packs in its user data:
makehuman_system_assets, bodyparts05 (beards), suits02 (robe, hood, tunic).

    blender -b -P tools/make_characters.py -- godot/assets/characters_real [name ...]

Each <name>.glb replaces assets/characters/<name>.fbx (see Rig.resolve). Clothing meshes are named for Rig.dress_real:
cloth_robe (main garment), cloth_mantle (open outer coat), cloth_veil (head covering).
"""
import bpy, bmesh, sys, os
import numpy as np
import addon_utils

args = sys.argv[sys.argv.index("--") + 1:]
OUT, ONLY = os.path.abspath(args[0]), args[1:]
addon_utils.enable("bl_ext.blender_org.mpfb", default_set=True)
from bl_ext.blender_org.mpfb.services.humanservice import HumanService
from bl_ext.blender_org.mpfb.services.targetservice import TargetService
from bl_ext.blender_org.mpfb.services.locationservice import LocationService

# ---- who is who. skin: (texture, tint). robe: "long" | "short" | "hide_short" | "hide_long"
OLIVE, BRONZE, DEEP, FAIR = (0.52, 0.39, 0.29), (0.42, 0.29, 0.20), (0.45, 0.32, 0.24), (0.66, 0.53, 0.43)
BLACK, BROWN, GREY, WHITE = (0.12, 0.09, 0.07), (0.22, 0.13, 0.07), (0.45, 0.43, 0.40), (0.85, 0.83, 0.80)
MAN = dict(gender=1.0, age=0.5, muscle=0.75, weight=0.55, height=0.6, hair="short04", beard=None, mantle=None, veil=None)
WOMAN = dict(gender=0.0, age=0.5, muscle=0.45, weight=0.45, height=0.45, hair="long01", beard=None, mantle=None, veil=None)

PEOPLE = {
    "adam":    dict(MAN, muscle=0.8, beard="grinsegold_beard_sigmund_wip", skin=("young_caucasian_male", OLIVE), hair_col=BLACK, robe="hide_short"),
    "eve":     dict(WOMAN, skin=("young_caucasian_female", OLIVE), hair_col=BROWN, robe="hide_long"),
    "cain":    dict(MAN, muscle=0.75, skin=("young_caucasian_male", BRONZE), hair_col=BLACK, beard="grinsegold_beard_sigmund_wip", robe="short", colour=(0.46, 0.30, 0.18)),
    "abel":    dict(MAN, age=0.55, beard="grinsegold_beard_sigmund_wip", skin=("young_caucasian_male", OLIVE), hair="short04", hair_col=BROWN, robe="long", colour=(0.78, 0.70, 0.52)),
    "youth":   dict(MAN, age=0.45, weight=0.45, skin=("young_caucasian_male", OLIVE), hair="short04", hair_col=BLACK, robe="long", colour=(0.80, 0.72, 0.56), mantle=(0.45, 0.22, 0.16)),
    "isaac":   dict(MAN, age=0.38, height=0.4, skin=("young_caucasian_male", OLIVE), hair="short01", hair_col=BROWN, robe="short", colour=(0.62, 0.50, 0.34)),
    "builder": dict(MAN, muscle=0.8, weight=0.55, skin=("young_african_male", (0.85, 0.78, 0.72)), hair="short01", hair_col=BLACK, beard="grinsegold_beard_sigmund_wip", robe="short", colour=(0.50, 0.24, 0.14)),
    "nimrod":  dict(MAN, age=0.6, muscle=0.85, height=0.75, skin=("middleage_caucasian_male", BRONZE), hair="long01", hair_col=BLACK, beard="grinsegold_beard_sigmund_wip", robe="long", colour=(0.38, 0.08, 0.07), mantle=(0.55, 0.40, 0.10)),
    "elder":   dict(MAN, age=0.85, muscle=0.45, skin=("old_caucasian_male", OLIVE), hair="short04", hair_col=WHITE, beard="grinsegold_beard_sigmund_wip", robe="long", colour=(0.70, 0.64, 0.52), mantle=(0.24, 0.20, 0.30)),
    "moses":   dict(MAN, age=0.7, height=0.7, skin=("middleage_caucasian_male", BRONZE), hair="long01", hair_col=GREY, beard="grinsegold_beard_sigmund_wip", robe="long", colour=(0.55, 0.17, 0.12), mantle=(0.80, 0.72, 0.56)),
    "jacob":   dict(MAN, age=0.52, skin=("young_caucasian_male", OLIVE), hair="short04", hair_col=BROWN, beard="grinsegold_beard_sigmund_wip", robe="long", colour=(0.34, 0.40, 0.52), mantle=(0.24, 0.23, 0.28)),
    "judah":   dict(MAN, age=0.58, muscle=0.82, skin=("middleage_caucasian_male", OLIVE), hair="short04", hair_col=BLACK, beard="grinsegold_beard_sigmund_wip", robe="long", colour=(0.60, 0.33, 0.20), mantle=(0.30, 0.24, 0.17)),
    "israelite": dict(MAN, skin=("young_caucasian_male", BRONZE), hair="short04", hair_col=BLACK, beard="grinsegold_beard_sigmund_wip", robe="long", colour=(0.76, 0.66, 0.44), mantle=(0.40, 0.27, 0.15)),
    "kate":    dict(WOMAN, skin=("young_caucasian_female", OLIVE), hair_col=BLACK, robe="long", colour=(0.55, 0.20, 0.18), veil=(0.82, 0.74, 0.60)),
    "louise":  dict(WOMAN, age=0.55, skin=("young_caucasian_female2", FAIR), hair="braid01", hair_col=BROWN, robe="long", colour=(0.20, 0.30, 0.50), mantle=(0.60, 0.48, 0.28)),
    "jody":    dict(WOMAN, age=0.42, skin=("young_african_female", (0.95, 0.90, 0.85)), hair="long01", hair_col=BLACK, robe="long", colour=(0.62, 0.42, 0.14)),
    "suzie":   dict(WOMAN, age=0.45, skin=("young_caucasian_female", BRONZE), hair="braid01", hair_col=BLACK, robe="long", colour=(0.30, 0.38, 0.22)),
    "martha":  dict(WOMAN, age=0.78, weight=0.55, skin=("old_caucasian_female", OLIVE), hair="long01", hair_col=GREY, robe="long", colour=(0.34, 0.28, 0.36), veil=(0.66, 0.62, 0.55)),
}


def data(*p):
    f = os.path.join(LocationService.get_user_data(), *p)
    assert os.path.exists(f), f
    return f


def painted(name, lo, hi, coarse, size=512, weave=False):
    """A cloth or hide texture painted here: mottled, optionally with a woven grain."""
    rng = np.random.default_rng(3)

    def noise(n):
        r = size // n
        a = np.repeat(np.repeat(rng.random((n, n)), r, 0), r, 1)
        for ax in (0, 1):
            a = sum(np.roll(a, k, ax) for k in range(-r // 2, r // 2 + 1)) / (2 * (r // 2) + 1)
        return a

    t = noise(8) * coarse + noise(32) * 0.3 + noise(256) * (0.7 - coarse)
    if weave:
        line = np.arange(size) % 4 < 2
        t += 0.12 * (line[None, :] ^ line[:, None])
    t = (t - t.min()) / (t.max() - t.min())
    rgb = np.array(lo) + t[..., None] * (np.array(hi) - np.array(lo))
    img = bpy.data.images.new(name, size, size, alpha=True)
    img.pixels = np.dstack([rgb, np.ones((size, size))]).astype(np.float32).ravel()
    img.pack()
    return img


def cloth_material(name, img, colour):
    """Texture times a flat colour: the glTF base colour factor, which the game can replace to re-dye the garment."""
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = nt.nodes["Principled BSDF"]
    bsdf.inputs["Roughness"].default_value = 0.95
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = img
    mix = nt.nodes.new("ShaderNodeMix")
    mix.data_type, mix.blend_type = "RGBA", "MULTIPLY"
    mix.inputs[0].default_value = 1.0
    nt.links.new(tex.outputs[0], mix.inputs[6])
    mix.inputs[7].default_value = (*(c ** 2.2 for c in colour), 1.0)
    nt.links.new(mix.outputs[2], bsdf.inputs["Base Color"])
    mat.use_backface_culling = False
    return mat


def tint(obj, rgb):
    """Multiply an existing base colour texture (skin, hair)."""
    for slot in obj.material_slots:
        nt = slot.material.node_tree
        bsdf = next((n for n in nt.nodes if n.type == "BSDF_PRINCIPLED"), None)
        if bsdf is None or not bsdf.inputs["Base Color"].is_linked:
            continue
        src = bsdf.inputs["Base Color"].links[0].from_socket
        mix = nt.nodes.new("ShaderNodeMix")
        mix.data_type, mix.blend_type = "RGBA", "MULTIPLY"
        mix.inputs[0].default_value = 1.0
        nt.links.new(src, mix.inputs[6])
        mix.inputs[7].default_value = (*rgb, 1.0)
        nt.links.new(mix.outputs[2], bsdf.inputs["Base Color"])


def coat_from(robe, height, material):
    """An open outer coat: the robe's own sides and back, lifted a little off it (keeps the skin weights)."""
    coat = robe.copy()
    coat.data = robe.data.copy()
    coat.name = "cloth_mantle"
    bpy.context.scene.collection.objects.link(coat)
    bm = bmesh.new()
    bm.from_mesh(coat.data)
    bm.normal_update()

    def keep(f):
        c = f.calc_center_median()
        open_front = c.y < 0 and abs(c.x) < 0.075
        return not open_front and abs(c.x) < 0.24 and height * 0.2 < c.z < height * 0.86

    bmesh.ops.delete(bm, geom=[f for f in bm.faces if not keep(f)], context="FACES")
    for v in bm.verts:
        v.co += v.normal * 0.024
    bm.to_mesh(coat.data)
    bm.free()
    coat.data.materials.clear()
    coat.data.materials.append(material)


def build(name, p):
    bpy.ops.wm.read_homefile(use_empty=True)
    m = TargetService.get_default_macro_info_dict()
    m.update(gender=p["gender"], age=p["age"], muscle=p["muscle"], weight=p["weight"], height=p["height"], proportions=0.75)
    m["race"] = {"asian": 0.2, "caucasian": 0.45, "african": 0.35}
    body = HumanService.create_human(macro_detail_dict=m)
    rig = HumanService.add_builtin_rig(body, "mixamo")

    def add(kind, folder, asset, ext=".mhclo"):
        return HumanService.add_mhclo_asset(data(folder, asset, asset + ext), body, asset_type=kind,
                                            subdiv_levels=0, material_type="GAMEENGINE")

    female = p["gender"] < 0.5
    proxy_name = "female1605" if female else "male1591"
    proxy = add("Proxymeshes", "proxymeshes", proxy_name, ".proxy")      # a light body: crowds draw hundreds of these
    HumanService.set_character_skin(data("skins", p["skin"][0], p["skin"][0] + ".mhmat"), body, bodyproxy=proxy, skin_type="GAMEENGINE")
    add("Eyes", "eyes", "low-poly")
    brows = add("Eyebrows", "eyebrows", "eyebrow001")
    add("Eyelashes", "eyelashes", "eyelashes01")
    hair = add("Hair", "hair", p["hair"])
    beard = add("Clothes", "clothes", p["beard"]) if p["beard"] else None

    short = p["robe"] in ("short", "hide_short")
    asset = "rehmanpolanski_viking_tunic" if short else "donitz_monk_robe"
    robe = add("Clothes", "clothes", asset)
    robe.name = "cloth_robe"
    if p["robe"].startswith("hide"):
        img, colour = painted("hide", (0.24, 0.15, 0.08), (0.56, 0.38, 0.22), 0.55), (1.0, 1.0, 1.0)
    else:
        img, colour = painted("linen", (0.72, 0.72, 0.72), (1.0, 1.0, 1.0), 0.2, weave=True), p["colour"]
    robe.data.materials.clear()
    robe.data.materials.append(cloth_material("robe", img, colour))

    veil = None
    if p["veil"]:
        veil = add("Clothes", "clothes", "donitz_monk_robe_hood")
        veil.name = "cloth_veil"
        veil.data.materials.clear()
        veil.data.materials.append(cloth_material("veil", painted("veil_linen", (0.72, 0.72, 0.72), (1.0, 1.0, 1.0), 0.2, weave=True), p["veil"]))

    tint(proxy, p["skin"][1])
    for slot in proxy.material_slots:      # skin, not plastic
        slot.material.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.82
    for o in (hair, brows, beard):
        if o is not None:
            tint(o, p["hair_col"] if max(p["hair_col"]) < 0.6 else tuple(c * 1.6 for c in p["hair_col"]))

    # Bake the body shape, really delete what the masks only hide (skin under the clothes), and drop the helper body.
    for o in [o for o in bpy.data.objects if o.type == "MESH" and o != body]:
        bpy.context.view_layer.objects.active = o
        if o.data.shape_keys:
            bpy.ops.object.shape_key_remove(all=True, apply_mix=True)
        for mod in [x for x in o.modifiers if x.type == "MASK"]:
            bpy.ops.object.modifier_apply(modifier=mod.name)
    bpy.data.objects.remove(body, do_unlink=True)

    if p["mantle"]:
        height = max(v.co.z for v in proxy.data.vertices)
        coat_from(robe, height, cloth_material("mantle", painted("mantle_linen", (0.66, 0.66, 0.66), (1.0, 1.0, 1.0), 0.2, weave=True), p["mantle"]))

    # Hair and robes are far denser than the game needs: thin them (skin weights survive).
    for o in [o for o in bpy.data.objects if o.type == "MESH" and o != proxy]:
        budget = 9000 if o == hair else (6000 if o in (robe, beard) else 2000)
        count = sum(len(f.vertices) - 2 for f in o.data.polygons)
        if count > budget:
            bpy.context.view_layer.objects.active = o
            mod = o.modifiers.new("thin", "DECIMATE")
            mod.ratio = budget / count
            bpy.ops.object.modifier_move_to_index(modifier=mod.name, index=0)
            bpy.ops.object.modifier_apply(modifier=mod.name)

    for img in bpy.data.images:
        limit = 1024 if "diffuse" in img.name.lower() and "eye" not in img.name.lower() else 512
        if img.size[0] > limit:
            img.scale(limit, limit)
            img.pack()

    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, name + ".glb"), export_format="GLB", export_apply=False,
                              export_animations=False, export_image_format="AUTO")
    tris = sum(len(f.vertices) - 2 for o in bpy.data.objects if o.type == "MESH" for f in o.data.polygons)
    print("BUILT", name, "tris", tris, "MB", round(os.path.getsize(os.path.join(OUT, name + ".glb")) / 1e6, 1))


os.makedirs(OUT, exist_ok=True)
for who, spec in PEOPLE.items():
    if not ONLY or who in ONLY:
        build(who, spec)
