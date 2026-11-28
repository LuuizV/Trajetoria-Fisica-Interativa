#!/usr/bin/env python3
"""Verificacao estrutural da base GameMaker. Nao substitui compilacao GML."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1] / "projeto-software-educativo"
YYP = ROOT / "projeto-software-educativo.yyp"

def load(path):
    raw = path.read_text(encoding="utf-8-sig")
    # Arquivos YY gerados pelo GameMaker podem conter virgulas finais.
    return json.loads(re.sub(r",(\s*[}\]])", r"\1", raw))

def check():
    project = load(YYP)
    assert project["resourceType"] == "GMProject"
    resources = project["resources"]
    assert {r["id"]["name"] for r in resources} == {"rm_main", "obj_app"}
    for item in resources:
        path = ROOT / item["id"]["path"]
        assert path.is_file(), f"Recurso nao encontrado: {path}"
        assert load(path)["name"] == item["id"]["name"], f"Nome inconsistente: {path}"

    room = load(ROOT / "rooms/rm_main/rm_main.yy")
    assert room["resourceType"] == "GMRoom"
    assert room["roomSettings"]["Width"] == 1280
    assert room["roomSettings"]["Height"] == 720
    # Estes campos sao obrigatorios no serializador de Room do GameMaker 2024.14.
    expected_view_settings = {
        "clearDisplayBuffer": bool,
        "clearViewBackground": bool,
        "enableViews": bool,
        "inheritViewSettings": bool,
    }
    for field, expected_type in expected_view_settings.items():
        assert field in room["viewSettings"], f"Campo obrigatorio ausente em viewSettings: {field}"
        assert type(room["viewSettings"][field]) is expected_type, f"Tipo invalido em viewSettings: {field}"
    instances = [i for layer in room["layers"] for i in layer.get("instances", [])]
    assert len(instances) == 1, "Deve existir exatamente um obj_app na sala"
    inst = instances[0]
    assert inst["$GMRInstance"] == "v4", "Versao da instancia invalida"
    assert type(inst["frozen"]) is bool, "Campo obrigatorio frozen ausente"
    assert inst["objectId"] == {"name": "obj_app", "path": "objects/obj_app/obj_app.yy"}
    assert inst["name"] in {i["name"] for i in room["instanceCreationOrder"]}

    obj = load(ROOT / "objects/obj_app/obj_app.yy")
    assert obj["resourceType"] == "GMObject"
    event_map = {(e["eventType"], e["eventNum"]) for e in obj["eventList"]}
    assert event_map == {(0, 0), (3, 0), (8, 64)}
    for filename in ("Create_0.gml", "Step_0.gml", "Draw_64.gml"):
        code = (ROOT / "objects/obj_app" / filename).read_text(encoding="utf-8")
        assert code.strip(), f"Evento vazio: {filename}"
        assert "var _botao = function" not in code, "Nao usar helpers anonimos do prototipo anterior"

    options = load(ROOT / "options/main/options_main.yy")
    assert options["option_game_speed"] == 60
    print("OK: recursos, sala, instancia, eventos e opcoes GameMaker.")

if __name__ == "__main__":
    check()
