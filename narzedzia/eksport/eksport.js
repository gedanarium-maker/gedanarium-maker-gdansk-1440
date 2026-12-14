(async()=>{
const M=__MED,c=__cam,V=c.position.constructor,W=1624,H=863;
M.ISO.azim=22.5*Math.PI/180;c.zoom=10;c.updateProjectionMatrix();__ctl.target.set(%TX%,0,%TZ%);M.isoPose(c,__ctl.target);__ctl.update();c.updateMatrixWorld();c.matrixWorldInverse.copy(c.matrixWorld).invert();
const PV=c.projectionMatrix.clone().multiply(c.matrixWorldInverse).elements;
const MG=%MARGIN%;
const ndcIn=(x,y,z)=>{const nx=PV[0]*x+PV[4]*y+PV[8]*z+PV[12],ny=PV[1]*x+PV[5]*y+PV[9]*z+PV[13];return nx>-MG&&nx<MG&&ny>-MG&&ny<MG;};
const groups={bud:{p:[],n:[],c:[],k:[]},trawa:{p:[],n:[],c:[],k:[]},teren:{p:[],n:[],c:[],k:[],s:[]}};
const take=(o,g,extra)=>{o.updateMatrixWorld();const m=o.matrixWorld.elements,nm=new V();const geo=o.geometry,P=geo.attributes.position,N=geo.attributes.normal,C=geo.attributes.color,K=geo.attributes.mk,TC=geo.attributes.tc,SD=geo.attributes.sdi;const idx=geo.index?geo.index.array:null;const nt=idx?idx.length/3:P.count/3;
 const tw=(i)=>{const x=P.getX(i),y=P.getY(i),z=P.getZ(i);return [m[0]*x+m[4]*y+m[8]*z+m[12],m[1]*x+m[5]*y+m[9]*z+m[13],m[2]*x+m[6]*y+m[10]*z+m[14]];};
 const drawn=geo.drawRange; let t0=0,t1=nt; if(drawn&&drawn.count!==Infinity){t0=drawn.start/3|0;t1=Math.min(nt,(drawn.start+drawn.count)/3|0);}
 for(let t=t0;t<t1;t++){const ii=[0,1,2].map(j=>idx?idx[t*3+j]:t*3+j);const ws=ii.map(tw);
  // collapsed triangles (liveExtract) skip
  if(ws[0][0]===ws[1][0]&&ws[0][1]===ws[1][1]&&ws[0][2]===ws[1][2]&&ws[0][0]===ws[2][0]&&ws[0][2]===ws[2][2])continue;
  if(!ws.some(w=>ndcIn(w[0],w[1],w[2])))continue;
  for(let j=0;j<3;j++){const i=ii[j],w=ws[j];g.p.push(w[0],w[1],w[2]);nm.set(N.getX(i),N.getY(i),N.getZ(i)).transformDirection(o.matrixWorld);g.n.push(nm.x,nm.y,nm.z);
   if(C)g.c.push(C.getX(i),C.getY(i),C.getZ(i));else{const col=o.material.color||{r:1,g:1,b:1};g.c.push(col.r,col.g,col.b);}
   if(g.s){g.k.push(TC?TC.getX(i):3);g.s.push(SD?SD.getX(i):1,SD?SD.getY(i):0,SD?SD.getZ(i):0);}else g.k.push(K?K.getX(i):0);}
 }};
const vis=o=>{let p=o;while(p){if(!p.visible)return false;p=p.parent;}return true;};
let water=null,lines=[];const stats={};
__scene.traverse(o=>{if(!vis(o))return;const m=o.material;
 if(o.isMesh&&!o.isInstancedMesh&&(m===M.mat)){take(o,groups.bud);stats.bud=(stats.bud||0)+1;}
 else if(o.isMesh&&m===M.matDS){take(o,groups.trawa);stats.trawa=(stats.trawa||0)+1;}
 else if(o.isMesh&&o.geometry.attributes.tc){take(o,groups.teren);stats.teren=(stats.teren||0)+1;}
 else if(o.isMesh&&m.uniforms&&m.uniforms.tDist)water=o;
 else if(o.type==='LineSegments2'){o.updateMatrixWorld();const e=o.matrixWorld.elements;const S=o.geometry.attributes.instanceStart,E=o.geometry.attributes.instanceEnd;const tw=(x,y,z)=>[e[0]*x+e[4]*y+e[8]*z+e[12],e[1]*x+e[5]*y+e[9]*z+e[13],e[2]*x+e[6]*y+e[10]*z+e[14]];
   for(let i=0;i<S.count;i++){const a=tw(S.getX(i),S.getY(i),S.getZ(i)),b=tw(E.getX(i),E.getY(i),E.getZ(i));if(ndcIn(...a)||ndcIn(...b))lines.push(a[0],a[1],a[2],b[0],b[1],b[2]);}stats.lines=(stats.lines||0)+1;}
 else if(o.isMesh&&o.geometry.attributes.position.count>0&&!(m.map)){stats.other=(stats.other||[]);if(stats.other.length<30){o.geometry.computeBoundingBox();stats.other.push([m.type,o.geometry.attributes.position.count,o.geometry.boundingBox.min.toArray().map(Math.round),o.geometry.boundingBox.max.toArray().map(Math.round),o.userData.src||''])}}
});
const b64=(arr,T)=>{const a=new T(arr);const u=new Uint8Array(a.buffer);let s='';const CH=0x8000;for(let i=0;i<u.length;i+=CH)s+=String.fromCharCode.apply(null,u.subarray(i,i+CH));return btoa(s);};
const out={stats,cam:{pos:c.position.toArray(),quat:c.quaternion.toArray(),half:(c.top-c.bottom)/2/c.zoom,asp:W/H,tgt:__ctl.target.toArray()},g:{}};
for(const [k,g] of Object.entries(groups)){out.g[k]={n:g.p.length/3,p:b64(g.p,Float32Array),nn:b64(g.n,Float32Array),c:b64(g.c,Float32Array),k:b64(g.k,Float32Array),s:g.s?b64(g.s,Float32Array):null};}
out.lines=b64(lines,Float32Array);out.nl=lines.length/6;
// water distance texture crop
if(water){const img=water.material.uniforms.tDist.value.image;const cv=document.createElement('canvas');cv.width=img.width;cv.height=img.height;const cx=cv.getContext('2d');cx.drawImage(img,0,0);
 const uv=water.geometry.attributes.uv.array,pp=water.geometry.attributes.position.array;
 out.water={y:pp[1]+water.position.y,u0:uv[0],u1:uv[2],v0:uv[1],v1:uv[5],x0:pp[0],x1:pp[3],z0:pp[2],z1:pp[8],w:img.width,h:img.height,flipY:water.material.uniforms.tDist.value.flipY,png:cv.toDataURL('image/png'),un:Object.fromEntries(Object.entries(water.material.uniforms).filter(([k])=>k!='tDist').map(([k,v])=>[k,v.value&&v.value.isColor?[v.value.r,v.value.g,v.value.b]:(v.value&&v.value.toArray?v.value.toArray():v.value)]))};}
return JSON.stringify(out);})()
