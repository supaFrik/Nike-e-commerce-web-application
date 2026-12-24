import * as THREE from '../../vendor/three/three.module.min.js';
import { phantomPrints } from './prints.js';

export function createPhantom(render) {
  const T=THREE, V=T.Vector3, root=new T.Group()
  const {sin,cos,PI,max,min,sqrt,abs,pow}=Math, half=PI/2
  function mesh(g,m) {
    const obj=new T.Mesh(g,m)
    obj.castShadow=obj.receiveShadow=true
    root.add(obj)
    return obj
  }
  function surface(n,k,point,m) {
    const pos=[],uv=[],index=[],g=new T.BufferGeometry()
    for(let i=0;i<=n;i++) for(let j=0;j<=k;j++){
      const u=i/n,v=j/k,[x,y,z,a=u,b=v]=point(u,v)
      pos.push(x,y,z)
      uv.push(a,b)
      const p=i*(k+1)+j
      if(i*j)index.push(p-k-2,p-k-1,p,p-k-2,p,p-1)
    }
    g.setAttribute('position',new T.Float32BufferAttribute(pos,3))
    g.setAttribute('uv',new T.Float32BufferAttribute(uv,2))
    g.setIndex(index)
    g.computeVertexNormals()
    return mesh(g,m)
  }
  function path(points,r,m) {
    const curve=new T.CatmullRomCurve3(points.map(p=>new V(...p)))
    return mesh(new T.TubeGeometry(curve,points.length*3,r,8,false),m)
  }
  function weave(freq,spots=false){
    const data=new Uint8Array(512*512*4)
    let seed=123
    for(let i=0;i<data.length;i+=4){
      const x=i/4%512,y=Math.floor(i/2048)
      seed=seed*16807%2147483647
      const c=spots?(seed%575<3?19:248):130+48*sin(freq*PI*(x+.5*sin(y)) /256)*cos(freq*PI*y/256)+seed%56
      data.set([c,c,c,255],i)
    }
    const t=new T.DataTexture(data,512,512)
    t.wrapS=t.wrapT=T.RepeatWrapping
    t.generateMipmaps=true
    t.minFilter=T.LinearMipmapLinearFilter
    t.magFilter=T.LinearFilter
    t.needsUpdate=true
    return t
  }
  const grain=weave(108),knit=weave(58),dots=weave(0,true)
  grain.repeat.set(2.6,1.04)
  knit.repeat.set(3,1)
  dots.repeat.set(1.75,.72)
  const maps=phantomPrints.map(url=>{
    const t=new T.TextureLoader().load(url,render)
    t.colorSpace=T.SRGBColorSpace
    t.anisotropy=8
    return t
  })
  const mat=(color,options={})=>new T.MeshStandardMaterial({color,side:T.DoubleSide,roughness:.77,...options})
  const white=mat(0xfaf9f8)
  for(const t of maps.slice(3)){
    t.wrapS=t.wrapT=T.RepeatWrapping
    t.repeat.set(6,1.1)
  }
  maps[4].colorSpace=T.NoColorSpace
  const sock=new T.MeshPhysicalMaterial({side:T.DoubleSide,color:0xfffef9,roughness:.92,sheen:.26,sheenColor:0xfff8ed,sheenRoughness:.87,map:maps[3],bumpMap:maps[4],bumpScale:1.45})
  const lining=mat(0xe0d6c3),black=mat(0x211e22),rubber=mat(0xf2f2f4,{map:dots})
  const pink=mat(0xff69b7,{roughness:.49,vertexColors:true}),coral=mat(0xff511b,{vertexColors:true})
  // Stations from toe to heel in the 700-unit profile, height above turf.
  const stations=[
    // x, half breadth, crown, lateral welt, tread, centre offset, medial welt, foam bottom
    [0,0,89,88,84,-34,88,88],[2,18,99,86,70,-32,86,83],
    [8,33,109,81,58,-29,85,79],[21,51,119,73,49,-26,83,73],
    [45,73,128,64,39,-21,78,64],[90,96,138,48,26,-16,69,48],
    [135,108,148,32,17,-15,60,32],[180,114,163,40,14,-12,56,40],
    [204,114,174,35,13,-9,56,35],[232,110,187,29,13,-6,53,29],
    [253,107,195,35,13,-5,36,25],[292,101,210,39,13,-4,35,20],
    [355,96,235,45,19,-2,41,23],[406,93,256,52,23,-1,48,26],
    [475,92,246,58,19,-2,55,32],[542,94,239,64,14,-1,61,37],
    [590,93,248,71,13,-1,72,41],[628,86,252,77,13,-3,72,46],
    [650,78,246,68,13,-3,71,40],[672,62,210,68,13,-2,71,39],
    [688,43,174,72,13,-2,71,40],[697,22,132,76,14,-2,76,42],
    [700,0,78,77,15,-2,77,42]]
  function profile(x){
    let i=1
    while(i<stations.length-1&&stations[i][0]<x)i++
    const a=stations[i-1],b=stations[i],c=stations[max(0,i-2)],d=stations[min(stations.length-1,i+1)]
    const h=b[0]-a[0],t=(x-a[0])/h
    return a.map((v,j)=>v+(b[j]-v)*t*t*(3-2*t)+h*t*(1-t)*((1-t)*(b[j]-c[j])/(b[0]-c[0])-t*(d[j]-v)/(d[0]-a[0])))
  }
  const smooth=t=>{t=min(1,max(0,t));return t*t*(3-2*t)}
  const opening=x=>.72*sqrt(max(0,1-((x-530)/128)**2))
  function upper(x,t,lift=0){
    const [,w,h,outer,,z,inner]=profile(x),s=sin(t),c=max(0,cos(t))
    const b=t<0?inner:outer
    const shift=10*smooth((x-140)/110)*(1-smooth((x-380)/110))
    // Broader toe box, higher medial arch and a narrower heel cup.
    const ball=Math.exp(-(((x-152)/135)**2))
    const arch=Math.exp(-(((x-371)/106)**2))
    const heel=smooth((x-505)/130)
    const y=b+(h-b)*pow(c,.82-.16*ball+.11*heel)+lift*c
    const cross=z+s*(w*(.977+.06*c)-c*(heel*6+(t<0?12:3)*arch)+lift)+shift*c*c
    const edge=abs(cross+2+41*smooth((y-125)/116))-19
    const overlay=.67*smooth((x-631)/10)*smooth(1-edge)
    return [x+overlay,y,cross]
  }
  const fabric=[]
  for(const side of [1,-1]){
    const print=maps[side===1?0:1]
    const skin=new T.MeshPhysicalMaterial({side:T.DoubleSide,map:print,bumpMap:grain,
      bumpScale:1.6,roughness:.65,roughnessMap:grain,clearcoat:.14,clearcoatRoughness:.46})
    const shell=surface(700,78,(u,v)=>{
      const x=u*700,t=side*(opening(x)+(half-opening(x))*v)
      return [...upper(x,t),x/700,abs(t)/half]
    },skin)
    fabric.push(shell)
    // The rubber wraps over the nose and narrows under the instep.
    const edge=[[0,-2],[.035,.4],[.1,1.4],[.8,1.8],[.97,1.4],[1,1]]
    const lip=[[0,1],[.035,1.9],[.15,2.8],[.65,3.2],[.88,2],[.98,0],[1,-3]]
    for(const [curve,material] of [[edge,white],[lip,rubber]]){
      let length=0,last=0
      surface(700,curve.length-1,(u,v)=>{
        const [x,w,,outer,f,z,inner,split]=profile(700*u)
        const [r,a]=curve[Math.round(v*(curve.length-1))]
        const b=side>0?outer:inner
        const joint=min(b-.4,split+(side<0?(inner-outer)*(1-smooth((x-232)/40)):0))
        const y=curve===edge?b+(joint-b)*r:joint+(f-joint)*r
        const arch=side<0?36*Math.exp(-(((x-387)/98)**2)):0
        const width=curve===edge&&v===0 ? .977*w : w+a*min(w/22,1)-arch*smooth((b-y)/(b-f))
        const strip=curve===edge&&v===0 ? upper(x,side*half)[0] : x
        // Arc length keeps the flecks round around the heel and toe.
        if(v===0){
          length+=Math.hypot(x===0?0:1,width-last)
          last=width
        }
        return [strip,y,z+side*width,side*length/700,y/245]
      },material)
    }
  }
  const outsole=surface(350,56,(u,v)=>{
    const [x,w,,,f,z]=profile(u*700)
    const arch=36*Math.exp(-(((x-387)/98)**2))
    return [x,f+1.4*sin(v*PI),z+(2*v-1)*(w-3*min(w/22,1))+arch*(1-v)]
  },rubber.clone())
  // Contoured knit rim, rolled lip and lining.
  function cuff(a,v,depth=0){
    const c=cos(a),s=sin(a)
    const p=upper(530+128*c,.72*s)
    const peak=pow(max(0,-c),6)
    const q=[534+104*c,259+36*peak+33*max(0,c)**2-8*s,-5+65*s*(1-.30*peak)-6*peak]
    const fold=sin(v*PI)*(.98*sin(10*v+4*a+sin(6*a))+.7*sin(19*v-7*a)+.32*cos(32*v+14*a)-1.25)
    return [p[0]+(q[0]-p[0])*v+c*(fold+depth),p[1]+(q[1]-p[1])*v+sin(v*PI)*sin(a*6+v*4),p[2]+(q[2]-p[2])*v+s*(fold+depth)]
  }
  surface(610,58,(u,v)=>cuff(u*2*PI,v,.14*sin(2*PI*u*192)),sock)
  for(const v of [0,.954,1])path(Array.from({length:161},(_,i)=>cuff(i*PI/80,v)),v===1?2.5:1.95,sock)
  surface(192,32,(u,v)=>{
    const a=u*2*PI,[x,y,z]=cuff(a,1,-2)
    return [x-(7*smooth(v*5)+3*sin(v*PI))*cos(a),y*(1-v)+87*v,z-(7*smooth(v*5)+3*sin(v*PI))*sin(a)]
  },lining)
  surface(96,10,(u,v)=>[534+114*v*cos(2*PI*u),89,-5+71*v*sin(2*PI*u),.49+.56*v*cos(2*PI*u),.5-.51*v*sin(2*PI*u)],mat(0xffffff,{map:maps[2],emissiveMap:maps[2],emissive:0x777777}))
  // Eye positions measured on the top and lateral views.
  const outside=[[235,.81],[260,1.035],[309,1.005],[354,1.025],[400,.97],[445,.98]]
  const inside=[[194,.28],[201,.026],[251,-.245],[306,-.445],[370,-.58],[428,-.79]]
  const tongueLeft=[[244,.025],[298,-.24],[355,-.45],[395,-.53]]
  const tongueRight=[[281,.756],[326,.745],[373,.717],[421,.83]]
  // Batch the raised yarns and lockstitches into a single draw call.
  const threads=[],indices=[]
  function thread(points,r){
    const offset=threads.length/3
    const tube=new T.TubeGeometry(new T.CatmullRomCurve3(points.map(p=>new V(...p))),points.length,r,5,false)
    threads.push(...tube.attributes.position.array)
    for(const i of tube.index.array)indices.push(offset+i)
  }
  const runs=[]
  const lace=mat(0xf5f4fe,{bumpMap:knit,bumpScale:1.65,roughness:.85})
  const hole=mat(0xada3a7),rim=mat(0xe6e1e7)
  for(const [x,t] of [...outside,...inside,...tongueLeft,...tongueRight]){
    surface(24,6,(u,v)=>{
      const a=u*PI*2
      return upper(x+4.7*cos(a)*v,t+.029*sin(a)*v,1.7)
    },hole)
    path(Array.from({length:25},(_,i)=>upper(x+4.97*cos(i*PI/12),t+.030*sin(i*PI/12),1.7)),.81,rim)
  }
  function strap([x,a],[y,b],bend,lift){
    function braid(u,v,extra=0){
      const r=v*2*PI,s=sin(PI*u)
      const dx=x+(y-x)*u+bend*s+5.25*cos(r)
      const t=a+(b-a)*u+.018*sin(u*2*PI)
      const height=extra+4.58*s**.12+lift*s+1.8*sin(r)+.26*sin(3*r)-1.1

      return upper(dx,t,height)
    }
    surface(80,24,(u,v)=>{
      if(v===.25&&Math.round(u*80)%4===0)runs.push(braid(u,v,-lift*sin(PI*u)-5))
      return [...braid(u,v),u*.24,v*.115]
    },lace)
    for(let j=0;j<11;j++){
      thread(Array.from({length:105},(_,i)=>{
        const u=i/104,twist=2*PI*(u*19+j*.46)
        return braid(u,.061+j*.0375+.007*cos(twist),.08+.13*sin(twist))
      }),.17)
    }
  }
  strap(inside[0],outside[0],-6,2.5)
  for(let i=0;i<4;i++){
    strap(inside[i+1],tongueRight[i],-7-i,2.5)
    strap(tongueLeft[i],outside[i+1],-8,6.7)
  }
  strap(inside[5],outside[5],-43,8)
  strap([422,-.79],[438,.98],-45,10)
  function tongue(u,v){
    const x=193+209*u
    const a=.27-.93*u**.78,b=.42+.40*sin(PI*u*.85)**.42
    return upper(x,a+(b-a)*v,1.04+1.03*sin(PI*v))
  }
  fabric.push(surface(125,72,(u,v)=>[...tongue(u,v),u*.36,v],sock.clone()))
  // Bake local contact shading under the laces and between the studs.
  function shadeSurface(panel,samples,radius,strength){
    const g=panel.geometry,p=g.attributes.position
    const values=new Float32Array(p.count*3).fill(1)
    for(let i=0;i<p.count;i++){
      const x=p.getX(i),y=p.getY(i),z=p.getZ(i)
      if(samples===runs&&(x<174||x>465||y<102))continue
      let d=1500
      for(const [a,b,c] of samples){
        if(abs(a-x)<32)d=min(d,(x-a)**2+(y-b)**2+(z-c)**2)
      }
      const ao=1-strength*Math.exp(-d/radius)
      values.fill(ao,i*3,i*3+3)
    }
    g.setAttribute('color',new T.BufferAttribute(values,3))
    panel.material.vertexColors=true
  }
  for(const panel of fabric)shadeSurface(panel,runs,109,.33)
  for(const v of [0,1])path(Array.from({length:80},(_,i)=>tongue(i/79,v)),.8,rim)
  for(const v of [.026,.974])for(let i=0;i<40;i++){
    thread([0,.37,.74].map(f=>{
      const p=tongue((i+f)/40,v)
      p[1]+=.24+.32*sin(f*PI/.74)
      return p
    }),.38)
  }
  for(let i=0;i<145;i++){
    thread([0,.4,.8].map(f=>cuff((i+f)*2*PI/145,.055+.022*sin(f*PI/.8),.55)),.48)
  }
  const yarn=new T.BufferGeometry()
  yarn.setAttribute('position',new T.Float32BufferAttribute(threads,3))
  yarn.setIndex(indices)
  yarn.computeVertexNormals()
  mesh(yarn,mat(0xfffbfc,{roughness:.91}))
  // Swept check on the front of the knit collar.
  const innerCheck=new T.CubicBezierCurve(new T.Vector2(3.83,.75),new T.Vector2(3.22,.49),new T.Vector2(3.01,.38),new T.Vector2(3.05,.65))
  const outerCheck=new T.CubicBezierCurve(new T.Vector2(3.83,.75),new T.Vector2(3.11,.31),new T.Vector2(2.77,.13),new T.Vector2(3.05,.65))
  surface(64,9,(u,v)=>{
    const uv=innerCheck.getPoint(u).lerp(outerCheck.getPoint(u),v)
    return cuff(uv.x,uv.y,.78)
  },black)
  // Rounded, tapered fins curve around the ball of the foot.
  const ridgeTones=[]
  for(let i=0;i<=44;i++)for(let j=0;j<=10;j++){
    const brightness=1+sin(i*PI/44)**.5*(.13*sin(j*PI/10)-.29*sin(2*PI*j/10))
    ridgeTones.push(brightness,brightness,brightness)
  }
  const ridgeColor=new T.Float32BufferAttribute(ridgeTones,3)
  function fin(x,a,b,m,width=4.36){
    if(b<=a)return
    const ridge=surface(44,10,(u,v)=>{
      const t=a+(b-a)*u,s=sin(PI*u)**.59
      const sweep=min(1,x/80)*(40*sin(t)**2-29*sin(t))
      const dx=x+sweep+width*s*cos(v*PI)
      return upper(dx,t,(2.2+.86*smooth((x-125)/80))*s*sin(v*PI)**2*(.64+.76*v)-.09)
    },m)
    ridge.geometry.setAttribute("color",ridgeColor)
  }
  for(let i=0;i<36;i++){
    const x=14+11.45*i,k=min(1,i/15)
    const start=-1.22-.19*k+.36*smooth((x-215)/130)
    const end=1.22+.197*k-.171*smooth((x-136)/85)
    if(x<182)fin(x,start,end,pink)
    else {
      if(x<334)fin(x,start,-.52-.285*smooth((x-180)/130),pink)
      fin(x,1.003+.076*smooth((x-220)/135),end+.021*sin(i*1.7)+.052*smooth((x-300)/120),pink)
    }
    if(i>10&&i<26){
      const f=(i-11)/14
      fin(x,-.018-.74*f-.47*sin(PI*f)**.58,.02-.73*f,coral,2.3)
    }
  }
  // Individual chevron studs follow the arced forefoot rows and heel recess.
  const studs=[]
  const lug=mat(0xfbfaf9,{map:dots,vertexColors:true})
  function stud(x,z,angle,radius=1){
    const f=profile(x)[4]
    studs.push([x,f,z])
    const ring=[[3,1.26],[1.3,1.13],[-2,1.05],[-10,.88],[-12.6,.71],[-13,.59],[-13,.21],[-12.6,.16],[-12.6,0]]
    const piece=surface(20,8,(u,v)=>{
      const [h,scale]=ring[Math.round(v*8)]
      const a=2*PI*u,r=(1+.095*cos(a*3)+.092*cos(a*4))*scale*radius
      const dx=8.25*r*cos(a),dz=13.15*r*sin(a)
      const px=x+dx*cos(angle)-dz*sin(angle),pz=z+dx*sin(angle)+dz*cos(angle)
      const y=profile(max(0,min(700,px)))[4]+h*(x<202 ? .65+.35*min(1,Math.hypot(x-121,z+18)/88):1)
      return [px,y,pz,(px+.5*y)/700,(pz+.6*y)/245]
    },lug)
    const tones=[.59,.65,.74,.96,1,.98,.98,.83,.91]
    const color=new Float32Array(piece.geometry.attributes.position.count*3)
    for(let i=0;i<color.length;i++)color[i]=tones[Math.floor(i/3)%tones.length]
    piece.geometry.setAttribute('color',new T.BufferAttribute(color,3))
  }
  // Centres digitised from the outsole photo, in the 1100 px reference crop.
  const rows=[
    [[88,248],[130,206],[190,177],[265,154],[318,133],[383,130],[444,135],[487,141],[523,146],[556,153],[594,161],[638,171],[689,180],[740,179],[791,178],[836,174],[882,174],[926,178],[980,191],[1009,212]],
    [[62,289],[135,258],[174,219],[233,225],[267,195],[310,181],[355,157],[414,164],[466,169],[509,177],[543,179],[578,185],[618,196],[664,212],[714,222],[763,221],[813,223],[859,216],[906,217],[961,209],[1034,243]],
    [[111,288],[215,279],[286,252],[335,230],[386,213],[440,210],[487,219],[525,225],[556,218],[596,223],[637,242],[688,257],[737,264],[790,280],[836,279],[941,260],[996,254],[1023,285],[1047,315]],
    [[60,340],[170,301],[265,315],[345,287],[401,273],[452,265],[495,282],[532,277],[570,268],[612,276],[658,291],[922,314],[985,310],[1019,337]],
    [[103,363],[157,359],[220,357],[316,340],[395,326],[447,324],[488,339],[533,321],[577,317],[621,313],[673,331],[719,325],[756,350],[800,355],[842,347],[914,364],[963,355],[999,395]],
    [[135,405],[195,411],[266,425],[331,431],[379,413],[425,378],[466,387],[534,357],[632,346],[752,380],[840,420],[880,386],[915,429],[958,414]]
  ]
  for(const row of rows)for(const [u,v] of row){
    const x=max(29,min(675,(u-42)/1.45)),[,w,,,,off]=profile(x)
    const arch=36*Math.exp(-(((x-387)/98)**2))
    const edge=17+12*(1-smooth((x-20)/65))+6*smooth((x-610)/65)
    const z=max(off-w+edge+arch,min(off+w-edge,(285-v)/1.45))
    if(x>417&&x<618&&z<13&&z>-(x-410)*.21-12)continue
    const pivot=x<204
    const angle=pivot?Math.atan2(z+19,x-122)+half:.36+.29*sin(z+x*.04)
    if(!studs.some(([a,,b])=>(a-x)**2+(b-z)**2<18**2))stud(x,z,angle,pivot ? 1.02 : .96)
  }
  shadeSurface(outsole,studs,200,.43)
  const mark=new T.Shape()
  mark.moveTo(0,0)
  mark.lineTo(131,-14)
  mark.bezierCurveTo(152,-16,151,-2,140,14)
  mark.bezierCurveTo(183,-14,177,-53,133,-40)
  mark.lineTo(0,0)
  for(const [scale,depth,m] of [[1.08,1.7,white],[1,2.6,black]]){
    const logo=new T.ShapeGeometry(mark,44)
    const points=logo.attributes.position
    for(let i=0;i<points.count;i++){
      const x=531+(points.getX(i)-100)*scale
      points.setXYZ(i,x,profile(x)[4]-depth,(points.getY(i)+12)*scale-11)
    }
    logo.computeVertexNormals()
    mesh(logo,m)
    if(m===black)path(mark.getPoints(48).map(p=>[431+p.x,profile(431+p.x)[4]-2.2,p.y+1]),2,white)
  }
  root.userData.contacts=studs
  return root
}
