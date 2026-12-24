import * as THREE from '../../vendor/three/three.module.min.js';
import { createPhantom } from './model.js';

export function mount(canvas) {
  const renderer=new THREE.WebGLRenderer({canvas,antialias:true,alpha:true})
  renderer.shadowMap.enabled=true
  renderer.shadowMap.type=THREE.PCFSoftShadowMap
  renderer.shadowMap.autoUpdate=false
  renderer.shadowMap.needsUpdate=true
  const scene=new THREE.Scene(),camera=new THREE.PerspectiveCamera(24,1,1,6000)
  const boot=createPhantom(draw)
  boot.position.set(-350,-143,0)
  scene.add(boot)
  // Linear HDR softboxes for diffuse fill and roughness-dependent highlights.
  const studio=new THREE.Scene()
  studio.background=new THREE.Color(.23,.23,.25)
  function panel(x,y,z,w,h,power){
    const box=new THREE.Mesh(new THREE.PlaneGeometry(w,h),
      new THREE.MeshBasicMaterial({color:new THREE.Color(power,power,power),side:THREE.DoubleSide}))
    box.position.set(x,y,z)
    box.lookAt(0,0,0)
    studio.add(box)
  }
  panel(-3,6,2,8,5,1.51)
  panel(5,3,-3,3,8,1.82)
  panel(-5,1,-4,2,7,1.7)
  panel(2,1,6,7,1.4,2.12)
  panel(0,-5,0,7,6,.51)
  const pmrem=new THREE.PMREMGenerator(renderer)
  scene.environment=pmrem.fromScene(studio,.035).texture
  pmrem.dispose()
  for(const box of studio.children){
    box.geometry.dispose()
    box.material.dispose()
  }
  function light(x,y,z,power){
    const l=new THREE.DirectionalLight(0xffffff,power)
    l.position.set(x,y,z).normalize().multiplyScalar(850)
    scene.add(l)
    return l
  }
  const key=light(-3,7,4,1.05)
  key.castShadow=true
  Object.assign(key.shadow.camera,{left:-398,right:398,top:305,bottom:-305,near:380,far:1350})
  key.shadow.camera.updateProjectionMatrix()
  key.shadow.mapSize.set(2048,2048)
  key.shadow.normalBias=0
  key.shadow.bias=-.00066
  light(1,1.6,-4,.87)
  light(4,1.7,2,.35)
  light(-3,-4,-1,.59)
  // Soft, layered contact shadow beneath the two weight-bearing pads.
  const shade=document.createElement('canvas')
  shade.width=1024
  shade.height=416
  const ctx=shade.getContext('2d')
  ctx.fillStyle='rgba(23,17,20,.68)'
  ctx.filter='blur(17px)'
  ctx.beginPath()
  ctx.ellipse(338,198,186,118,0,0,2*Math.PI)
  ctx.ellipse(769,208,139,98,0,0,2*Math.PI)
  ctx.fill()
  for(const [blur,opacity,radius] of [[30,.24,41],[10,.42,21],[5,.53,13]]){
    ctx.filter='blur('+blur+'px)'
    ctx.fillStyle='rgba(27,22,25,'+opacity+')'
    ctx.beginPath()
    for(const [x,y,z] of boot.userData.contacts){
      const r=radius*Math.exp(-(y-13)/(.65*blur+6))
      const u=512+(x-350)*1024/876
      const v=208+z*416/352
      ctx.moveTo(u+r,v)
      ctx.ellipse(u,v,r,r*1.21,0,0,2*Math.PI)
    }
    ctx.fill('nonzero')
  }
  const shadow=new THREE.Mesh(new THREE.PlaneGeometry(876,352),new THREE.MeshBasicMaterial({
    map:new THREE.CanvasTexture(shade),transparent:true,depthWrite:false
  }))
  function aimShadow(yaw,pitch){
    shadow.visible=pitch>-.03
    shadow.rotation.x=-Math.PI/2+Math.max(0,.085-pitch)*Math.cos(yaw)
  }
  shadow.position.set(0,-144,0)
  scene.add(shadow)
  let yaw=-.64,pitch=.205,zoom=1
  function draw(){
    const d=Math.max(1380,2070/camera.aspect)/zoom
    camera.position.set(d*Math.sin(yaw)*Math.cos(pitch),d*Math.sin(pitch),d*Math.cos(yaw)*Math.cos(pitch))
    aimShadow(yaw,pitch)
    camera.lookAt(0,0,0)
    renderer.render(scene,camera)
  }
  function resize(){
    const {clientWidth:width,clientHeight:height}=canvas
    if(!width||!height)return
    renderer.setPixelRatio(Math.min(devicePixelRatio,2))
    renderer.setSize(width,height,false)
    camera.aspect=width/height
    camera.updateProjectionMatrix()
    draw()
  }
  function move(x,y,k=1){
    yaw+=x
    pitch=Math.max(-1.5707,Math.min(1.5707,pitch+y))
    zoom=Math.max(.6,Math.min(2.15,zoom*k))
    draw()
  }
  const fingers=new Map()
  function distance(){
    const [a,b]=fingers.values()
    return Math.max(1,Math.hypot(a.clientX-b.clientX,a.clientY-b.clientY))
  }
  canvas.onpointerdown=e=>{
    canvas.setPointerCapture(e.pointerId)
    fingers.set(e.pointerId,e)
  }
  canvas.onlostpointercapture=e=>fingers.delete(e.pointerId)
  canvas.onpointermove=e=>{
    const old=fingers.get(e.pointerId)
    if(!old)return
    const span=fingers.size===2&&distance()
    fingers.set(e.pointerId,e)
    if(span)move(0,0,distance()/span)
    else move((old.clientX-e.clientX)*.009,(e.clientY-old.clientY)*.009)
  }
  canvas.onwheel=e=>{e.preventDefault();move(0,0,Math.exp(-e.deltaY*.001))}
  canvas.onkeydown=e=>{
    const args={ArrowLeft:[.1,0],ArrowRight:[-.1,0],ArrowUp:[0,.1],ArrowDown:[0,-.1],'+':[0,0,1.1],'-':[0,0,.9]}[e.key]
    if(args){e.preventDefault();move(...args)}
  }
  new ResizeObserver(resize).observe(canvas)
  resize()
}
