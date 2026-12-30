const V='synagmaison-6', FILES=["./", "index.html", "manifest.webmanifest", "icon-180.png", "icon-192.png", "icon-512.png", "c_m1.bin", "c_m2.bin", "c_m3.bin", "c_m4.bin", "c_m5.bin", "c_p0.bin", "c_p1.bin", "c_p2.bin", "c_p3.bin", "c_p4.bin", "c_p5.bin"];
self.addEventListener('install',e=>e.waitUntil(caches.open(V).then(async c=>{
  for(let i=0;i<FILES.length;i+=8)await c.addAll(FILES.slice(i,i+8).map(u=>new Request(u,{cache:'reload'})));   // small groups, kinder to phones
  return self.skipWaiting()})));
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x!==V).map(x=>caches.delete(x)))).then(()=>self.clients.claim())));
self.addEventListener('fetch',e=>{if(e.request.method==='GET')e.respondWith(caches.match(e.request,{ignoreSearch:true}).then(r=>r||fetch(e.request)))});
