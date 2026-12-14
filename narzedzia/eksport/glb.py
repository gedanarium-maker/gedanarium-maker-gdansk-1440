# Użycie: python3 glb.py export_raw.json katalog_wyjściowy
# Zamienia export_raw.json (z mapy „Średniowieczny Gdańsk”) na fragment.glb + woda_dist.png + fragment.json
import json, base64, struct, sys, numpy as np
d=json.load(open(sys.argv[1] if len(sys.argv)>1 else 'export_raw.json'))
out=sys.argv[2] if len(sys.argv)>2 else 'out'
import os; os.makedirs(out,exist_ok=True)
f32=lambda s: np.frombuffer(base64.b64decode(s),dtype=np.float32)
bin_=bytearray(); views=[]; accs=[]
def add(arr, typ, comp=5126, target=34962, mm=False):
    arr=np.ascontiguousarray(arr)
    while len(bin_)%4: bin_.append(0)
    off=len(bin_); bin_.extend(arr.tobytes())
    views.append({"buffer":0,"byteOffset":off,"byteLength":arr.nbytes,**({"target":target} if target else {})})
    n={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[typ]
    a={"bufferView":len(views)-1,"componentType":comp,"count":arr.size//n,"type":typ}
    if mm: r=arr.reshape(-1,n); a["min"]=r.min(0).tolist(); a["max"]=r.max(0).tolist()
    accs.append(a); return len(accs)-1
meshes=[]; nodes=[]
def mesh(name, P, N=None, C=None, UV0=None, UV1=None):
    # scalanie identycznych wierzchołków -> siatka z indeksami (mniejszy plik)
    cols=[a.astype(np.float32).reshape(len(P),-1) for a in (P,N,C,UV0,UV1) if a is not None]
    allv=np.ascontiguousarray(np.concatenate(cols,1))
    key=allv.view(np.dtype((np.void, allv.dtype.itemsize*allv.shape[1]))).ravel()
    _,first,inv=np.unique(key,return_index=True,return_inverse=True)
    sel=lambda a: None if a is None else a.astype(np.float32).reshape(len(P),-1)[first]
    P,N,C,UV0,UV1=[sel(a) for a in (P,N,C,UV0,UV1)]
    at={"POSITION":add(P,'VEC3',mm=True)}
    if N is not None: at["NORMAL"]=add(N,'VEC3')
    if C is not None: at["COLOR_0"]=add(C,'VEC3')
    if UV0 is not None: at["TEXCOORD_0"]=add(UV0,'VEC2')
    if UV1 is not None: at["TEXCOORD_1"]=add(UV1,'VEC2')
    ind=add(inv.astype(np.uint32),'SCALAR',comp=5125,target=34963)
    meshes.append({"name":name,"primitives":[{"attributes":at,"indices":ind,"mode":4}]})
    nodes.append({"name":name,"mesh":len(meshes)-1})
G=d['g']
for name,key in [("budynki","bud"),("trawa","trawa")]:
    g=G[key]; n=g['n']
    if n==0: continue
    P=f32(g['p']).reshape(-1,3); N=f32(g['nn']).reshape(-1,3); C=f32(g['c']).reshape(-1,3); K=f32(g['k'])
    mesh(name,P,N,C,UV1=np.stack([K,np.zeros_like(K)],1))
g=G['teren']; P=f32(g['p']).reshape(-1,3); N=f32(g['nn']).reshape(-1,3); C=f32(g['c']).reshape(-1,3); T=f32(g['k']); S=f32(g['s']).reshape(-1,3)
mesh("teren",P,N,C,UV0=S[:,:2],UV1=np.stack([T,S[:,2]],1))
# obrysy tuszem: odcinki -> czworokąty w płaszczyźnie ekranu (stała kamera)
cam=d['cam']; q=np.array(cam['quat']); x,y,z,w=q
R=np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])
fwd=-R[:,2]
L=f32(d['lines']).reshape(-1,2,3)
A=L[:,0]; B=L[:,1]; D=B-A
side=np.cross(D,fwd); ln=np.linalg.norm(side,axis=1,keepdims=True); ok=ln[:,0]>1e-6; side=side[ok]/ln[ok]; A=A[ok]; B=B[ok]
px=2*cam['half']/863.0; hw=1.4*px/2
dirn=(B-A); dirn/=np.linalg.norm(dirn,axis=1,keepdims=True)
ext=dirn*hw  # przedłużenie końców o pół grubości (jak zaokrąglone końce)
A2=A-ext-fwd*0.12; B2=B+ext-fwd*0.12
s=side*hw
quads=np.stack([A2-s,A2+s,B2+s, A2-s,B2+s,B2-s],1).reshape(-1,3)
mesh("obrysy",quads)
gl={"asset":{"version":"2.0","generator":"sredniowieczny-gdansk eksport fragmentu"},"scene":0,"scenes":[{"nodes":list(range(len(nodes)))}],"nodes":nodes,"meshes":meshes,
    "buffers":[{"byteLength":len(bin_)}],"bufferViews":views,"accessors":accs}
