"""Client du pont local mREVIEW (API /v1) pour les scripts DaVinci Resolve. Bibliothèque standard seulement."""
import json, os, subprocess, urllib.request, urllib.error

SUPPORT = os.path.expanduser("~/Library/Application Support")
API_VERSION = 1

# Messages dans la langue du Mac (français, anglais, espagnol, italien ; sinon anglais).
TEXTS = {
    "fr": {"noBridge": "mREVIEW : pont local introuvable. Ouvrez mREVIEW, puis Réglages › Intégrations › activer le pont local.", "noTimeline": "mREVIEW : ouvrez une timeline.", "noProject": "mREVIEW : aucun projet.",
           "noRender": "mREVIEW : le rendu n'a pas produit de fichier.", "sent": "mREVIEW : version {0} envoyée au projet « {1} ».", "imported": "mREVIEW : marqueurs ajoutés : {0}, mis à jour : {1}, statuts renvoyés à mREVIEW : {2} (version {3})."},
    "en": {"noBridge": "mREVIEW: local bridge not found. Open mREVIEW, then Settings › Integrations › turn on the local bridge.", "noTimeline": "mREVIEW: open a timeline.", "noProject": "mREVIEW: no project.",
           "noRender": "mREVIEW: the render produced no file.", "sent": "mREVIEW: version {0} sent to project “{1}”.", "imported": "mREVIEW: markers added: {0}, updated: {1}, statuses sent back to mREVIEW: {2} (version {3})."},
    "es": {"noBridge": "mREVIEW: no se encuentra el puente local. Abra mREVIEW y active Ajustes › Integraciones › puente local.", "noTimeline": "mREVIEW: abra una línea de tiempo.", "noProject": "mREVIEW: ningún proyecto.",
           "noRender": "mREVIEW: el renderizado no ha producido ningún archivo.", "sent": "mREVIEW: versión {0} enviada al proyecto «{1}».", "imported": "mREVIEW: marcadores añadidos: {0}, actualizados: {1}, estados devueltos a mREVIEW: {2} (versión {3})."},
    "it": {"noBridge": "mREVIEW: ponte locale non trovato. Apri mREVIEW, poi Impostazioni › Integrazioni › attiva il ponte locale.", "noTimeline": "mREVIEW: apri una timeline.", "noProject": "mREVIEW: nessun progetto.",
           "noRender": "mREVIEW: il rendering non ha prodotto alcun file.", "sent": "mREVIEW: versione {0} inviata al progetto «{1}».", "imported": "mREVIEW: marcatori aggiunti: {0}, aggiornati: {1}, stati rinviati a mREVIEW: {2} (versione {3})."},
}


def _language():
    try:
        out = subprocess.run(["defaults", "read", "-g", "AppleLanguages"], capture_output=True, text=True, timeout=5).stdout
        for code in out.replace('"', " ").replace(",", " ").split():
            if code[:2] in TEXTS:
                return code[:2]
    except (OSError, subprocess.SubprocessError):
        pass
    return "en"


def text(key, *values):
    return TEXTS[_language()][key].format(*values)


def _info():
    override = os.environ.get("MREVIEW_BRIDGE_JSON")        # essais : fichier bridge.json à utiliser
    if override and os.path.exists(override):
        with open(override) as f:
            return json.load(f)
    for name in ("mREVIEW", "mREVIEW DEV"):
        path = os.path.join(SUPPORT, name, "bridge.json")
        if os.path.exists(path):
            with open(path) as f:
                return json.load(f)
    raise RuntimeError(text("noBridge"))


def request(method, path, body=None):
    info = _info()
    req = urllib.request.Request(f"http://127.0.0.1:{info['port']}{path}", method=method,
                                 data=json.dumps(body).encode() if body is not None else None,
                                 headers={"Authorization": f"Bearer {info['token']}", "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=10) as r:
            raw = r.read().decode()
            return json.loads(raw) if r.headers.get("Content-Type", "").startswith("application/json") else raw
    except urllib.error.HTTPError as e:
        raise RuntimeError(f"mREVIEW : {e.code} {e.read().decode()}")


def projects():
    return request("GET", "/v1/projects")


def annotations(version_id, since=0):
    return request("GET", f"/v1/annotations?versionID={version_id}&since={since}")


def set_status(annotation_id, status):
    return request("POST", f"/v1/annotations/{annotation_id}/status", {"status": status})


def add_version(project_id, path):
    return request("POST", f"/v1/projects/{project_id}/versions", {"path": path})


def current():
    """Le projet et la version ouverts dans mREVIEW."""
    try:
        return request("GET", "/v1/current")
    except RuntimeError:
        return None


def find_project(name_hint):
    """Le projet mREVIEW dont le nom ressemble à celui de la timeline ou du projet Resolve ; sinon celui qui est ouvert dans mREVIEW."""
    ps = projects()
    hint = (name_hint or "").lower()
    for p in ps:
        if hint and (p["name"].lower() in hint or hint in p["name"].lower()):
            return p
    cur = current()
    if cur:
        for p in ps:
            if p["id"] == cur["projectID"]:
                return p
    return ps[-1] if ps else None
