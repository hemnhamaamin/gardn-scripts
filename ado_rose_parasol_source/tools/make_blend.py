#!/usr/bin/env python3
"""Builds the editable Blender source for ado_parasol_08 and preview renders.

Run inside Blender's Python (the standalone bpy wheel works):

    LD_LIBRARY_PATH=/tmp/stublibs python3 make_blend.py            # .blend only
    LD_LIBRARY_PATH=/tmp/stublibs python3 make_blend.py --render   # + previews

(/tmp/stublibs is only needed for the pip bpy wheel in this sandbox: a few
stub GL/X11 libraries so `import bpy` succeeds headless. Inside real
Blender, just run this in the Scripting workspace.)

Output:
  ../source/blender/ado_parasol_08.blend   (12 draw-part objects, packed
                                            diffuse/normal/specular maps)
  ../previews/preview_{front,back,threequarter,top}.png   (--render)

Model space matches the game file exactly: metres, +Z up the shaft,
origin at the grip centre, cat face toward +Y. UVs are flipped in V for
Blender's bottom-left image origin (game space has v=0 at the atlas top).
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

import bpy
from mathutils import Vector

import build_prop

SRC_TEX = os.path.join(HERE, "..", "source", "textures")
BLEND_OUT = os.path.join(HERE, "..", "source", "blender", "ado_parasol_08.blend")
PREVIEW_DIR = os.path.join(HERE, "..", "previews")


def build_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.unit_settings.system = 'METRIC'
    scene.unit_settings.length_unit = 'METERS'

    # ---- packed textures
    def load_image(fname, colorspace):
        img = bpy.data.images.load(os.path.join(SRC_TEX, fname))
        img.colorspace_settings.name = colorspace
        img.pack()
        return img

    diff = load_image("ado_parasol_08_diffuse.png", 'sRGB')
    norm = load_image("ado_parasol_08_normal.png", 'Non-Color')
    spec = load_image("ado_parasol_08_specular.png", 'Non-Color')

    # ---- approximation of the RDR2 `standard` shader material
    mat = bpy.data.materials.new("ado_parasol_08_standard")
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = nt.nodes["Principled BSDF"]
    bsdf.inputs["Metallic"].default_value = 0.0

    def tex_node(img, x, y):
        n = nt.nodes.new("ShaderNodeTexImage")
        n.image = img
        n.location = (x, y)
        return n

    tdiff = tex_node(diff, -700, 300)
    nt.links.new(tdiff.outputs["Color"], bsdf.inputs["Base Color"])
    tnorm = tex_node(norm, -700, 0)
    nmap = nt.nodes.new("ShaderNodeNormalMap")
    nmap.location = (-350, 0)
    nt.links.new(tnorm.outputs["Color"], nmap.inputs["Color"])
    nt.links.new(nmap.outputs["Normal"], bsdf.inputs["Normal"])
    tspec = tex_node(spec, -700, -300)
    try:
        sep = nt.nodes.new("ShaderNodeSeparateColor")
        sep.mode = 'RGB'
    except Exception:
        sep = nt.nodes.new("ShaderNodeSeparateRGB")
    sep.location = (-450, -300)
    in_name = "Color" if "Color" in sep.inputs else "Image"
    nt.links.new(tspec.outputs["Color"], sep.inputs[in_name])
    g_name = "Green" if "Green" in sep.outputs else "G"
    b_name = "Blue" if "Blue" in sep.outputs else "B"
    nt.links.new(sep.outputs[g_name], bsdf.inputs["Roughness"])   # G = roughness
    nt.links.new(sep.outputs[b_name], bsdf.inputs["Metallic"])    # B = metallic

    # ---- geometry: one object per draw part
    coll = bpy.data.collections.new("ado_parasol_08")
    scene.collection.children.link(coll)
    for pname, mesh in build_prop.build_parts():
        me = bpy.data.meshes.new(pname)
        me.from_pydata([tuple(v) for v in mesh.v], [], [tuple(f) for f in mesh.f])
        me.update()
        uv_layer = me.uv_layers.new(name="UVMap")
        uv_data = uv_layer.data
        for poly in me.polygons:
            for li in poly.loop_indices:
                vi = me.loops[li].vertex_index
                u, v = mesh.uv[vi]
                uv_data[li].uv = (u, 1.0 - v)  # Blender image origin is bottom-left
        try:
            me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))
        except Exception:
            pass
        me.materials.append(mat)
        ob = bpy.data.objects.new(pname, me)
        coll.objects.link(ob)
    return scene


def look_at(cam, target):
    direction = Vector(target) - cam.location
    cam.rotation_euler = direction.to_track_quat('-Z', 'Y').to_euler()


def render_previews(scene):
    os.makedirs(PREVIEW_DIR, exist_ok=True)
    scene.render.engine = 'CYCLES'
    scene.cycles.samples = 32
    scene.cycles.device = 'CPU'
    try:
        scene.cycles.use_denoising = True
    except Exception:
        pass
    scene.render.resolution_x = 900
    scene.render.resolution_y = 900
    scene.render.film_transparent = False

    world = bpy.data.worlds.new("PreviewWorld")
    scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes["Background"]
    bg.inputs[0].default_value = (0.10, 0.10, 0.12, 1.0)
    bg.inputs[1].default_value = 0.7

    sun_data = bpy.data.lights.new("Sun", 'SUN')
    sun_data.energy = 3.0
    sun = bpy.data.objects.new("Sun", sun_data)
    scene.collection.objects.link(sun)
    sun.location = (2.0, 2.5, 3.0)
    look_at(sun, (0, 0, -0.1))

    cam_data = bpy.data.cameras.new("PreviewCam")
    cam_data.type = 'ORTHO'
    cam = bpy.data.objects.new("PreviewCam", cam_data)
    scene.collection.objects.link(cam)
    scene.camera = cam

    views = [
        ("front", (0.0, 2.6, -0.05), (0.0, 0.0, -0.05), 1.8),          # cat-face side (+Y)
        ("back", (0.0, -2.6, -0.05), (0.0, 0.0, -0.05), 1.8),
        ("threequarter", (1.7, 1.9, 0.55), (0.0, 0.0, -0.08), 1.9),
        ("top", (0.0, 0.6, 2.6), (0.0, 0.0, 0.25), 1.05),
    ]
    for vname, loc, target, scale in views:
        cam.location = loc
        look_at(cam, target)
        cam_data.ortho_scale = scale
        path = os.path.join(PREVIEW_DIR, f"preview_{vname}.png")
        scene.render.filepath = path
        bpy.ops.render.render(write_still=True)
        print("rendered", path)


def main():
    scene = build_scene()
    os.makedirs(os.path.dirname(BLEND_OUT), exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=BLEND_OUT)
    print("saved", BLEND_OUT)
    if "--render" in sys.argv:
        render_previews(scene)


if __name__ == "__main__":
    main()
