"""Original modular Nacre field suits and instruments. Run with Blender 5.x in background."""
import bpy, bmesh, math
from mathutils import Vector, Matrix
from pathlib import Path
out = Path(__file__).resolve().parents[1]/'game'/'resonance'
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
def band(y,h,r,m='seal',top=None):
    tube((0,y-h/2,0),(0,y+h/2,0),r,m,20,top)
def cuffs(ys,r):
    for y in ys: band(y,.012,r,'ink')
def socket(x,y,z,r):
    s=1 if x>0 else -1
    for k,(paint,f) in enumerate([('seal',1),('steel',.84),('ink',.69),('rescue',.49),('led',.18)]):
        tube((x+s*.005*k,y,z),(x+s*.005*(k+1),y,z),r*f,paint,16)
start()
loft([(.14,.155,-.14,.122,.056),(.28,.209,-.176,.15,.06),(.435,.243,-.166,.172,.085),(.503,.209,-.139,.134,.073),(.547,.134,-.124,.115,.055)],'shell',.014)
for y in [.15,.183,.216]:
    box((0,y,-.15),( .22,.027,.042),'ash',.011)
box((0,.344,-.169),(.256,.173,.089),'ink',.023)
box((0,.356,-.219),(.194,.07,.015),'seal')
for i in range(11):
    box(((i-5)*.015,.355,-.229),(.009,.013+.034*abs(math.sin(i*1.12)),.006),'led')
for i in range(4): box(((i-1.5)*.042,.285,-.217),(.029,.012,.014),'rescue' if i else 'day')
for s in (-1,1):
    box((.157*s,.367,-.154),(.053,.303,.054),'ink',.017,rot((0,0,1),-.18*s))
    box((.157*s,.401,-.183),(.062,.101,.02),'rescue',.01,rot((0,0,1),-.18*s))
    box((.115*s,.104,-.146),(.127,.086,.068),'ash')
    box((.115*s,.117,-.184),(.035,.041,.014),'steel')
finish('mantle')
start()
loft([(-.19,.141,-.08,.119,.034),(-.125,.191,-.115,.147,.043),(.162,.19,-.096,.136,.043),(.245,.137,-.071,.107,.033)],'ink',.012)
loft([(-.145,.134,.072,.148,.027),(.14,.167,.071,.159,.03),(.233,.12,.065,.133,.029)],'shell',.012)
box((0,.048,.158),(.211,.221,.039),'seal',.019)
for i in range(6):
    box((0,.128-i*.032,.179),(.14,.012,.009),'led' if i<2 else 'ash')
for s in [-1,1]:
    x=.203*s
    tube((x,-.118,.011),(x,.164,.011),.051,'rescue',18)
    for y in [-.138,-.069,.132,.167]: tube((x,y,.011),(x,y+.023,.011),.056,'ink',16)
    box((s*.134,.04,.148),(.031,.328,.027),'rescue')
    socket(.218*s,-.209,.081,.081)
tube((-.224,-.209,.081),(.224,-.209,.081),.082,'rescue',24)
for x in [-.215,-.126,.104,.193]:
    tube((x,-.209,.081),(x+.022,-.209,.081),.089,'ink',20)
finish('rebreather')
start()
loft([(-.112,.067,-.071,.073,.038),(-.076,.093,-.1,.093,.044),(.01,.096,-.095,.096,.05),(.06,.058,-.063,.061,.034)],'shell',.012)
band(-.134,.042,.084,'rescue',.092)
band(-.229,.14,.069,'seal',.075)
cuffs([-.177,-.212,-.25,-.287],.075)
socket(.09,-.035,0,.048)
finish('sleeve')
start()
band(-.119,.224,.054,'seal',.069)
loft([(-.202,.061,-.064,.062,.021),(-.091,.078,-.084,.077,.032),(-.032,.071,-.07,.074,.037)],'shell',.011)
band(-.211,.033,.07,'rescue')
cuffs([-.235,-.251],.065)
box((.067,-.116,0),(.028,.127,.092),'ink')
for i in range(3): box((.083,-.085-.025*i,0),(.006,.012,.061),'led' if i<2 else 'rescue')
finish('wrist')
start()
box((0,.008,0),(.102,.093,.122),'ink',.035)
box((.042,.002,0),(.037,.064,.111),'ash',.012)
for i in range(4):
    z=(i-1.5)*.029
    box((.014,-.049,z),(.053,.067,.027),'seal',.012)
    box((-.011,-.078,z),(.059,.029,.026),'ink',.011)
box((-.049,-.021,-.042),(.043,.082,.053),'ink',.014,rot((0,0,1),-.3))
finish('mitt')
start()
loft([(-.378,.076,-.079,.083,.043),(-.232,.098,-.099,.116,.053),(-.082,.106,-.118,.115,.053),(-.015,.086,-.085,.084,.049)],'ink',.02)
box((.081,-.169,.013),(.075,.186,.158),'shell',.028)
box((.119,-.174,.01),(.014,.104,.121),'ash')
box((.126,-.142,.01),(.013,.019,.103),'rescue')
cuffs([-.287,-.311,-.339],.094)
band(-.397,.088,.08,'seal')
socket(.076,-.39,0,.061)
finish('leg')
start()
band(-.192,.36,.073,'seal',.084)
loft([(-.288,.078,-.083,.076,.042),(-.142,.098,-.107,.119,.05),(-.054,.095,-.088,.086,.048)],'shell',.016)
box((0,-.035,-.096),(.157,.159,.085),'ink',.03)
box((0,-.029,-.131),(.135,.131,.059),'shell',.023)
box((0,-.029,-.162),(.071,.012,.009),'ash')
band(-.265,.041,.091,'rescue',.097)
cuffs([-.305,-.33,-.356],.081)
finish('gaiter')
start()
loft([(-.118,.095,-.203,.109,.041),(-.079,.097,-.204,.109,.039)],'seal',.006)
loft([(-.082,.091,-.201,.106,.039),(-.015,.086,-.182,.101,.043),(.037,.074,-.075,.071,.044)],'ink',.009)
box((0,-.052,-.172),(.157,.067,.067),'ash',.024)
box((0,-.026,.089),(.107,.033,.024),'rescue')
for i in range(7): box((0,-.121,-.163+.039*i),(.163,.013,.026),'ash',.003)
finish('tread')
start()
loft([(-.103,.103,-.176,.155,.043),(-.019,.194,-.244,.227,.082),(.077,.158,-.193,.213,.075),(.123,.081,-.138,.124,.036)],'rescue',.019)
box((0,.043,.201),(.214,.087,.059),'ink')
for i in range(5): box(((i-2)*.035,.042,.234),(.021,.038,.008),'led')
for i,(m,r) in enumerate([('seal',.093),('steel',.072),('ink',.065),('glass',.056),('led',.024)]):
    tube((0,-.026,-.19-.023*i),(0,-.026,-.215-.023*i),r,m,20)
for x in (-1,1):
    for z in (-1,1):
        tube((x*.093,.017,z*.092),(x*.3,.074,z*.27),.027,'ink',10)
        tube((x*.3,.039,z*.27),(x*.3,.076,z*.27),.047,'steel',16)
        tube((x*.09,-.039,z*.107),(x*.173,-.174,z*.155),.014,'ash',10)
    tube((x*.173,-.177,-.19),(x*.173,-.177,.19),.021,'ink')
finish('kite')
bpy.ops.wm.save_as_mainfile(filepath=str(out.parents[1]/'tools'/'resonance.blend'),compress=True)

