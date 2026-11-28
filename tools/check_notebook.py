#!/usr/bin/env python3
"""Testes estáticos de regressão do Caderno Investigativo v0.2.0.

Verificam contratos de interação, limites de geometria e persistência UTF-8.
Não substituem compilação nem testes visuais no GameMaker.
"""
import json
import math
import re
from pathlib import Path
from check_menu_simulator import balanced_gml

ROOT = Path(__file__).resolve().parents[1]
OBJ = ROOT / "projeto-software-educativo/objects/obj_app"
CREATE = (OBJ / "Create_0.gml").read_text(encoding="utf-8")
STEP = (OBJ / "Step_0.gml").read_text(encoding="utf-8")
DRAW = (OBJ / "Draw_64.gml").read_text(encoding="utf-8")


def assert_contains_all(source, words, label):
    for word in words:
        assert word in source, f"{label}: faltando {word}"


def test_model_and_data():
    methods = (
        "notebook_sources", "notebook_cards", "notebook_clamp_card",
        "notebook_add_card", "notebook_add_evidence", "notebook_new_note",
        "notebook_begin_edit", "notebook_finish_edit", "notebook_duplicate",
        "notebook_delete", "notebook_open_view", "notebook_close",
        "notebook_switch_page", "notebook_save", "notebook_restore",
        "notebook_input", "notebook_draw", "notebook_draw_card",
        "notebook_draw_editor", "notebook_button",
    )
    for name in methods:
        assert len(re.findall(r"^function " + name + r"\(", CREATE, re.M)) == 1, name
    assert "TOTAL_LEVELS = 6" in CREATE
    assert 'notebook_pages = [];' in CREATE
    assert 'array_push(notebook_pages, {cards: [], next_id: 1})' in CREATE
    assert 'if (n >= 40) return;' in CREATE
    assert 'if (array_length(page.cards) > 40) return;' in CREATE

    for index, marker in enumerate(('if (n.type == 0)', 'else if (n.type == 1)', '} else {')):
        assert marker in CREATE, f"Tipo de movimento {index} sem evidências"
    assert CREATE.count('label:"Incógnita"') == 3
    assert CREATE.count('label:"Gravidade"') == 2
    assert CREATE.count('text:"Sem resistência do ar"') == 2
    assert CREATE.count('text:"Frenagem constante"') == 1
    for text in ('"v0 = " + string(n.v0)', '"R = " + string(n.dist)',
                 '"h = " + string(n.H)', '"d = " + string(n.dist)'):
        assert text in CREATE
    assert "notebook_open_view(level);" in STEP
    assert "notebook_add_evidence(area.evidence);" in STEP
    assert "mission_hitboxes = [];" in CREATE
    assert "evidence: chip_i" in CREATE
    assert "if (!paused && state != \"end\" && mouse_clicked)" in STEP


def test_keyboard_and_drag():
    assert "if (notebook_open) {" in STEP
    beginning = STEP.index("if (notebook_open) {")
    menu_logic = STEP.index('if (state == "menu")')
    assert beginning < menu_logic, "O caderno precisa bloquear o Step do jogo"
    assert re.search(r"if \(notebook_open\) \{\s*notebook_input\(\);\s*exit;", STEP)
    assert "if (notebook_open) notebook_draw();" in DRAW
    assert "keyboard_check_pressed(ord(\"C\"))" in CREATE
    assert "keyboard_check_pressed(ord(\"C\"))" in STEP
    assert "keyboard_check_pressed(vk_escape)" in CREATE
    assert "keyboard_check_pressed(vk_tab)" in CREATE
    for key in ("vk_left", "vk_right", "vk_up", "vk_down"):
        assert f"keyboard_check_pressed({key})" in CREATE

    assert_contains_all(CREATE, (
        "mouse_gui_x - notebook_drag_dx",
        "mouse_gui_y - notebook_drag_dy",
        "mouse_check_button_released(mb_left)",
        "array_delete(cards,i,1);",
        "array_push(cards,card);",
        "notebook_selected = array_length(cards) - 1;",
        "notebook_clamp_card(selected,",
        "notebook_duplicate();", "notebook_delete();",
        "notebook_new_note();", "notebook_begin_edit();",
    ), "interação com cartões")
    assert "keyboard_string = notebook_edit_original;" in CREATE
    assert "keyboard_string = string_copy(notebook_edit_buffer + \"\\n\"" in CREATE
    assert "notebook_finish_edit(false)" in CREATE
    assert "notebook_finish_edit(true)" in CREATE
    assert "if (notebook_editing) {" in CREATE
    assert 'keyboard_string = "";' in CREATE

    # Movimento e criação permanecem no espaço da área de trabalho.
    for width, height in ((225, 83), (295, 138)):
        for x, y in ((-500, -500), (354, 230), (1000, 570), (9999, 9999)):
            cx = min(max(x, 349), 1230 - width)
            cy = min(max(y, 211), 612 - height)
            assert 349 <= cx <= 1230 - width
            assert 211 <= cy <= 612 - height
    assert "clamp(_x, 349, 1230 - _c.w)" in CREATE
    assert "clamp(_y, 211, 612 - _c.h)" in CREATE

    # Sidebar: cinco fontes visíveis e acionáveis.
    for i in range(5):
        y = 190 + i * 77
        assert 190 <= y and y + 66 <= 634
    assert "190 + e * 77" in CREATE
    assert "39, ry, 295, ry + 66" in CREATE


