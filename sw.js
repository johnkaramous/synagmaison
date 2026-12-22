const V='synagmaison-4', FILES=["./", "index.html", "manifest.webmanifest", "icon-180.png", "icon-192.png", "icon-512.png", "b_m1.bin", "b_m2.bin", "b_m3.bin", "b_m4.bin", "b_m5.bin", "b_p0.bin", "b_p1.bin", "b_p2.bin", "b_p3.bin", "b_p4.bin", "b_p5.bin"];
self.addEventListener('install',e=>e.waitUntil(caches.open(V).then(async c=>{
  for(let i=0;i<FILES.length;i+=8)await c.addAll(FILES.slice(i,i+8).map(u=>new Request(u,{cache:'reload'})));   // small groups, kinder to phones
  return self.skipWaiting()})));
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x!==V).map(x=>caches.delete(x)))).then(()=>self.clients.claim())));
self.addEventListener('fetch',e=>{if(e.request.method==='GET')e.respondWith(caches.match(e.request,{ignoreSearch:true}).then(r=>r||fetch(e.request)))});
