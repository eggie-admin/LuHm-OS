import bpy, math, os, sys, json, hashlib
ROOT="/home/hatch/workspace/lum-3d-glass-2026-12-21"
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath="/home/hatch/workspace/lum-character/full-model/Lum_full_model.glb")
for o in list(bpy.context.scene.objects):
    if o.name=="Icosphere": bpy.data.objects.remove(o)
mesh=bpy.data.objects["char1"]; arm=bpy.data.objects["Armature"]
mesh.name="LUM_GLASS_donor_body"
# --- shader mutation by object-space zones (donor UV/atlas preserved) ---
mat=mesh.data.materials[0]; mat.name="LUM_canon_mutated"
nt=mat.node_tree; bsdf=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED')
tex=next(n for n in nt.nodes if n.type=='TEX_IMAGE')
# remove old link tex->bsdf
for l in list(nt.links):
    if l.to_node==bsdf and l.to_socket.name=="Base Color": nt.links.remove(l)
def node(t,x,y,**kw):
    n=nt.nodes.new(t); n.location=(x,y)
    for k,v in kw.items(): setattr(n,k,v)
    return n
# vertex-colour zone masks computed from donor geometry (cm object space)
me=mesh.data
if "zone" not in me.color_attributes: me.color_attributes.new(name="zone",type='FLOAT_COLOR',domain='POINT')
ca=me.color_attributes["zone"]
img=bpy.data.images['texture_0']; W,H=img.size; px=img.pixels[:]
uvl=me.uv_layers.active.data; vuv={}
for loop in me.loops:
    if loop.vertex_index not in vuv: vuv[loop.vertex_index]=uvl[loop.index].uv
for i,v in enumerate(me.vertices):
    x,y,z=v.co
    u,vv=vuv.get(i,(0,0)); ix=int(u%1.0*(W-1)); iy=int(vv%1.0*(H-1)); o=(iy*W+ix)*4
    r,g,b=px[o],px[o+1],px[o+2]
    blonde=(r>0.42 and g>0.30 and b<0.38 and r-b>0.22)
    hair=1.0 if (z>146 and (y>-15.5 or z>161 or abs(x)>6.5 or blonde)) else 0.0
    horn=1.0 if (z>161 and abs(x)>3.5) else 0.0
    if horn: hair=0.0
    ca.data[i].color=(hair,horn,0,1)
attr=node('ShaderNodeVertexColor',-700,300); attr.layer_name="zone"
sep=node('ShaderNodeSeparateColor',-520,300)
nt.links.new(attr.outputs['Color'],sep.inputs['Color'])
mix1=node('ShaderNodeMixRGB',-200,320,blend_type='MIX')
nt.links.new(sep.outputs['Red'],mix1.inputs['Fac']); nt.links.new(tex.outputs['Color'],mix1.inputs['Color1'])
mix1.inputs['Color2'].default_value=(0.015,0.40,0.36,1)
mix2=node('ShaderNodeMixRGB',60,420,blend_type='MIX')
nt.links.new(sep.outputs['Green'],mix2.inputs['Fac']); nt.links.new(mix1.outputs['Color'],mix2.inputs['Color1'])
mix2.inputs['Color2'].default_value=(0.72,0.34,0.05,1)
nt.links.new(mix2.outputs['Color'],bsdf.inputs['Base Color'])
bsdf.inputs['Roughness'].default_value=0.55
# --- seated pose (canon avatar / Mona seated reference) ---
bpy.context.view_layer.objects.active=arm; bpy.ops.object.mode_set(mode='POSE')
for pb in arm.pose.bones: pb.rotation_mode='QUATERNION'; pb.rotation_quaternion=(1,0,0,0); pb.location=(0,0,0)
D=math.radians
from mathutils import Quaternion
def q(name,axis,deg):
    arm.pose.bones[name].rotation_quaternion=Quaternion(axis,D(deg))
q('LeftUpLeg',(1,0,0),-80); q('RightUpLeg',(1,0,0),-80)
q('LeftLeg',(1,0,0),84); q('RightLeg',(1,0,0),84)
q('LeftArm',(1,0,0),58); q('RightArm',(1,0,0),58)
q('LeftForeArm',(1,0,0),38); q('RightForeArm',(1,0,0),38)
q('Spine',(1,0,0),-10); q('Spine01',(1,0,0),-7); q('Spine02',(1,0,0),-5)
q('Head',(1,0,0),9)
arm.pose.bones['Hips'].location=(0,24,-30)
pose={}
bpy.ops.object.mode_set(mode='OBJECT')
# idle action: breathing + head sway, 90f @30fps, offset phase (Freyja/Mona vocabulary)
sc=bpy.context.scene; sc.frame_start=1; sc.frame_end=90; sc.render.fps=30
act=bpy.data.actions.new("LUM_seated_idle_30fps"); arm.animation_data_create(); arm.animation_data.action=act
base={n:arm.pose.bones[n].rotation_quaternion.copy() for n in ('Spine02','Head','LeftArm','RightArm')}
for f in range(1,91,5):
    t=(f-1)/90*2*math.pi
    from mathutils import Quaternion
    arm.pose.bones['Spine02'].rotation_quaternion=base['Spine02'] @ Quaternion((1,0,0),0.022*math.sin(t))
    arm.pose.bones['Head'].rotation_quaternion=base['Head'] @ Quaternion((0,0,1),0.03*math.sin(t*0.5))
    arm.pose.bones['LeftArm'].rotation_quaternion=base['LeftArm'] @ Quaternion((1,0,0),0.015*math.sin(t+0.4))
    arm.pose.bones['RightArm'].rotation_quaternion=base['RightArm'] @ Quaternion((1,0,0),0.015*math.sin(t+0.9))
    for n in ('Spine02','Head','LeftArm','RightArm'):
        arm.pose.bones[n].keyframe_insert('rotation_quaternion',frame=f)
