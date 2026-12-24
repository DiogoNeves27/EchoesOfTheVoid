# One picture per topic, taken from the pages. Needs agent-browser.
cd "$(dirname "$0")/../showcase"; mkdir -p sheets; D=$(cygpath -m "$PWD")
agent-browser set viewport 1720 1000 >/dev/null
shot(){ agent-browser open "file:///$D/$1.html" >/dev/null; agent-browser eval "document.querySelector('nav').style.position='static';document.querySelectorAll('img').forEach(i=>i.loading='eager');Promise.all([...document.images].map(i=>i.decode().catch(()=>{}))).then(()=>1)" >/dev/null; agent-browser wait 1500 >/dev/null; }
shot bosses
for q in ruins rime dunes city bloom ember tide rift steppe hive thunder marrow orrery archive glass nadir; do agent-browser screenshot "#$q" "$D/sheets/bosses_$q.png" >/dev/null; done
for p in fights foes heroes places arms ui fidelity; do shot $p; agent-browser screenshot --full "$D/sheets/$p.png" >/dev/null; done
# A page image stops at 16384 pixels, so the enemies come in two: planets, then elites and the rest.
shot foes; agent-browser eval "[...document.querySelectorAll('section')].slice(-2).forEach(s=>s.hidden=true)" >/dev/null; agent-browser screenshot --full "$D/sheets/foes.png" >/dev/null
agent-browser eval "document.querySelectorAll('section').forEach((s,i,a)=>s.hidden=i<a.length-2)" >/dev/null; agent-browser screenshot --full "$D/sheets/foes_elites.png" >/dev/null
agent-browser errors; agent-browser close >/dev/null
ls -la sheets | awk '{print $5,$9}'
