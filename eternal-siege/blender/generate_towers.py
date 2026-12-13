"""Optional editable Blender source for the Eternal Siege tower kit.
Run: blender -b -P blender/generate_towers.py
Produces independent .blend source files and glTF meshes in generated/.
The game ships with native procedural 3D meshes, no importer required.
"""
from pathlib import Path
import math
import bpy
OUT=Path(__file__).resolve().parent/"generated"
OUT.mkdir(exist_ok=True)
palette=[("archer",(0.85,0.64,0.28)),("cannon",(0.76,0.33,0.16)),("frost",(0.26,0.76,0.94)),("storm",(0.65,0.35,0.95)),("inferno",(0.94,0.22,0.08)),("venom",(0.45,0.78,0.23))]
def mat(name,c):
    m=bpy.data.materials.new(name);m.diffuse_color=(*c,1);return m
def cyl(name,z,r1,r2,h,m,x=0,y=0):
    bpy.ops.mesh.primitive_cone_add(vertices=8,radius1=r1,radius2=r2,depth=h,location=(x,y,z))
    o=bpy.context.object;o.name=name;o.data.materials.append(m)
    mod=o.modifiers.new("Stone edge","BEVEL");mod.width=.035;mod.segments=2
    return o
def orb(name,z,r,m,x=0,y=0):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2,radius=r,location=(x,y,z))
    o=bpy.context.object;o.name=name;o.data.materials.append(m);return o
for name,color in palette:
    bpy.ops.object.select_all(action="SELECT");bpy.ops.object.delete(use_global=False)
    stone=mat("Weathered limestone",(.36,.43,.39));trim=mat("Sandstone",(.65,.59,.42));accent=mat(name,color)
    cyl("Foundation",.14,.68,.59,.28,stone);cyl("Keep",1.0,.48,.34,1.76,stone)
    for z in (.38,1.7):cyl("Carved band",z,.51,.51,.12,trim)
    for i in range(6):
        a=math.tau*i/6
        cyl("Buttress",.68,.085,.075,.92,trim,math.cos(a)*.41,math.sin(a)*.41)
    cyl("Platform",1.95,.62,.62,.25,trim)
    if name=="archer":cyl("Roof",2.5,.62,.0,.76,accent)
    elif name=="cannon":
        o=cyl("Cannon",2.32,.19,.16,1.1,stone);o.rotation_euler.x=math.pi/2
    else:
        cyl("Crystal",2.52,.34,0,.92,accent)
        for i in range(4):
            a=math.tau*i/4;orb("Satellite",2.27,.15,accent,math.cos(a)*.44,math.sin(a)*.44)
    bpy.ops.wm.save_as_mainfile(filepath=str(OUT/(name+".blend")))
    bpy.ops.export_scene.gltf(filepath=str(OUT/(name+".glb")),export_format="GLB")