def test_save_restore():
    assert "notebook_save();" in CREATE and "notebook_restore();" in CREATE
    assert "notebook_restore();" == CREATE.strip().splitlines()[-1].strip()
    assert_contains_all(CREATE, (
        'notebook_save_filename = "trajetoria_caderno_v2.sav"',
        "version:2, active:true",
        "levels:levels", "pages:notebook_pages", "play_state:saved_state",
        "buffer_create(string_byte_length(json) + 1, buffer_grow, 1)",
        "buffer_write(buff, buffer_string, json)",
        "buffer_save(buff, notebook_save_filename)",
        "buff = buffer_load(notebook_save_filename)",
        "buffer_read(buff, buffer_string)",
        "buffer_delete(buff)", "json_parse(raw)",
        "levels = data.levels", "notebook_pages = validated_pages",
        "session_active = true", 'state = "menu"',
            ), "salvar/restaurar")
    assert "file_text_open_write" not in CREATE, "Arquivos ANSI podem corromper acentos"
    assert "file_text_open_read" not in CREATE
    assert "notebook_save();" in STEP, "autosave ausente"
    assert "notebook_autosave_tick >= 180" in STEP
    assert "notebook_save();" in CREATE[CREATE.index("function go_to_menu()"):CREATE.index("function resume_game()")]
    assert "notebook_save();" in CREATE[CREATE.index('else if (menu_confirm == "exit")'):]

    # Round-trip de modelo JSON: dados e páginas da expedição são diferentes.
    example = {
        "version": 2, "levels": [{"type":0,"dist":46}, {"type":1,"dist":51}],
        "pages": [
            {"cards":[{"text":"Ângulo = 30°", "x":380, "y":250, "kind":"note"}]},
            {"cards":[{"text":"Altura = 40 m", "x":520, "y":340, "kind":"data"}]}
        ]
    }
    restored = json.loads(json.dumps(example, ensure_ascii=False))
    assert restored["pages"][0]["cards"][0]["text"] == "Ângulo = 30°"
    assert restored["pages"][1]["cards"][0]["text"] == "Altura = 40 m"
    assert restored["levels"][0]["dist"] != restored["levels"][1]["dist"]


def test_visual_layout():
    assert "NB_BUTTON_X1" in CREATE and "NB_BUTTON_X1" in STEP
    assert "CADERNO [C]" in CREATE
    assert "CADERNO DE INVESTIGAÇÃO" in CREATE
    assert "DADOS DISPONÍVEIS" in CREATE
    assert '"NOVA NOTA"' in CREATE and '"DUPLICAR"' in CREATE
    assert '"EXCLUIR"' in CREATE and '"EDITAR"' in CREATE
    assert '"SALVAR"' in CREATE and '"CANCELAR"' in CREATE
    assert "notebook_draw_editor();" in CREATE
    assert "Salvo no computador" in CREATE
    assert 'notebook_last_save_ok ? "Salvo no computador" : "Falha ao salvar"' in CREATE
    assert "ui_card(328,102,1255,635" in CREATE
    assert "ui_card(339,180,1242,619" in CREATE
    assert "ui_card(25,102,314,634" in CREATE
    assert 'notebook_button(1082,27,1238,76,"FECHAR [C]"' in CREATE
    assert 'notebook_switch_page(-1)' in CREATE and 'notebook_switch_page(1)' in CREATE
    assert 'ui_text(687,41,"FASE "' in CREATE
    assert "window_set_min_width(960)" in CREATE

    # Não adicionar novos recursos .yy manualmente nesta atualização.
    proj = json.loads((ROOT / "projeto-software-educativo/projeto-software-educativo.yyp")
                      .read_text(encoding="utf-8"))
    names = {r["id"]["name"] for r in proj["resources"]}
    assert names == {"obj_app", "rm_main"}

    for script in (CREATE, STEP, DRAW):
        balanced_gml(script)


if __name__ == "__main__":
    test_model_and_data()
    test_keyboard_and_drag()
    test_save_restore()
    test_visual_layout()
    print("OK: caderno, cliques, arraste, notas, UTF-8, páginas e layout.")
