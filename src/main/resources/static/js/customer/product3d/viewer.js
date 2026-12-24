import * as THREE from '../../vendor/three/three.module.min.js';

const COMPONENT_TYPES = {
  5120: Int8Array,
  5121: Uint8Array,
  5122: Int16Array,
  5123: Uint16Array,
  5125: Uint32Array,
  5126: Float32Array
};

const TYPE_COUNTS = {
  SCALAR: 1,
  VEC2: 2,
  VEC3: 3,
  VEC4: 4,
  MAT2: 4,
  MAT3: 9,
  MAT4: 16
};

export function isSafeModelUrl(rawUrl) {
  const trimmed = String(rawUrl || '').trim();
  if (!trimmed || trimmed.length > 1024) return false;
  try {
    const parsed = new URL(trimmed);
    if (parsed.protocol !== 'http:' && parsed.protocol !== 'https:') return false;
    if (!parsed.hostname) return false;
    const lowerPath = (parsed.pathname || '').toLowerCase();
    return lowerPath.endsWith('.glb') || lowerPath.endsWith('.gltf');
  } catch {
    return false;
  }
}

function decodeDataUri(uri) {
  const commaIndex = uri.indexOf(',');
  if (commaIndex < 0) throw new Error('Invalid data URI in glTF buffer');
  const meta = uri.slice(0, commaIndex);
  const data = uri.slice(commaIndex + 1);
  if (meta.includes(';base64')) {
    const bin = atob(data);
    const bytes = new Uint8Array(bin.length);
    for (let i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i);
    return bytes.buffer;
  }
  return new TextEncoder().encode(decodeURIComponent(data)).buffer;
}

async function loadGltfDocument(url) {
  const response = await fetch(url, { mode: 'cors' });
  if (!response.ok) {
    throw new Error(`Model fetch failed with HTTP ${response.status}`);
  }
  const arrayBuffer = await response.arrayBuffer();
  const headerView = new DataView(arrayBuffer);

  // Binary glTF (GLB): magic "glTF" = 0x46546C67
  if (arrayBuffer.byteLength >= 20 && headerView.getUint32(0, true) === 0x46546c67) {
    const version = headerView.getUint32(4, true);
    if (version !== 2) throw new Error(`Unsupported GLB version: ${version}`);
    let offset = 12;
    let json = null;
    let binChunk = null;
    while (offset + 8 <= arrayBuffer.byteLength) {
      const chunkLen = headerView.getUint32(offset, true);
      const chunkType = headerView.getUint32(offset + 4, true);
      offset += 8;
      if (offset + chunkLen > arrayBuffer.byteLength) break;
      if (chunkType === 0x4e4f534a) {
        const jsonBytes = new Uint8Array(arrayBuffer, offset, chunkLen);
        json = JSON.parse(new TextDecoder('utf-8').decode(jsonBytes));
      } else if (chunkType === 0x004e4942) {
        binChunk = arrayBuffer.slice(offset, offset + chunkLen);
      }
      offset += chunkLen;
    }
    if (!json) throw new Error('GLB file missing JSON chunk');
    return { json, binChunk, baseUrl: url };
  }

  const text = new TextDecoder('utf-8').decode(new Uint8Array(arrayBuffer));
  const json = JSON.parse(text);
  return { json, binChunk: null, baseUrl: url };
}

async function resolveBuffers(json, binChunk, baseUrl) {
  const buffers = json.buffers || [];
  return Promise.all(buffers.map(async (buf, idx) => {
    if (!buf.uri) {
      if (idx === 0 && binChunk) return binChunk;
      throw new Error(`Missing buffer data for buffer[${idx}]`);
    }
    if (buf.uri.startsWith('data:')) {
      return decodeDataUri(buf.uri);
    }
    const resolved = new URL(buf.uri, baseUrl).toString();
    const res = await fetch(resolved, { mode: 'cors' });
    if (!res.ok) throw new Error(`Buffer fetch failed: ${res.status}`);
    return res.arrayBuffer();
  }));
}

