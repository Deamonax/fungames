"""Generate editable Blender source and glTF props for Operation Overrun.
Run: blender -b -t 2 -P blender/generate_assets.py
Outputs are relative to the project, not the current directory.
"""
from pathlib import Path
import math
import bpy
from mathutils import Vector

PROJECT = Path(__file__).resolve().parents[1]
OUT = PROJECT / "assets" / "generated"
OUT.mkdir(parents=True, exist_ok=True)
SOURCE = PROJECT / "assets" / "blender_source"
SOURCE.mkdir(parents=True, exist_ok=True)
(SOURCE / ".gdignore").touch()

def clear():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)

def material(name, color, metallic=0.0, roughness=0.5):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.diffuse_color = (*color, 1)
    m.use_nodes = True
    p = m.node_tree.nodes.get("Principled BSDF")
    p.inputs["Base Color"].default_value = (*color,1)
    p.inputs["Metallic"].default_value = metallic
    p.inputs["Roughness"].default_value = roughness
    return m

olive = material("Desaturated sage",(.20,.34,.30))
armor = material("Ceramic armor",(.085,.15,.16),.15)
black = material("Graphite steel",(.035,.05,.06),.65,.32)
amber = material("Brass warning paint",(.80,.46,.12),.20)
skin = material("Face",(.55,.35,.23))
glass = material("Visor",(.09,.30,.34),.6,.18)
red = material("Hostile oxide",(.46,.13,.09))
metal = material("Machined alloy",(.26,.33,.36),.75,.28)

def box(name, loc, size, mat, bevel=.035):
    bpy.ops.mesh.primitive_cube_add(size=1,location=loc)
    ob=bpy.context.object
    ob.name=name
    ob.dimensions=size
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    ob.data.materials.append(mat)
    if bevel:
        mod=ob.modifiers.new("Machined edge","BEVEL")
        mod.width=bevel
        mod.segments=2
        norm=ob.modifiers.new("Weighted normals","WEIGHTED_NORMAL")
    return ob

def ellipsoid(name,loc,scale,mat):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=8,location=loc)
    ob=bpy.context.object
    ob.name=name
    ob.scale=scale
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    ob.data.materials.append(mat)
    for p in ob.data.polygons: p.use_smooth=True
    return ob

def cyl(name,loc,radius,depth,mat,axis="Z"):
    bpy.ops.mesh.primitive_cylinder_add(vertices=16,radius=radius,depth=depth,location=loc)
    ob=bpy.context.object
    ob.name=name
    if axis=="Y": ob.rotation_euler.x=math.pi/2
    if axis=="X": ob.rotation_euler.y=math.pi/2
    ob.data.materials.append(mat)
    return ob

def rifle(x=.13,y=.47,z=.98):
    box("Receiver",(x,y,z),(.15,.55,.16),black)
    box("Upper rail",(x,y+.07,z+.10),(.16,.3,.06),metal,.01)
    box("Stock",(x,y-.35,z),(.13,.21,.14),armor,.02)
    box("Magazine",(x,y,z-.13),(.11,.15,.22),black,.015)
    cyl("Barrel",(x,y+.40,z),.033,.37,metal,"Y")
    cyl("Muzzle",(x,y+.62,z),.05,.10,black,"Y")

def soldier(hostile=False):
    clear()
    fabric=red if hostile else olive
    for side in (-1,1):
        x=side*.16
        box("Thigh",(x,0,.40),(.22,.26,.35),fabric)
        box("Knee",(x,.07,.29),(.24,.22,.15),armor)
        box("Boot",(x,.05,.11),(.24,.35,.22),black)
        box("Shoulder",(side*.34,0,1.10),(.24,.31,.23),armor)
        arm=box("Forearm",(side*.30,.20,.95),(.19,.42,.18),fabric)
        arm.rotation_euler.z=side*.25
        box("Glove",(side*.20,.40,.96),(.17,.18,.17),black)
    box("Torso",(0,0,.86),(.48,.33,.49),fabric,.06)
    box("Chest plate",(0,.16,1.02),(.48,.13,.35),armor)
    box("Backpack",(0,-.25,1.0),(.39,.24,.42),armor)
    for x in (-.16,0,.16):
        box("Magazine pouch",(x,.23,.83),(.12,.10,.17),black,.015)
    ellipsoid("Face",(0,.01,1.39),(.17,.16,.18),skin)
    ellipsoid("Helmet",(0,-.01,1.47),(.23,.22,.17),armor)
    box("Visor",(0,.18,1.42),(.30,.055,.085),glass,.02)
    rifle()
    export("hostile" if hostile else "vanguard")

def crate():
    clear()
    box("Crate",(0,0,.7),(2.15,1.20,1.40),armor,.06)
    for x in (-1,1):
        box("Edge protector",(x,0,.7),(.16,1.25,1.46),amber,.025)
    for z in (.12,1.29):
        for y in (-.62,.62):
            box("Rail",(0,y,z),(2,.09,.13),metal,.02)
    for x in (-.62,.62):
        box("Latch",(x,.64,.98),(.18,.12,.20),metal,.02)
    box("Reinforced lid",(0,0,1.43),(1.72,.84,.12),black,.03)
    export("supply_crate")