js=json.dumps(gl,separators=(',',':')).encode(); js+=b' '*((4-len(js)%4)%4)
while len(bin_)%4: bin_.append(0)
with open(f'{out}/fragment.glb','wb') as fo:
    fo.write(struct.pack('<III',0x46546C67,2,12+8+len(js)+8+len(bin_)))
    fo.write(struct.pack('<II',len(js),0x4E4F534A)); fo.write(js)
    fo.write(struct.pack('<II',len(bin_),0x004E4942)); fo.write(bin_)
# woda: wycinek tekstury odległości od brzegu
from PIL import Image; import io
wt=d['water']; img=Image.open(io.BytesIO(base64.b64decode(wt['png'].split(',')[1]))).convert('L')
allp=np.concatenate([f32(G[k]['p']).reshape(-1,3) for k in G if G[k]['n']])
X0,Z0=allp[:,[0,2]].min(0)-5; X1,Z1=allp[:,[0,2]].max(0)+5
def topix(xw,zw):
    u=wt['u0']+(xw-wt['x0'])/(wt['x1']-wt['x0'])*(wt['u1']-wt['u0'])
    v=wt['v0']+(zw-wt['z0'])/(wt['z1']-wt['z0'])*(wt['v1']-wt['v0'])
    return u*wt['w'], (1-v)*wt['h'] if wt['flipY'] else v*wt['h']
px0,py0=topix(X0,Z0); px1,py1=topix(X1,Z1)
crop=img.transform((int(round(X1-X0))*2,int(round(Z1-Z0))*2),Image.EXTENT,(px0,py0,px1,py1),resample=Image.BILINEAR)
crop.save(f'{out}/woda_dist.png')
meta={"zrodlo":"mapa „Średniowieczny Gdańsk”, eksport fragmentu (stan ok. 1500 r.)","kamera":{"pozycja":cam['pos'],"kwaternion":cam['quat'],"cel":cam['tgt'],"polowa_wysokosci_kadru_m":cam['half'],"proporcje":cam['asp'],"elewacja_st":35.264,"azymut_st":22.5},
 "woda":{"y":wt['y'],"x0":float(X0),"z0":float(Z0),"x1":float(X1),"z1":float(Z1),"kolory_liniowe":{k:v for k,v in wt['un'].items() if k in('uDeep','uShallow','uFoam','uSky')}},
 "swiatlo":{"slonce_kier_do":[-675,1275,525],"slonce_kolor":"fff6e8","slonce_moc":2.3,"polkula_niebo":"e6eeff","polkula_ziemia":"5a4a3a","polkula_moc":0.95,"toon_progi":[105,150,190,225,255],"tlo":"2b2520","uwaga":"mapa renderuje do bufora pośredniego: bez tonemappingu, liniowo -> sRGB"},
 "obrysy":{"kolor":"1d110b","grubosc_px_przy_863":1.4},
 "liczby":{"trojkaty_budynki":G['bud']['n']//3,"trojkaty_teren":G['teren']['n']//3,"trojkaty_trawa":G['trawa']['n']//3,"odcinki_obrysu":int(ok.sum())}}
json.dump(meta,open(f'{out}/fragment.json','w'),ensure_ascii=False,indent=1)
print(meta['liczby'], os.path.getsize(f'{out}/fragment.glb')/1e6,'MB', crop.size)