function readAccessor(json, buffers, accessorIndex) {
  const accessor = json.accessors?.[accessorIndex];
  if (!accessor || accessor.bufferView === undefined) return null;
  const view = json.bufferViews[accessor.bufferView];
  const buffer = buffers[view.buffer];
  const TypedArrayCtor = COMPONENT_TYPES[accessor.componentType];
  const itemSize = TYPE_COUNTS[accessor.type];
  if (!TypedArrayCtor || !itemSize) return null;

  const byteOffset = (view.byteOffset || 0) + (accessor.byteOffset || 0);
  const count = accessor.count;
  const bytesPerElem = TypedArrayCtor.BYTES_PER_ELEMENT;
  const stride = view.byteStride || 0;

  if (!stride || stride === itemSize * bytesPerElem) {
    const arr = new TypedArrayCtor(buffer, byteOffset, count * itemSize);
    return { array: new TypedArrayCtor(arr), itemSize, normalized: Boolean(accessor.normalized) };
  }

  const out = new TypedArrayCtor(count * itemSize);
  const dv = new DataView(buffer);
  for (let i = 0; i < count; i++) {
    const base = byteOffset + i * stride;
    for (let j = 0; j < itemSize; j++) {
      const pos = base + j * bytesPerElem;
      if (TypedArrayCtor === Float32Array) out[i * itemSize + j] = dv.getFloat32(pos, true);
      else if (TypedArrayCtor === Uint32Array) out[i * itemSize + j] = dv.getUint32(pos, true);
      else if (TypedArrayCtor === Uint16Array) out[i * itemSize + j] = dv.getUint16(pos, true);
      else if (TypedArrayCtor === Int16Array) out[i * itemSize + j] = dv.getInt16(pos, true);
      else if (TypedArrayCtor === Uint8Array) out[i * itemSize + j] = dv.getUint8(pos);
      else if (TypedArrayCtor === Int8Array) out[i * itemSize + j] = dv.getInt8(pos);
    }
  }
  return { array: out, itemSize, normalized: Boolean(accessor.normalized) };
}

async function resolveTexture(json, buffers, baseUrl, textureIndex, onUpdate) {
  const texDef = json.textures?.[textureIndex];
  if (!texDef || texDef.source === undefined) return null;
  const imgDef = json.images?.[texDef.source];
  if (!imgDef) return null;

  let srcUrl = null;
  let revoke = false;
  if (imgDef.uri) {
    srcUrl = imgDef.uri.startsWith('data:') ? imgDef.uri : new URL(imgDef.uri, baseUrl).toString();
  } else if (imgDef.bufferView !== undefined) {
    const view = json.bufferViews[imgDef.bufferView];
    const slice = new Uint8Array(buffers[view.buffer], view.byteOffset || 0, view.byteLength);
    const blob = new Blob([slice], { type: imgDef.mimeType || 'image/png' });
    srcUrl = URL.createObjectURL(blob);
    revoke = true;
  }
  if (!srcUrl) return null;

  return new Promise((resolve) => {
    const img = new Image();
    img.crossOrigin = 'anonymous';
    img.onload = () => {
      const texture = new THREE.Texture(img);
      texture.flipY = false;
      texture.colorSpace = THREE.SRGBColorSpace;
      texture.needsUpdate = true;
      if (revoke) URL.revokeObjectURL(srcUrl);
      if (onUpdate) onUpdate();
      resolve(texture);
    };
    img.onerror = () => {
      if (revoke) URL.revokeObjectURL(srcUrl);
      resolve(null);
    };
    img.src = srcUrl;
  });
}

