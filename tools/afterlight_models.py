"""Original modular Nacre vehicles and machines. Run with Blender 5.x in background."""
import bpy, bmesh, math
from mathutils import Vector, Matrix
from pathlib import Path
out = Path(__file__).resolve().parents[1]/'game'/'dawn'
bpy.ops.wm.read_factory_settings(use_empty=True)
mats = {}
def color(key, rgb, metal=.06, rough=.47, em=0):
    mat=bpy.data.materials.new(key)
    mat.use_nodes=True
    paint=mat.node_tree.nodes.get("Principled BSDF")
    value=tuple((int(rgb[i:i+2],16)/255)**2.2 for i in (0,2,4))+(1.,)
    paint.inputs['Base Color'].default_value=value
    paint.inputs['Metallic'].default_value=metal
    paint.inputs['Roughness'].default_value=rough
    if em:
        paint.inputs['Emission Color'].default_value=value
        paint.inputs['Emission Strength'].default_value=em
    mats[key]=mat
color('ink','203043',.45,.31)
color('seal','0e1822',0,.78)
color('ash','475868',.43,.41)
color('shell','ede6cf',.24,.35)
color('rescue','f56926',.17,.34)
color('glass','234557',.51,.11)
color('steel','a5b4b3',.69,.22)
color('day','fff2bd',em=1.4)
color('led','5fffea',em=1.2)
color('brake','f02f16',em=1.1)
def pos(v): return Vector((v[0],-v[2],v[1]))
def rot(axis,angle): return Matrix.Rotation(angle,3,pos(axis))
def start(): 
    global model
    model=bmesh.new()
def merge(part,material,bevel):
    if bevel>0:
        bmesh.ops.bevel(part,geom=list(part.edges),offset=bevel,segments=3 if bevel>.045 else 2,affect='EDGES',clamp_overlap=True)
    for f in part.faces: f.material_index=list(mats).index(material)
    mesh=bpy.data.meshes.new("piece")
    part.to_mesh(mesh)
    model.from_mesh(mesh)
    bpy.data.meshes.remove(mesh)
    part.free()
def box(p,s,m='ink',b=.018,r=None):
    part=bmesh.new()
    bmesh.ops.create_cube(part,size=1.)
    dim=Vector((s[0],s[2],s[1]))
    for v in part.verts:
        v.co=v.co*dim
        if r is not None: v.co=r@v.co
        v.co+=pos(p)
    merge(part,m,min(b,min(s)*.39))
def tube(a,c,r,m='steel',n=12,tip=None):
    part=bmesh.new()
    axis=pos(c)-pos(a)
    mat=Matrix.Translation((pos(a)+pos(c))*.5)@axis.to_track_quat('Z','Y').to_matrix().to_4x4()
    bmesh.ops.create_cone(part,cap_ends=True,cap_tris=False,segments=n,radius1=r,radius2=tip if tip else r,depth=axis.length,matrix=mat)
    merge(part,m,0.)
def text(label,p,size,m='shell'):
    data=bpy.data.curves.new('label','FONT')
    data.body=label
    data.align_x='CENTER'
    data.align_y='CENTER'
    data.size=size
    data.extrude=.001
    obj=bpy.data.objects.new('lettering',data)
    bpy.context.collection.objects.link(obj)
    obj.location=pos(p)
    obj.rotation_euler[0]=math.pi/2
    bpy.context.view_layer.update()
    mesh=bpy.data.meshes.new_from_object(obj.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    mesh.transform(obj.matrix_world)
    part=bmesh.new()
    part.from_mesh(mesh)
    merge(part,m,0)
    bpy.data.objects.remove(obj,do_unlink=True)
    bpy.data.meshes.remove(mesh)
def loft(sections,m,b):
    part=bmesh.new()
    rings=[]
    for y,w,z1,z2,corner in sections:
        rings.append([part.verts.new(pos((x,y,z))) for x,z in ((-w+corner,z1),(w-corner,z1),(w,z1+corner),(w,z2-corner),(w-corner,z2),(-w+corner,z2),(-w,z2-corner),(-w,z1+corner))])
    for a,c in zip(rings,rings[1:]):
        for j in range(8): part.faces.new([a[j-1],a[j],c[j],c[j-1]])
    part.faces.new(rings[0])
    part.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(part,faces=list(part.faces))
    merge(part,m,b)
def finish(name):
    mesh=bpy.data.meshes.new(name)
    model.to_mesh(mesh)
    model.free()
    for mat in mats.values(): mesh.materials.append(mat)
    piece=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(piece)
    bpy.context.view_layer.objects.active=piece
    piece.select_set(True)
    mesh.update()
    print(name,len(mesh.vertices),"points",len(mesh.polygons),"faces")
    bpy.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),export_format='GLB',use_selection=True,export_cameras=False,export_lights=False,export_yup=True)
    piece.select_set(False)
