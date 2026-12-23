// mREVIEW — panneau Premiere Pro (UXP) : envoyer la séquence active en review, lire les commentaires, aller au timecode.
// Parle au pont local de mREVIEW (API /v1 sur 127.0.0.1). Premiere Pro 25.6 ou plus récent, macOS.
const uxp = require("uxp");
const ppro = require("premierepro");
const os = require("os");
const fs = uxp.storage.localFileSystem;
const TICKS = 254016000000;

// MARK: textes
const TEXTS = {
  fr: { useHere: "Envoyer cette séquence comme…", send: "Envoyer à la review", sendV: "Envoyer la V{n}", existing: "Nouvelle version d'un document existant", newDoc: "Nouveau document", noSeq: "Ouvrez une séquence dans Premiere.", other: "Ces commentaires sont sur « {s} »", open: "Ouvrir la séquence", gone: "La séquence « {s} » n'est pas dans ce projet.", none: "Aucun commentaire pour le moment.", reply: "Répondre…", resolve: "Résolu", reopen: "Rouvrir", exporting: "Export de la V{n}…", sending: "Envoi de la V{n}…", noBridge: "Ouvrez mREVIEW et activez Réglages › Intégrations › pont local.", retry: "Réessayer", noSaved: "Enregistrez d'abord le projet Premiere.", noPreset: "Réglage d'export H.264 introuvable dans Premiere.", failed: "L'export a échoué.", refused: "mREVIEW a refusé le fichier." },
  en: { useHere: "Send this sequence as…", send: "Send to review", sendV: "Send V{n}", existing: "New version of an existing document", newDoc: "New document", noSeq: "Open a sequence in Premiere.", other: "These comments are on “{s}”", open: "Open the sequence", gone: "The sequence “{s}” is not in this project.", none: "No comments yet.", reply: "Reply…", resolve: "Resolved", reopen: "Reopen", exporting: "Exporting V{n}…", sending: "Sending V{n}…", noBridge: "Open mREVIEW and turn on Settings › Integrations › local bridge.", retry: "Try again", noSaved: "Save the Premiere project first.", noPreset: "No H.264 export preset found in Premiere.", failed: "The export failed.", refused: "mREVIEW refused the file." },
  es: { useHere: "Enviar esta secuencia como…", send: "Enviar a revisión", sendV: "Enviar la V{n}", existing: "Nueva versión de un documento existente", newDoc: "Documento nuevo", noSeq: "Abra una secuencia en Premiere.", other: "Estos comentarios son de «{s}»", open: "Abrir la secuencia", gone: "La secuencia «{s}» no está en este proyecto.", none: "Todavía no hay comentarios.", reply: "Responder…", resolve: "Resuelto", reopen: "Reabrir", exporting: "Exportando la V{n}…", sending: "Enviando la V{n}…", noBridge: "Abra mREVIEW y active Ajustes › Integraciones › puente local.", retry: "Reintentar", noSaved: "Guarde primero el proyecto de Premiere.", noPreset: "No se encuentra el ajuste H.264 en Premiere.", failed: "La exportación ha fallado.", refused: "mREVIEW ha rechazado el archivo." },
  it: { useHere: "Invia questa sequenza come…", send: "Invia in revisione", sendV: "Invia la V{n}", existing: "Nuova versione di un documento esistente", newDoc: "Nuovo documento", noSeq: "Aprire una sequenza in Premiere.", other: "Questi commenti sono su «{s}»", open: "Apri la sequenza", gone: "La sequenza «{s}» non è in questo progetto.", none: "Ancora nessun commento.", reply: "Rispondi…", resolve: "Risolto", reopen: "Riapri", exporting: "Esportazione della V{n}…", sending: "Invio della V{n}…", noBridge: "Aprire mREVIEW e attivare Impostazioni › Integrazioni › ponte locale.", retry: "Riprova", noSaved: "Salvare prima il progetto Premiere.", noPreset: "Preset H.264 non trovato in Premiere.", failed: "Esportazione non riuscita.", refused: "mREVIEW ha rifiutato il file." },
};
const lang = String((uxp.host && uxp.host.uiLocale) || "en").slice(0, 2);
const t = (k, v = {}) => (TEXTS[lang] || TEXTS.en)[k].replace(/\{(\w)\}/g, (_, n) => v[n]);

