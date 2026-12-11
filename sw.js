/* Offline-Modus für „Mein Tag kompakt“: immer zuerst das Netz (damit neue Versionen sofort da sind),
   ohne Netz die zuletzt geladene Fassung aus dem Speicher. Build: 20261211164901 */
const CACHE='mt-20261211164901';
const CORE=['./','index.html','quiz.html','merkfeld.html','mathe.html','manifest.webmanifest','icon-180.png','icon-192.png','icon-512.png'];
self.addEventListener('install',e=>{self.skipWaiting();e.waitUntil(caches.open(CACHE).then(c=>c.addAll(CORE.map(u=>new Request(u,{cache:'reload'})))).catch(()=>{}))});
self.addEventListener('activate',e=>{e.waitUntil((async()=>{for(const k of await caches.keys())if(k!==CACHE&&k.startsWith('mt-'))await caches.delete(k);await self.clients.claim()})())});
self.addEventListener('fetch',e=>{
  const r=e.request;if(r.method!=='GET')return;
  const u=new URL(r.url);
  if(u.pathname.endsWith('/version.txt'))return; /* Versionsprüfung immer live */
  const own=u.origin===location.origin, nav=r.mode==='navigate';
  if(!own&&!/^(fonts\.(googleapis|gstatic)\.com|cdn\.jsdelivr\.net)$/.test(u.hostname))return; /* Nachrichten-API, Wikipedia u. Ä. direkt */
  e.respondWith((async()=>{
    const c=await caches.open(CACHE);
    try{
      const res=await fetch(own?new Request(r,{cache:'no-cache'}):r);
      if(res&&(res.ok||res.type==='opaque'))c.put(r,res.clone()).catch(()=>{});
      return res;
    }catch(err){
      const hit=await c.match(r,{ignoreSearch:own})||(nav?await c.match('index.html')||await c.match('./'):null);
      if(hit)return hit;throw err;
    }
  })());
});