start()
box((0,-.124,0),(1.48,.28,3.98),'seal',.08)
loft([(-.13,.86,-2.16,2.03,.24),(.26,1.,-2.11,2.05,.18),(.43,.92,-1.96,1.96,.22)],'shell',.052)
loft([(.33,.88,-1.97,.67,.21),(.55,.9,-1.81,.66,.22)],'rescue',.035)
loft([(.52,.877,-1.77,.59,.19),(1.18,.784,-1.27,.43,.15)],'glass',.034)
loft([(1.14,.83,-1.37,.51,.16),(1.27,.87,-1.32,.53,.19),(1.34,.73,-1.19,.42,.21)],'shell',.029)
box((0,1.347,-.38),(1.29,.067,1.28),'seal',.025)
for j in range(8): box((0,1.384,-.94+j*.153),(1.18,.014,.131),'glass',.004)
for side in [-1,1]:
    def B(x,y,z,s,m='ink',b=.015,r=None): box((side*x,y,z),s,m,b,r)
    for z in [-1.325,1.325]:
        B(.91,.158,z,(.55,.22,1.255),'ink',.079)
        B(.929,.268,z,(.56,.115,1.19),'rescue',.047)
        for e in [-1,1]:
            B(.964,.01,z+.552*e,(.465,.18,.44),'ink',.038,rot((1,0,0),e*.87))
            B(.986,-.155,z+.632*e,(.39,.262,.085),'seal',.014)
    B(.95,.105,0,(.14,.42,1.12),'rescue',.053)
    B(1.,-.137,0,(.23,.103,1.205),'ink',.028)
    for j in range(6):
        B(1.03,-.086,-.46+j*.18,(.131,.017,.046),'steel',.004)
    for z1,z2 in [(-1.61,-1.15),(-.4,-.4),(.434,.30)]:
        tube((side*.875,.478,z1),(side*.795,1.205,z2),.062,'shell')
    B(.94,.69,-1.26,(.35,.056,.07),'steel')
    B(1.093,.756,-1.263,(.13,.196,.192),'ink',.05)
    B(1.093,.756,-1.161,(.094,.143,.014),'glass')
    B(.905,.449,.18,(.048,.049,.223),'seal')
    B(.85,.486,1.283,(.194,.24,1.473),'shell',.063)
    B(.854,.615,1.301,(.2,.055,1.36),'ink')
    for z in [.74,1.24,1.87]:
        tube((side*.848,.595,z),(side*.848,.747,z),.036,'steel')
    tube((side*.848,.738,.69),(side*.848,.738,1.92),.038,'rescue')
    tube((side*.8,.53,.839),(side*.8,1.5,.667),.054,'ink')
    tube((side*.8,1.47,.68),(side*.825,.67,1.46),.039,'rescue')
    B(.724,1.413,-1.08,(.26,.132,.32),'ink',.041)
    B(.725,1.423,-1.24,(.175,.08,.033),'day')
    B(.692,.169,-2.092,(.48,.215,.155),'ink',.052)
    B(.69,.181,-2.177,(.345,.076,.031),'day')
    B(.744,.29,2.031,(.309,.24,.17),'ink',.046)
    for j in range(3):
        B(.657+j*.086,.308,2.12,(.055,.119,.024),'brake',.009)
    tube((side*.71,-.1,1.93),(side*.71,-.1,2.17),.075,'rescue')
    B(.537,.88,.547,(.1,.545,.064),'ink')
    B(.6,.063,2.072,(.56,.115,.133),'ink',.04)
tube((-.8,1.495,.67),(.8,1.495,.67),.062,'ink')
box((0,1.505,.717),(.81,.079,.079),'rescue')
box((0,1.511,.764),(.52,.039,.03),'day')
tube((-.79,1.46,.65),(-.79,2.286,.837),.017,'ink',8,.01)
tube((-.79,2.264,.832),(-.79,2.34,.845),.023,'led')
box((0,.405,1.3),(1.54,.089,1.52),'ash',.025)
for j in range(11): box(((j-5)*.127,.466,1.29),(.06,.034,1.3),'ink',.009)
box((0,.333,1.981),(1.421,.428,.154),'rescue',.051)
box((0,.315,2.06),(1.113,.237,.072),'ink',.032)
text("H A V E N    /    0 7",(0,.319,2.1),.112)
for j in range(5): box(((j-2)*.099,.118,2.067),(.073,.036,.031),'led',.007)
box((0,.151,-2.139),(.779,.252,.18),'ink',.054)
for j in range(5): box(((j-2)*.103,.149,-2.237),(.051,.15,.02),'steel')
finish('wayfarer')
start()
tube((-.182,0,0),(.182,0,0),.401,'seal',40)
for j in range(32):
    a=j*math.tau/32
    for side in [-1,1]:
        box((side*.1,.409*math.cos(a),.409*math.sin(a)),(.207,.042,.067),'seal',.008,rot((1,0,0),a)@rot((0,1,0),side*.24))
for s in [-1,1]:
    for r,x,m in [(.373,.188,'ink'),(.354,.195,'seal'),(.285,.204,'steel'),(.26,.21,'ink'),(.121,.23,'rescue'),(.068,.24,'steel')]:
        tube((s*(x-.041),0,0),(s*x,0,0),r,m,32)
    for j in range(8):
        a=j*math.tau/8
        box((s*.215,.181*math.cos(a),.181*math.sin(a)),(.029,.143,.059),'shell',.007,rot((1,0,0),a))
        tube((s*.223,.092*math.cos(a),.092*math.sin(a)),(s*.245,.092*math.cos(a),.092*math.sin(a)),.014,'ink',6)
finish('traction')
start()
box((0,0,0),(1.23,.531,.881),'rescue',.082)
box((0,.282,0),(1.226,.091,.893),'shell',.036)
for s in [-1,1]:
    box((s*.448,0,0),(.091,.711,.942),'ink',.014)
    box((s*.448,.05,.474),(.157,.173,.047),'steel',.012)
    box((s*.448,.05,.502),(.119,.11,.033),'ink',.01)
box((0,.042,.449),(.599,.252,.036),'ink',.012)
text('R E S C U E',(0,.041,.471),.112,'day')
finish('transit_case')
bpy.ops.wm.save_as_mainfile(filepath=str(out.parents[1]/'tools'/'nacre.blend'),compress=True)
