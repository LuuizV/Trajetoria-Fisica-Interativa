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
    assert {r["id"]["name"] for r in resources} == {
        "study_session", "study_pdf", "study_ui", "study_controller",
        "rm_main", "obj_app", "obj_solo", "obj_bandeira", "obj_dica",
        "obj_carro", "obj_canhao",
        "spr_solo", "spr_alvo", "spr_dica", "spr_carro", "spr_cano", "spr_roda", "spr_estilingue", "spr_alvo_chao",
        "spr_campo_organico", "spr_penhasco_organico", "spr_estrada_organica",
    }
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
    assert len(instances) == 6, "Sala deve conter controlador e cinco objetos visuais"
    instance_by_object = {i["objectId"]["name"]: i for i in instances}
    assert set(instance_by_object) == {
        "obj_app", "obj_solo", "obj_bandeira", "obj_dica", "obj_carro", "obj_canhao",
    }
    for obj_name, inst in instance_by_object.items():
        assert inst["$GMRInstance"] == "v4", f"Versao de instancia invalida: {obj_name}"
        assert type(inst["frozen"]) is bool, f"Campo frozen ausente: {obj_name}"
        assert inst["objectId"] == {"name": obj_name, "path": f"objects/{obj_name}/{obj_name}.yy"}
        assert inst["name"] in {i["name"] for i in room["instanceCreationOrder"]}
    solo = instance_by_object["obj_solo"]
    assert solo["y"] == 550 and solo["scaleX"] == 320 and solo["scaleY"] == 10
    assert instance_by_object["obj_dica"]["y"] > 174
    assert len(room["instanceCreationOrder"]) == len(instances)

    # Arte aprovada: dimensoes e origens que mantem o posicionamento fisico.
    illustrated = {
        "spr_carro": (86, 56, 85, 55, "941a84461cef5156975f0bed5107703f8bc8ce37db7d7746e55983de32b5e458"),
        "spr_alvo": (72, 95, 14, 94, "42d0279a964faf7fd7818b10db58b3ad3f4058ea6c28ff1b9a13e6190afd7da2"),
        "spr_roda": (100, 98, 50, 31, "395ef966d2e6091c8c8ec59b1ef1627833be27d0d94e2db68f56017c53ad592c"),
        "spr_cano": (124, 113, 57, 64, "b6b440d2d44c51423a466d7c1b63f5fbe2b32aaddd8762d53cfcefed3cb6cfc3"),
    }
    import hashlib

    # Sprites editáveis possuem quadro de imagem e camada originais válidos.
    for sprite_name in sorted(item["id"]["name"] for item in resources if item["id"]["path"].startswith("sprites/")):
        sprite = load(ROOT / f"sprites/{sprite_name}/{sprite_name}.yy")
        assert sprite["resourceType"] == "GMSprite"
        assert sprite["resourceVersion"] == "2.0"
        assert sprite["sequence"]["resourceType"] == "GMSequence"
        assert sprite["sequence"]["resourceVersion"] == "2.0", (
            f"Campo GMSequence.resourceVersion ausente ou invalido: {sprite_name}"
        )

        # O GameMaker exige resourceVersion em recursos aninhados. O teste
        # anterior verificava somente o JSON e nao detectava a falha da IDE.
        def check_nested_versions(value, location):
            if isinstance(value, dict):
                if "resourceType" in value:
                    assert "resourceVersion" in value, (
                        f"Campo resourceVersion ausente: {location} "
                        f"({value['resourceType']})"
                    )
                for key, nested in value.items():
                    check_nested_versions(nested, f"{location}.{key}")
            elif isinstance(value, list):
                for index, nested in enumerate(value):
                    check_nested_versions(nested, f"{location}[{index}]")

        check_nested_versions(sprite, sprite_name)
        assert len(sprite["frames"]) == 1 and len(sprite["layers"]) == 1
        frame = sprite["frames"][0]["name"]
        layer = sprite["layers"][0]["name"]
        image_path = ROOT / f"sprites/{sprite_name}/{frame}.png"
        layer_path = ROOT / f"sprites/{sprite_name}/layers/{frame}/{layer}.png"
        assert image_path.is_file(), f"Sprite sem imagem: {sprite_name}"
        assert layer_path.is_file(), f"Sprite sem camada editavel: {sprite_name}"
        import struct
        png = image_path.read_bytes()
        assert png.startswith(b"\x89PNG\r\n\x1a\n"), "Imagem PNG invalida"
        width, height = struct.unpack(">II", png[16:24])
        assert (width, height) == (sprite["width"], sprite["height"])
        assert layer_path.read_bytes() == png
        if sprite_name in illustrated:
            w, h, origin_x, origin_y, expected_sha = illustrated[sprite_name]
            assert (sprite["width"], sprite["height"]) == (w, h)
            assert sprite["origin"] == 9, f"Origem personalizada ausente: {sprite_name}"
            assert (sprite["sequence"]["xorigin"], sprite["sequence"]["yorigin"]) == (origin_x, origin_y)
            assert hashlib.sha256(png).hexdigest() == expected_sha, f"Imagem gerada alterada: {sprite_name}"
        sequence_frame = (sprite["sequence"]["tracks"][0]["keyframes"]["Keyframes"][0]
                          ["Channels"]["0"]["Id"])
        assert sequence_frame["name"] == frame
    for obj_name, spr_name in (
        ("obj_solo", "spr_solo"), ("obj_bandeira", "spr_alvo"),
        ("obj_dica", "spr_dica"), ("obj_carro", "spr_carro"),
        ("obj_canhao", "spr_roda"),
    ):
        item = load(ROOT / f"objects/{obj_name}/{obj_name}.yy")
        assert item["spriteId"]["name"] == spr_name

    obj = load(ROOT / "objects/obj_app/obj_app.yy")
    assert obj["resourceType"] == "GMObject"
    event_map = {(e["eventType"], e["eventNum"]) for e in obj["eventList"]}
    assert event_map == {(0, 0), (3, 0), (7, 3), (8, 64)}
    for filename in ("Create_0.gml", "Step_0.gml", "Draw_64.gml"):
        code = (ROOT / "objects/obj_app" / filename).read_text(encoding="utf-8")
        assert code.strip(), f"Evento vazio: {filename}"
        assert "var _botao = function" not in code, "Nao usar helpers anonimos do prototipo anterior"

    options = load(ROOT / "options/main/options_main.yy")
    assert options["option_game_speed"] == 60
    print("OK: recursos, sala, instancias visuais, sprites, eventos e opcoes.")

if __name__ == "__main__":
    check()