sc.frame_set(1)
# --- stage: glass disc + backdrop ---
def mat_simple(name,color,rough=0.4,alpha=1.0):
    m=bpy.data.materials.new(name); m.use_nodes=True
    b=m.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value=(*color,1)
    b.inputs['Roughness'].default_value=rough; b.inputs['Alpha'].default_value=alpha
    if alpha<1: m.blend_method='BLEND'
    return m
bpy.ops.mesh.primitive_cylinder_add(radius=0.62,depth=0.035,location=(0,0.02,0.30))
disc=bpy.context.object; disc.name="GLASS_disc"; disc.data.materials.append(mat_simple("glass",(0.55,0.8,0.85),0.08,0.28))
bpy.ops.mesh.primitive_plane_add(size=14,location=(0,1.6,1.2),rotation=(D(90),0,0))
bg=bpy.context.object; bg.name="STAGE_backdrop"; bg.data.materials.append(mat_simple("backdrop",(0.10,0.05,0.16),0.9))
# camera + lights
cam=bpy.data.cameras.new('c'); co=bpy.data.objects.new('CAM',cam); sc.collection.objects.link(co); sc.camera=co
co.location=(0.55,-3.1,1.05); co.rotation_euler=(D(84),0,D(10)); cam.lens=48
for loc,e,col in [((-2,-3,3),900,(1,0.9,0.8)),((2,-2,2),550,(0.7,0.9,1)),((0,1.5,2.5),700,(1,0.5,0.9))]:
    ld=bpy.data.lights.new('l','POINT'); ld.energy=e; ld.color=col
    lo=bpy.data.objects.new('l',ld); lo.location=loc; sc.collection.objects.link(lo)
sc.render.engine='CYCLES'; sc.cycles.samples=12; sc.cycles.device='CPU'; sc.cycles.seed=1217
sc.render.resolution_x=720; sc.render.resolution_y=960
w=bpy.data.worlds.new('W'); sc.world=w; w.use_nodes=True
w.node_tree.nodes['Background'].inputs[0].default_value=(0.05,0.03,0.09,1)
os.makedirs(f"{ROOT}/out",exist_ok=True); os.makedirs(f"{ROOT}/proof",exist_ok=True)
# renders: seated hero, front, turntable 3/4 + back
views=[("seated-glass-hero",(0.55,-3.1,1.05),(84,0,10)),("seated-front",(0,-3.2,1.0),(85,0,0)),
       ("turntable-left",(-2.9,-1.4,1.05),(84,0,-62)),("turntable-back",(0.4,3.2,1.1),(84,0,172))]
for name,loc,rot in views:
    co.location=loc; co.rotation_euler=tuple(D(a) for a in rot)
    sc.render.filepath=f"{ROOT}/proof/{name}.png"; bpy.ops.render.render(write_still=True)
    print("RENDERED",name)
# idle frames (12, low samples)
sc.cycles.samples=8; sc.render.resolution_x=360; sc.render.resolution_y=480
co.location=(0.55,-3.1,1.05); co.rotation_euler=(D(84),0,D(10))
for i,f in enumerate(range(1,91,12)):
    sc.frame_set(f); sc.render.filepath=f"{ROOT}/proof/idle-{i:02d}.png"; bpy.ops.render.render(write_still=True)
sc.frame_set(1); sc.cycles.samples=12; sc.render.resolution_x=720; sc.render.resolution_y=960
co.location=(0.55,-3.1,1.05); co.rotation_euler=(D(84),0,D(10))
# exports (character only for GLB/FBX/USD: hide stage)
for o in (disc,bg): o.hide_render=True; o.hide_viewport=True
bpy.ops.wm.save_as_mainfile(filepath=f"{ROOT}/out/lum-glass-draft.blend")
for o in bpy.context.scene.objects: o.select_set(o.name in ("LUM_GLASS_donor_body","Armature"))
bpy.context.view_layer.objects.active=mesh
bpy.ops.export_scene.gltf(filepath=f"{ROOT}/out/lum-glass-draft.glb",export_format='GLB',use_selection=True,export_animations=True)
bpy.ops.export_scene.fbx(filepath=f"{ROOT}/out/lum-glass-draft.fbx",use_selection=True,add_leaf_bones=False,bake_anim=True)
try:
    bpy.ops.wm.usd_export(filepath=f"{ROOT}/out/lum-glass-draft.usdc",selected_objects_only=True,export_animation=True)
except Exception as e: print("USD_FAIL",e)
print("EXPORTS_DONE")
for p in ["out/lum-glass-draft.blend","out/lum-glass-draft.glb","out/lum-glass-draft.fbx","out/lum-glass-draft.usdc"]:
    fp=f"{ROOT}/{p}"; print(p, os.path.getsize(fp) if os.path.exists(fp) else "MISSING")
