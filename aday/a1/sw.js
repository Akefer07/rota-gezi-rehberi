/* ROTA uygulaması: çevrimdışı çalışma ve kendiliğinden güncelleme.
   Her yayında SURUM değişir; telefon yeni dosyayı görünce siteyi arka planda indirir, sayfa kendini yeniler. */
const SURUM="38-e0793301",KABUK="rota-kabuk-"+SURUM,KALICI={foto:["rota-foto",350],harita:["rota-harita",900],yol:["rota-yol",150],ek:["rota-ek",40]};
const EV=new URL("./",self.location).href,YAKIN=["manifest.json","simge/simge-192.png","simge/simge-512.png","simge/elma-180.png"],UZAK=["https://cdn.jsdelivr.net/npm/maplibre-gl@5.6.0/dist/maplibre-gl.js","https://cdn.jsdelivr.net/npm/maplibre-gl@5.6.0/dist/maplibre-gl.css"];
self.addEventListener("install",e=>e.waitUntil((async()=>{const k=await caches.open(KABUK),r=await fetch(EV,{cache:"reload"});if(!r.ok)throw Error("sayfa gelmedi");
  /* dağıtım sırasında eski sayfa gelirse kurulum iptal olur, bir sonraki açılışta yeniden denenir */
  if(!(await r.clone().text()).includes('ROTA_SURUM="'+SURUM+'"'))throw Error("sayfa daha güncellenmemiş");
  await k.put(EV,r);await Promise.allSettled(YAKIN.map(async y=>{const z=await fetch(y,{cache:"no-cache"});if(z.ok)await k.put(new URL(y,EV).href,z);}));
  const u=await caches.open(KALICI.ek[0]);await Promise.allSettled(UZAK.map(async y=>{if(await u.match(y))return;const z=await fetch(y,{mode:"cors",credentials:"omit"});if(z.ok)await u.put(y,z);}));
  await self.skipWaiting();})()));
self.addEventListener("activate",e=>e.waitUntil((async()=>{const T=new Set([KABUK,...Object.values(KALICI).map(x=>x[0])]);for(const k of await caches.keys())if(k.startsWith("rota-")&&!T.has(k))await caches.delete(k);await self.clients.claim();})()));
self.addEventListener("message",e=>{if(e.data==="surum")e.ports[0]?.postMessage(SURUM);});
let say=0;
async function buda(ad,en){const k=await caches.open(ad),l=await k.keys();for(const r of l.slice(0,Math.max(0,l.length-en)))await k.delete(r);}
/* önce telefondaki kopya, yoksa ağ; "tazele" ise arkadan yenisini alır */
async function once(e,[ad,en],tazele){const u=e.request.url,k=await caches.open(ad),v=await k.match(u),al=async()=>{const r=await fetch(u,{mode:"cors",credentials:"omit"});if(r.ok){await k.put(u,r.clone());if(++say%25===0)await buda(ad,en);}return r;};
  if(v){if(tazele)e.waitUntil(al().catch(()=>{}));return v;}
  try{return await al();}catch(h){return e.request.mode==="cors"?Promise.reject(h):fetch(e.request);}}
self.addEventListener("fetch",e=>{const q=e.request;if(q.method!=="GET")return;const u=new URL(q.url);
  if(q.mode==="navigate"&&u.origin===self.location.origin&&u.href.split(/[?#]/)[0].replace(/index\.html$/,"")===EV)return e.respondWith((async()=>{const k=await caches.open(KABUK),v=await k.match(EV);
    /* uygulamada hemen telefondaki kopya; tarayıcıda önce ağ, ağ yavaşsa kopya */
    if(v&&u.searchParams.has("app"))return v;const ag=fetch(q);if(!v)return ag;return Promise.race([ag.then(r=>r.ok?r:v,()=>v),new Promise(r=>setTimeout(()=>r(v),3500))]);})());
  if(u.href.startsWith(EV)&&!u.href.endsWith("sw.js")){return e.respondWith(caches.match(u.href,{cacheName:KABUK}).then(v=>v||fetch(q)));}
  if(u.hostname==="upload.wikimedia.org"||u.origin===self.location.origin&&/\/foto\//.test(u.pathname))return e.respondWith(once(e,KALICI.foto));
  if(u.hostname==="tiles.openfreemap.org")return e.respondWith(once(e,KALICI.harita,!/\.(pbf|png|webp|mvt)$/.test(u.pathname)));
  if(u.hostname==="s3.amazonaws.com"&&u.pathname.startsWith("/elevation-tiles-prod/"))return e.respondWith(once(e,KALICI.harita));
  if(u.hostname==="routing.openstreetmap.de")return e.respondWith(once(e,KALICI.yol));
  if(u.hostname==="cdn.jsdelivr.net")return e.respondWith(once(e,KALICI.ek));});
