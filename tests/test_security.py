"""Tests de non-régression des failles détectées par le pipeline de sécurité (TP 3C)."""

import ast
from pathlib import Path


def test_recherche_injection_sql(client):
    """B608 / Semgrep tainted-sql-string : la saisie ne doit pas modifier la requête."""
    client.post("/tasks", json={"title": "Tâche visible"})
    resp = client.get("/tasks/search?q=' OR '1'='1")
    assert resp.status_code == 200
    assert resp.get_json() == []


def test_import_yaml_refuse_objet_python(client):
    """B506 / Semgrep avoid-pyyaml-load : un objet Python dans le YAML est refusé."""
    charge = "!!python/object/apply:os.system ['echo pirate']"
    resp = client.post("/tasks/import", data=charge)
    assert resp.status_code == 400


def _appel_app_run():
    wsgi = Path(__file__).resolve().parent.parent / "wsgi.py"
    arbre = ast.parse(wsgi.read_text(encoding="utf-8"))
    for noeud in ast.walk(arbre):
        if isinstance(noeud, ast.Call) and getattr(noeud.func, "attr", None) == "run":
            return {k.arg: ast.literal_eval(k.value) for k in noeud.keywords}
    return {}


def test_serveur_dev_sans_debug():
    """Werkzeug en debug permet d'exécuter du code à distance."""
    assert _appel_app_run().get("debug", False) is False


def test_serveur_dev_ecoute_locale():
    """B104 : le serveur de développement n'écoute pas sur toutes les interfaces."""
    assert _appel_app_run().get("host", "127.0.0.1") not in ("0.0.0.0", "::")