// MARK: pont local
async function bridgeInfo() {
  const base = os.homedir() + "/Library/Application Support/";
  for (const p of [globalThis.MREVIEW_BRIDGE_FILE, base + "mREVIEW/bridge.json", base + "mREVIEW DEV/bridge.json"].filter(Boolean)) {
    try { return JSON.parse(await (await fs.getEntryWithUrl("file:" + p)).read()); } catch (e) { /* suivant */ }
  }
  throw new Error(t("noBridge"));
}
// Nom signé sous les réponses : celui du compte du Mac (le pont mettrait « Agent IA » sans lui).
const me = () => { const n = os.homedir().split("/").pop() || "Premiere"; return n.charAt(0).toUpperCase() + n.slice(1); };
async function call(method, path, body) {
  const info = await bridgeInfo();
  let r;
  try { r = await fetch(`http://127.0.0.1:${info.port}${path}`, { method, headers: { Authorization: `Bearer ${info.token}`, "Content-Type": "application/json" }, body: body ? JSON.stringify(body) : undefined }); }
  catch (e) { throw new Error(t("noBridge")); }
  if (!r.ok) throw new Error(t(r.status === 401 ? "noBridge" : "refused"));
  return r.json();
}

// MARK: lien document mREVIEW → séquence d'origine (gardé par le panneau)
const links = {
  all() { try { return JSON.parse(localStorage.getItem("mreview.links") || "{}"); } catch (e) { return {}; } },
  get(docID) { return this.all()[docID]; },
  set(docID, seq) { const a = this.all(); a[docID] = { seq: seq.id, name: seq.name, at: Date.now() }; localStorage.setItem("mreview.links", JSON.stringify(a)); },
  docFor(seqID) { const hit = Object.entries(this.all()).filter(([, v]) => v.seq === seqID).sort((a, b) => b[1].at - a[1].at)[0]; return hit && hit[0]; },
};

// MARK: état
const S = { seq: null, docs: [], docID: null, notes: [], selected: null, error: "", busy: null, menu: false, adopt: false, fresh: false, draft: "", typing: false, drawn: "" };
const $ = (id) => document.getElementById(id);
const el = (cls, text) => { const e = document.createElement("div"); if (cls) e.className = cls; if (text != null) e.textContent = text; return e; };

async function activeSequence() {
  const project = await ppro.Project.getActiveProject();
  const sequence = project && (await project.getActiveSequence());
  if (!sequence) return null;
  const timebase = Number(await sequence.getTimebase());
  return { project, sequence, id: sequence.guid.toString(), name: sequence.name, fps: timebase ? TICKS / timebase : 25, zero: (await sequence.getZeroPoint()).seconds };
}

function timecode(sec) {
  const fps = S.seq ? S.seq.fps : 25, base = Math.round(fps), f = Math.round((sec + (S.seq ? S.seq.zero : 0)) * fps);
  const two = (n) => String(n).padStart(2, "0"), s = Math.floor(f / base);
  return `${two(Math.floor(s / 3600))}:${two(Math.floor(s / 60) % 60)}:${two(s % 60)}:${two(f % base)}`;
}

const doc = () => S.docs.find((d) => d.id === S.docID);
const lastVersion = (d) => d.versions.reduce((a, v) => (!a || v.number > a.number ? v : a), null);

async function refresh() {
  if (S.busy) return;
  try {
    const seq = await activeSequence();
    const changed = (seq && seq.id) !== (S.seq && S.seq.id);
    S.seq = seq;
    S.docs = (await call("GET", "/v1/projects")).filter((d) => d.kind === "video" && !d.archived);
    const own = seq && links.docFor(seq.id);
    // Séquence sans document à elle : on garde celui affiché (écran « ces commentaires sont sur… »).
    if (changed) { S.selected = null; S.menu = false; S.fresh = false; if (own) S.docID = own; }
    if (!doc()) S.docID = !S.fresh && own && S.docs.some((d) => d.id === own) ? own : null;
    const d = doc();
    S.notes = d && lastVersion(d) ? (await call("GET", `/v1/annotations?versionID=${lastVersion(d).id}`)).sort((a, b) => (a.time || 0) - (b.time || 0)) : [];
    S.error = "";
  } catch (e) { S.error = e.message; }
  render();
}

// Séquence d'où vient le document affiché, si ce n'est pas la séquence active.
function foreignSequence() {
  const d = doc(), link = d && S.seq && links.get(d.id);
  return link && link.seq !== S.seq.id ? { id: link.seq, name: link.name } : null;
}

// Choix dans la liste : un document sans séquence connue (ou choisi pour une nouvelle version) est rattaché à la séquence active.
function choose(id) {
  S.menu = false; S.docID = id; S.fresh = !id; S.selected = null;
  if (id && S.seq && (S.adopt || !links.get(id))) links.set(id, S.seq);
  S.adopt = false;
  refresh();
}