async function buildSceneGroup(json, buffers, baseUrl, onUpdate) {
  const materials = await Promise.all((json.materials || []).map(async (matDef) => {
    const pbr = matDef.pbrMetallicRoughness || {};
    const factor = pbr.baseColorFactor || [1, 1, 1, 1];
    const mat = new THREE.MeshStandardMaterial({
      color: new THREE.Color(factor[0], factor[1], factor[2]),
      opacity: factor[3] ?? 1,
      transparent: matDef.alphaMode === 'BLEND' || (factor[3] ?? 1) < 0.999,
      roughness: pbr.roughnessFactor !== undefined ? pbr.roughnessFactor : 0.75,
      metalness: pbr.metallicFactor !== undefined ? pbr.metallicFactor : 0.1,
      side: matDef.doubleSided ? THREE.DoubleSide : THREE.FrontSide
    });
    if (pbr.baseColorTexture && pbr.baseColorTexture.index !== undefined) {
      const map = await resolveTexture(json, buffers, baseUrl, pbr.baseColorTexture.index, onUpdate);
      if (map) {
        mat.map = map;
        mat.needsUpdate = true;
      }
    }
    return mat;
  }));

  const defaultMaterial = new THREE.MeshStandardMaterial({ color: 0xd9d9d9, roughness: 0.7, metalness: 0.1 });

  function buildMesh(meshIndex) {
    const meshDef = json.meshes?.[meshIndex];
    const group = new THREE.Group();
    if (!meshDef || !meshDef.primitives) return group;

    for (const prim of meshDef.primitives) {
      if (prim.mode !== undefined && prim.mode !== 4) continue; // triangles only
      const pos = readAccessor(json, buffers, prim.attributes?.POSITION);
      if (!pos) continue;
      const geometry = new THREE.BufferGeometry();
      geometry.setAttribute('position', new THREE.BufferAttribute(pos.array, pos.itemSize, pos.normalized));

      if (prim.attributes.NORMAL !== undefined) {
        const norm = readAccessor(json, buffers, prim.attributes.NORMAL);
        if (norm) geometry.setAttribute('normal', new THREE.BufferAttribute(norm.array, norm.itemSize, norm.normalized));
      }
      if (prim.attributes.TEXCOORD_0 !== undefined) {
        const uv = readAccessor(json, buffers, prim.attributes.TEXCOORD_0);
        if (uv) geometry.setAttribute('uv', new THREE.BufferAttribute(uv.array, uv.itemSize, uv.normalized));
      }
      if (prim.indices !== undefined) {
        const idx = readAccessor(json, buffers, prim.indices);
        if (idx) geometry.setIndex(new THREE.BufferAttribute(idx.array, 1));
      }
      if (!geometry.getAttribute('normal')) {
        geometry.computeVertexNormals();
      }
      const material = prim.material !== undefined ? (materials[prim.material] || defaultMaterial) : defaultMaterial;
      group.add(new THREE.Mesh(geometry, material));
    }
    return group;
  }

  function buildNode(nodeIndex) {
    const nodeDef = json.nodes?.[nodeIndex];
    const obj = new THREE.Group();
    if (!nodeDef) return obj;

    if (nodeDef.matrix && nodeDef.matrix.length === 16) {
      const m = new THREE.Matrix4().fromArray(nodeDef.matrix);
      m.decompose(obj.position, obj.quaternion, obj.scale);
    } else {
      if (nodeDef.translation) obj.position.fromArray(nodeDef.translation);
      if (nodeDef.rotation) obj.quaternion.fromArray(nodeDef.rotation);
      if (nodeDef.scale) obj.scale.fromArray(nodeDef.scale);
    }
    if (nodeDef.mesh !== undefined) {
      obj.add(buildMesh(nodeDef.mesh));
    }
    for (const childIndex of nodeDef.children || []) {
      obj.add(buildNode(childIndex));
    }
    return obj;
  }

  const root = new THREE.Group();
  const sceneIndex = json.scene ?? 0;
  const sceneDef = json.scenes?.[sceneIndex];
  const nodeIndices = sceneDef?.nodes || (json.nodes ? json.nodes.map((_, i) => i) : []);
  for (const ni of nodeIndices) {
    root.add(buildNode(ni));
  }
  return root;
}