def export(name):
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.wm.save_as_mainfile(filepath=str(SOURCE / (name+".blend")))
    bpy.ops.export_scene.gltf(filepath=str(OUT / (name+".glb")),export_format="GLB")

def armored_wreck():
    clear()
    body=material("Weathered military paint",(.24,.22,.16),.4,.62)
    rubber=material("Rubber",(.035,.045,.045),.02,.92)
    box("Lower hull",(0,0,.62),(2.05,3.6,.68),body,.12)
    box("Upper armored cab",(0,-.25,1.15),(1.8,1.75,.65),body,.10)
    box("Armored windscreen",(0,.66,1.23),(1.55,.07,.35),glass,.02)
    box("Rear equipment bed",(0,-1.1,1.0),(1.72,.92,.3),armor,.06)
    for x in (-1.02,1.02):
        for y in (-1.17,1.17):
            cyl("Tire",(x,y,.42),.43,.30,rubber,"X")
            cyl("Wheel hub",(x*1.15,y,.42),.22,.08,metal,"X")
        box("Side armor rail",(x,0,.85),(.12,2.25,.42),metal,.04)
        box("Headlamp",(x*.73,1.83,.77),(.26,.08,.19),amber,.02)
    box("Front bumper",(0,1.85,.43),(2.05,.15,.22),black,.04)
    box("Grille",(0,1.82,.76),(.92,.10,.34),black,.02)
    for x in (-.35,-.18,0,.18,.35):
        box("Grille fin",(x,1.89,.76),(.045,.03,.30),metal,.008)
    export("armored_wreck")

def group(name, origin):
    ob=bpy.data.objects.new(name,None)
    bpy.context.collection.objects.link(ob)
    ob.location=origin
    return ob

def attach(ob,parent):
    # Preserve world-space placement when parenting to an articulated pivot.
    bpy.context.view_layer.update()
    world=ob.matrix_world.copy()
    ob.parent=parent
    ob.matrix_world=world
    return ob

def rigid_soldier(hostile=False):
    clear()
    fabric=red if hostile else olive
    accent=amber if hostile else glass
    torso=group("TorsoRig",(0,0,0))
    left=group("LeftLegRig",(-.16,0,.56))
    right=group("RightLegRig",(.16,0,.56))
    for side,leg in ((-1,left),(1,right)):
        x=side*.16
        attach(box("Thigh",(x,0,.41),(.23,.27,.32),fabric,.055),leg)
        attach(box("Knee armor",(x,.09,.26),(.25,.17,.18),armor,.035),leg)
        attach(box("Shin",(x,0,.14),(.20,.24,.25),fabric,.035),leg)
        attach(box("Boot",(x,.07,.07),(.24,.38,.14),black,.035),leg)
        attach(box("Shoulder shell",(side*.35,.01,1.14),(.26,.32,.25),armor,.055),torso)
        attach(box("Upper arm",(side*.34,.08,1.02),(.20,.25,.25),fabric,.04),torso)
        fore=box("Forearm",(side*.29,.30,.96),(.18,.36,.19),fabric,.04)
        fore.rotation_euler.z=side*.25
        attach(fore,torso)
        attach(box("Glove",(side*.17,.46,.96),(.16,.18,.16),black,.025),torso)
        attach(box("Utility pouch",(side*.25,-.06,.74),(.13,.21,.19),armor,.025),torso)
        attach(box("Pack strap",(side*.17,-.37,1.03),(.05,.04,.32),black,.01),torso)
    attach(box("Torso textile",(0,0,.88),(.48,.34,.50),fabric,.07),torso)
    attach(box("Ceramic chest plate",(0,.17,1.04),(.50,.17,.32),armor,.055),torso)
    attach(box("Belt",(0,0,.69),(.52,.38,.10),black,.025),torso)
    attach(box("Backpack",(0,-.25,1.01),(.40,.27,.45),armor,.06),torso)
    attach(box("Squad marker",(0,-.395,1.13),(.23,.025,.055),accent,.008),torso)
    for x in (-.16,0,.16):
        attach(box("Magazine pouch",(x,.245,.85),(.12,.12,.17),black,.02),torso)
    attach(ellipsoid("Face",(0,.015,1.39),(.17,.16,.18),skin),torso)
    attach(ellipsoid("Helmet",(0,-.015,1.49),(.235,.23,.17),armor),torso)
    attach(box("Visor",(0,.19,1.42),(.32,.08,.105),black,.025),torso)
    attach(box("Visor glass",(0,.236,1.42),(.27,.025,.06),accent,.012),torso)
    export("hostile_rig" if hostile else "vanguard_rig")

soldier()
soldier(True)
crate()
armored_wreck()
rigid_soldier()
rigid_soldier(True)
print("Generated editable Blender projects and GLB assets:", OUT)