// MARK: affichage
function render() {
  const d = doc(), other = foreignSequence();
  $("top").hidden = !d;
  if (d) { $("docName").textContent = d.name; $("docVer").textContent = "V" + lastVersion(d).number; }
  $("menu").hidden = !S.menu;
  $("menu").textContent = "";
  if (S.menu) for (const item of [{ id: null, name: t("newDoc") }, ...S.docs]) {
    const row = el(item.id === S.docID ? "on" : "", item.folder ? `${item.folder} › ${item.name}` : item.name);
    row.onclick = () => choose(item.id);
    $("menu").appendChild(row);
  }

  const showEmpty = !d || !!other;
  $("empty").hidden = !showEmpty || S.menu;
  $("list").hidden = showEmpty || S.menu;
  $("msg").hidden = !S.error;
  $("msg").textContent = S.error;
  if (showEmpty) {
    $("emptyTitle").textContent = other ? t("other", { s: other.name }) : S.seq ? S.seq.name : t("noSeq");
    $("emptySub").textContent = "";
    $("emptyBtn").hidden = !other && !S.seq;
    $("emptyBtn").textContent = other ? t("open") : t("send");
    $("emptyBtn").onclick = other ? () => openSequence(other) : send;
    $("emptyLink").hidden = !S.seq || !!S.busy || !S.docs.length;
    $("emptyLink").textContent = t(other ? "useHere" : "existing");
    $("emptyLink").onclick = () => { S.adopt = true; S.menu = true; render(); };
  }
  // La liste n'est redessinée que si elle change, et jamais pendant la frappe d'une réponse (des lettres seraient perdues).
  const signature = JSON.stringify([S.notes, S.selected, S.docID, S.seq && [S.seq.id, S.seq.fps, S.seq.zero]]);
  if (!showEmpty && !S.typing && signature !== S.drawn) { S.drawn = signature; renderNotes(); }

  $("send").hidden = showEmpty || !S.seq || !!S.busy || S.menu;
  if (d) $("sendText").textContent = t("sendV", { n: lastVersion(d).number + 1 });
  $("wait").hidden = !S.busy;
  $("waitText").textContent = S.busy || "";
  $("emptyBtn").className = "btn main" + (S.busy ? " off" : "");
}

function renderNotes() {
  const list = $("list"), scroll = list.scrollTop;
  list.textContent = "";
  if (!S.notes.length) list.appendChild(el("sub", t("none")));
  for (const n of S.notes) {
    const done = n.status === "resolved";
    const card = el("com" + (n.id === S.selected ? " sel" : "") + (done ? " done" : ""));
    const line = el("line");
    if (n.time != null) line.appendChild(el("tc", timecode(n.time)));
    line.appendChild(el("who", n.author));
    if (done) { const i = document.createElement("img"); i.className = "done-ic"; i.src = "img/check.svg"; line.appendChild(i); }
    card.appendChild(line);
    if (n.text) card.appendChild(el("text", n.text));
    for (const r of n.replies || []) card.appendChild(el("rep", `${r.author} : ${r.text}`));
    card.onclick = () => goTo(n);
    if (n.id === S.selected) {
      // Zone de texte sans marge ni contour, dans un cadre arrondi : le champ natif de Premiere reste une boîte noire.
      const row = el("ans"), input = document.createElement("textarea");
      input.setAttribute("placeholder", t("reply"));
      input.value = S.draft;
      input.onclick = (e) => e.stopPropagation();
      input.addEventListener("blur", () => (S.typing = false));
      let sent = false;
      input.addEventListener("input", () => { if (sent) return; S.draft = input.value; S.typing = !!input.value; });   // champ vide : la liste peut se redessiner
      input.addEventListener("keydown", async (e) => {
        const text = String(input.value || "").trim();
        if (e.key !== "Enter") return;
        e.preventDefault();
        if (!text) return;
        sent = true; input.value = ""; input.blur(); S.typing = false; S.draft = "";   // le champ envoyé ne doit plus réécrire le brouillon
        await act(() => call("POST", `/v1/annotations/${n.id}/replies`, { text, author: me() }));
      });
      const b = el("btn" + (done ? "" : " ok"), t(done ? "reopen" : "resolve"));
      b.onclick = (e) => { e.stopPropagation(); act(() => call("POST", `/v1/annotations/${n.id}/status`, { status: done ? "open" : "resolved" })); };
      const field = el("field"); field.appendChild(input);
      field.onclick = (e) => e.stopPropagation();
      row.appendChild(field); row.appendChild(b); card.appendChild(row);
    }
    list.appendChild(card);
  }
  list.scrollTop = scroll;
}