export async function mount(canvas, modelUrl) {
  if (!isSafeModelUrl(modelUrl)) {
    throw new Error('Unsafe or unsupported 3D model URL');
  }

  const renderer = new THREE.WebGLRenderer({ canvas, antialias: true, alpha: true });
  renderer.outputColorSpace = THREE.SRGBColorSpace;
  const scene = new THREE.Scene();
  const camera = new THREE.PerspectiveCamera(32, 1, 0.05, 1000);

  const hemi = new THREE.HemisphereLight(0xffffff, 0xe5e7eb, 1.35);
  scene.add(hemi);
  const key = new THREE.DirectionalLight(0xffffff, 1.25);
  key.position.set(4, 6, 5);
  scene.add(key);
  const fill = new THREE.DirectionalLight(0xffffff, 0.65);
  fill.position.set(-4, 2, -4);
  scene.add(fill);

  let yaw = -0.55;
  let pitch = 0.22;
  let zoom = 1;
  let baseDistance = 3.2;

  function draw() {
    const d = baseDistance / zoom;
    camera.position.set(
      d * Math.sin(yaw) * Math.cos(pitch),
      d * Math.sin(pitch),
      d * Math.cos(yaw) * Math.cos(pitch)
    );
    camera.lookAt(0, 0, 0);
    renderer.render(scene, camera);
  }

  const { json, binChunk, baseUrl } = await loadGltfDocument(modelUrl);
  const buffers = await resolveBuffers(json, binChunk, baseUrl);
  const modelRoot = await buildSceneGroup(json, buffers, baseUrl, draw);

  const box = new THREE.Box3().setFromObject(modelRoot);
  if (box.isEmpty()) {
    throw new Error('Loaded 3D model contains no renderable geometry');
  }
  const size = new THREE.Vector3();
  const center = new THREE.Vector3();
  box.getSize(size);
  box.getCenter(center);
  const maxDim = Math.max(size.x, size.y, size.z) || 1;
  const scale = 2.0 / maxDim;
  modelRoot.scale.multiplyScalar(scale);
  modelRoot.position.sub(center.multiplyScalar(scale));
  scene.add(modelRoot);

  function resize() {
    const { clientWidth: width, clientHeight: height } = canvas;
    if (!width || !height) return;
    renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
    renderer.setSize(width, height, false);
    camera.aspect = width / height;
    camera.updateProjectionMatrix();
    baseDistance = Math.max(3.1, 3.6 / Math.min(camera.aspect, 1));
    draw();
  }

  function move(dx, dy, scaleFactor = 1) {
    yaw += dx;
    pitch = Math.max(-1.45, Math.min(1.45, pitch + dy));
    zoom = Math.max(0.55, Math.min(2.4, zoom * scaleFactor));
    draw();
  }

  const pointers = new Map();
  function pinchDistance() {
    const [a, b] = pointers.values();
    return Math.max(1, Math.hypot(a.clientX - b.clientX, a.clientY - b.clientY));
  }

  canvas.onpointerdown = (e) => {
    canvas.setPointerCapture(e.pointerId);
    pointers.set(e.pointerId, e);
  };
  canvas.onlostpointercapture = (e) => pointers.delete(e.pointerId);
  canvas.onpointermove = (e) => {
    const prev = pointers.get(e.pointerId);
    if (!prev) return;
    const prevSpan = pointers.size === 2 && pinchDistance();
    pointers.set(e.pointerId, e);
    if (prevSpan) move(0, 0, pinchDistance() / prevSpan);
    else move((prev.clientX - e.clientX) * 0.009, (e.clientY - prev.clientY) * 0.009);
  };
  canvas.onwheel = (e) => {
    e.preventDefault();
    move(0, 0, Math.exp(-e.deltaY * 0.001));
  };
  canvas.onkeydown = (e) => {
    const map = {
      ArrowLeft: [0.1, 0, 1],
      ArrowRight: [-0.1, 0, 1],
      ArrowUp: [0, 0.1, 1],
      ArrowDown: [0, -0.1, 1],
      '+': [0, 0, 1.1],
      '-': [0, 0, 0.9]
    };
    const delta = map[e.key];
    if (delta) {
      e.preventDefault();
      move(...delta);
    }
  };

  new ResizeObserver(resize).observe(canvas);
  resize();
}
