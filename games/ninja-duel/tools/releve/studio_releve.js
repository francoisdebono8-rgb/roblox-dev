// Relevé des Shorts dans YouTube Studio (OUTILLEUR, 27/12/2026).
// À coller dans l'outil JavaScript du navigateur intégré, sur une page
// studio.youtube.com déjà ouverte. Expression finale : await ndReleve([...ids]).
// Lit, pour chaque vidéo, la réponse que Studio reçoit lui-même (aucune autre requête) :
// vues à 30 min, 1 h, 2 h, 24 h après la publication, vues totales,
// « Ont continué de regarder », abonnés gagnés, j'aime.
async function ndReleve(ids, waitMs = 7000) {
  if (!window.__ndHooked) {
    window.__ndHooked = true; window.__ndCap = [];
    const of = window.fetch;
    window.fetch = async function (...a) {
      const res = await of.apply(this, a);
      try {
        const u = (a[0] && a[0].url) || String(a[0]);
        if (u.includes('/youtubei/v1/browse')) res.clone().text().then(t => window.__ndCap.push(t));
      } catch (e) {}
      return res;
    };
  }
  const walk = (o, f) => { if (o && typeof o === 'object') { f(o); for (const k in o) walk(o[k], f); } };
  const out = [];
  for (const id of ids) {
    window.__ndCap = [];
    history.pushState({}, '', `/video/${id}/analytics/tab-overview/period-default`);
    window.dispatchEvent(new PopStateEvent('popstate', { state: {} }));
    let t0 = Date.now(), doc = null;
    while (Date.now() - t0 < waitMs) {
      await new Promise(r => setTimeout(r, 500));
      for (const t of window.__ndCap) {
        if (t.includes(`"canonicalBaseUrl":"/video/${id}/analytics/hub_overview"`) && t.includes('lineChartViewModel')) { doc = t; break; }
      }
      if (doc) break;
    }
    if (!doc) { out.push({ id, error: 'pas de réponse de Studio' }); continue; }
    const j = JSON.parse(doc);
    const r = { id };
    let series = null;
    walk(j, o => {
      if (!series && o.lineChartViewModel && o.lineChartViewModel.series) {
        const s = o.lineChartViewModel.series.find(x => x.label === 'Vues');
        if (s) series = s.dataPoints;
      }
      if (o.simpleMetricViewModel && o.simpleMetricViewModel.subtitle &&
          o.simpleMetricViewModel.subtitle.content === 'Ont continué de regarder') r.gardes = o.simpleMetricViewModel.value.content;
      if (o.cardViewModel && o.cardViewModel.topContent && o.cardViewModel.topContent.sectionHeaderViewModel) {
        const h = o.cardViewModel.topContent.sectionHeaderViewModel.headline && o.cardViewModel.topContent.sectionHeaderViewModel.headline.content;
        if (h === 'Abonnés' || h === "J'aime") {
          let v = null; walk(o.cardViewModel.bodyContent, x => { if (v === null && x.simpleMetricViewModel) v = x.simpleMetricViewModel.value.content; });
          r[h === 'Abonnés' ? 'abonnes' : 'jaime'] = v;
        }
      }
    });
    if (series && series.length) {
      const p0 = series[0].domain;
      const step = series.length > 1 ? series[1].domain - p0 : 0;
      const at = m => { if (step > m * 60000) return null; let v = null; for (const p of series) { if (p.domain - p0 <= m * 60000) v = p.measure; else break; } return (series[series.length - 1].domain - p0 >= m * 60000) ? v : null; };
      r.publie = new Date(p0).toISOString();
      r.v30min = at(30); r.v1h = at(60); r.v2h = at(120); r.v24h = at(1440);
      r.total = series[series.length - 1].measure;
      r.age_h = Math.round((series[series.length - 1].domain - p0) / 360000) / 10;
    }
    out.push(r);
  }
  return out;
}

// Sur la page « Contenu > Shorts » de la chaîne : les Shorts affichés, du plus récent au plus ancien.
function ndShortsAffiches() {
  const out = [];
  for (const r of document.querySelectorAll('ytcp-video-row')) {
    const a = r.querySelector('a[href*="/video/"]'), t = r.querySelector('#video-title');
    const m = a && a.getAttribute('href').match(/\/video\/([\w-]{11})\//);
    if (m) out.push({ id: m[1], titre: t ? t.textContent.trim().slice(0, 80) : '' });
  }
  return out;
}

// Appel complet, depuis la page « Contenu > Shorts » : les Shorts publiés depuis moins de `heures`.
async function ndReleveRecents(heures = 72, max = 12) {
  await new Promise(r => setTimeout(r, 3500));
  const liste = ndShortsAffiches().slice(0, max);
  const releve = await ndReleve(liste.map(x => x.id));
  const limite = Date.now() - heures * 3600000;
  return releve
    .map(r => ({ ...r, titre: (liste.find(x => x.id === r.id) || {}).titre }))
    .filter(r => r.error || !r.publie || Date.parse(r.publie) >= limite);
}

// Sur le tableau de bord de la chaîne (studio.youtube.com/channel/<id>) : « Abonnés actuels ».
async function ndAbonnesChaine() {
  await new Promise(r => setTimeout(r, 4000));
  const t = document.body.innerText, i = t.indexOf('Abonnés actuels');
  if (i < 0) return null;
  const m = t.slice(i, i + 60).match(/Abonnés actuels\s+([\d\s  ]+)/);
  return m ? parseInt(m[1].replace(/\D/g, ''), 10) : null;
}