async function act(fn) {
  try { await fn(); await refresh(); }
  catch (e) { S.error = e.message; render(); }
}

// MARK: actions
async function goTo(note) {
  if (S.selected !== note.id) { S.draft = ""; S.typing = false; }
  S.selected = note.id;
  render();
  if (note.time == null || !S.seq || foreignSequence()) return;
  await S.seq.sequence.setPlayerPosition(ppro.TickTime.createWithSeconds(Math.round(note.time * S.seq.fps) / S.seq.fps));
}

async function openSequence(target) {
  const project = await ppro.Project.getActiveProject();
  const found = ((project && (await project.getSequences())) || []).find((s) => s.guid.toString() === target.id);
  if (!found) { S.error = t("gone", { s: target.name }); return render(); }
  await project.openSequence(found);
  await project.setActiveSequence(found);
  await refresh();
}

// Préréglage H.264 « Match Source - High bitrate » livré avec Premiere.
async function findPreset() {
  const apps = await (await fs.getEntryWithUrl("file:/Applications")).getEntries();
  const version = String((uxp.host && uxp.host.version) || "").split(".")[0];
  const found = apps.filter((e) => e.isFolder && e.name.startsWith("Adobe Premiere Pro")).sort((a, b) => b.name.localeCompare(a.name));
  const mine = found.filter((e) => version && e.name.endsWith("20" + version));
  for (const app of [...mine, ...found]) {
    const dir = `/Applications/${app.name}/${app.name}.app/Contents/MediaIO/systempresets/4E49434B_48323634`;
    try {
      const files = await (await fs.getEntryWithUrl("file:" + dir)).getEntries();
      const hit = files.map((f) => f.name).filter((n) => /match source - high bitrate\.epr$/i.test(n)).sort()[0];
      if (hit) return `${dir}/${hit}`;
    } catch (e) { /* version suivante */ }
  }
  throw new Error(t("noPreset"));
}

// Dossier « mREVIEW » à côté du projet Premiere : mREVIEW lit le fichier là où il est.
async function exportFolder(project) {
  const path = String(project.path || "").replace(/^\\\\\?\\/, "");
  const parent = path.slice(0, path.lastIndexOf("/"));
  if (!parent) throw new Error(t("noSaved"));
  const dir = await fs.getEntryWithUrl("file:" + parent);
  try { await dir.createFolder("mREVIEW"); } catch (e) { /* existe déjà */ }
  return fs.getEntryWithUrl("file:" + parent + "/mREVIEW");
}

async function send() {
  if (S.busy || !S.seq) return;
  const seq = S.seq, target = doc();
  let number = target ? lastVersion(target).number + 1 : 1;
  S.busy = t("exporting", { n: number }); S.error = ""; S.menu = false; render();
  try {
    await call("GET", "/v1/status");               // inutile d'encoder si mREVIEW ne répond pas
    const preset = await findPreset();
    const folder = await exportFolder(seq.project);
    const taken = (await folder.getEntries()).map((e) => e.name.toLowerCase());
    const base = seq.name.replace(/[\/\\:*?"<>|]/g, "-").trim() || "sequence";
    let name = `${base} V${number}.mp4`, extra = 2;
    while (taken.includes(name.toLowerCase())) name = `${base} V${number} (${extra++}).mp4`;   // jamais d'écrasement
    const output = `${folder.nativePath}/${name}`;
    const manager = ppro.EncoderManager.getManager();
    const ok = await manager.exportSequence(seq.sequence, ppro.Constants.ExportType.IMMEDIATELY, output, preset, true);
    if (!ok || !(await folder.getEntries()).some((e) => e.name === name)) throw new Error(t("failed"));
    S.busy = t("sending", { n: number }); render();
    let docID;
    if (target) { await call("POST", `/v1/projects/${target.id}/versions`, { path: output }); docID = target.id; }
    else docID = (await call("POST", "/v1/projects", { path: output, name: seq.name })).id;
    links.set(docID, seq);
    S.docID = docID; S.fresh = false; S.selected = null;
    S.busy = null; await refresh();
  } catch (e) { S.busy = null; S.error = e.message; render(); }
}

$("top").onclick = () => { S.menu = !S.menu; S.adopt = false; render(); };
$("send").onclick = send;
globalThis.mreview = { refresh, send, goTo, state: S };
refresh();
setInterval(refresh, 3000);
