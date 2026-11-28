#!/usr/bin/env python3
"""Regressões do simulador reaproveitado e da navegação. NÃO compila GML."""
from __future__ import annotations

import math
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OBJ = ROOT / "projeto-software-educativo" / "objects" / "obj_app"
CREATE = (OBJ / "Create_0.gml").read_text(encoding="utf-8")
STEP = (OBJ / "Step_0.gml").read_text(encoding="utf-8")
DRAW = (OBJ / "Draw_64.gml").read_text(encoding="utf-8")


def balanced_gml(source: str) -> None:
    """Checa agrupamento básico sem confundir delimitadores em strings/comentários."""
    pairs = {")": "(", "]": "[", "}": "{"}
    stack: list[str] = []
    state = "code"
    i = 0
    while i < len(source):
        c = source[i]
        n = source[i + 1] if i + 1 < len(source) else ""
        if state == "line_comment":
            if c == "\n":
                state = "code"
        elif state == "block_comment":
            if c == "*" and n == "/":
                state = "code"
                i += 1
        elif state in ("single_string", "double_string"):
            quote = "'" if state == "single_string" else '"'
            if c == "\\":
                i += 1
            elif c == quote:
                state = "code"
        elif c == "/" and n == "/":
            state = "line_comment"
            i += 1
        elif c == "/" and n == "*":
            state = "block_comment"
            i += 1
        elif c == '"':
            state = "double_string"
        elif c == "'":
            state = "single_string"
        elif c in "([{":
            stack.append(c)
        elif c in ")]}":
            assert stack and stack.pop() == pairs[c], "Agrupamento GML incompatível"
        i += 1
    assert not stack and state in ("code", "line_comment"), "GML incompleto"


def test_interface() -> None:
    assert re.search(r'^\s*state\s*=\s*"menu"', CREATE, re.M)
    for method in ("start_game", "load_level", "state_at", "launch",
                   "finish_run", "make_explain", "go_to_menu", "resume_game",
                   "draw_menu", "draw_menu_home", "draw_menu_help", "draw_menu_about"):
        assert f"function {method}(" in CREATE, f"Falta {method}"
    assert "TOTAL_LEVELS = 6" in CREATE
    assert "MAX_TRIES = 3" in CREATE
    assert "[0, 1, 2, 0, 1, 2]" in CREATE
    for label in ("CONTINUAR EXPEDIÇÃO", "NOVA EXPEDIÇÃO", "COMO JOGAR",
                  "SOBRE O JOGO", "COMEÇAR EXPEDIÇÃO", "SAIR"):
        assert label in CREATE, f"Opção do menu ausente: {label}"
    for pattern in ('if (state == "menu")', "if (paused)", "if (back)",
                    "if (pause_confirm)", "mouse_clicked", "device_mouse_x_to_gui",
                    "mouse_check_button(mb_left)", "delta_time / 1000000"):
        assert pattern in STEP, f"Navegação/tempo ausente: {pattern}"
    assert "game_end()" not in STEP, "Esc não deve encerrar o jogo sem confirmação"
    assert "if (state == \"menu\")" in DRAW and "draw_menu();" in DRAW
    assert "ui_button(974, 646, 1252, 704" in DRAW
    assert "ui_button(852, 455, 1247, 515" in DRAW
    assert "draw_set_font(fonte_corpo);" in DRAW, "Fonte principal ausente no Draw"
    assert "draw_set_font(-1);" in DRAW, "Estado de fonte não restaurado no final"
    assert "function carregar_fonte_ui(" in CREATE
    assert 'font_add("Segoe UI"' in CREATE and 'font_add("Arial"' in CREATE
    assert 'false, 32, 255' in CREATE, "Alfabeto português precisa do intervalo Latin-1"
    assert "font_delete(" in CREATE, "Fontes dinâmicas devem ser liberadas na saída"
    assert "draw_set_font(fonte_corpo);" in CREATE, "Texto de ajuda sem fonte selecionada"
    assert "function ui_step_button(" in CREATE
    assert "ui_step_button(444, 650, 500, 696" in DRAW
    assert "ui_step_button(886, 650, 942, 696" in DRAW
    assert "mouse_clicked && hit(444, 650, 500, 696)" in STEP
    assert "mouse_clicked && hit(886, 650, 942, 696)" in STEP
    assert '"SOBRE O TRAJETÓRIA"' not in CREATE
    assert '"FEEDBACK"' not in CREATE
    assert '"Passou "' not in CREATE
    assert "≈" not in CREATE, "Símbolo fora do intervalo Latin-1"
    # String literal deve conter apenas caracteres cobertos pelas fontes criadas.
    # Os comentários podem conter outros símbolos sem afetar a UI.
    for filename, gml in (("Create_0", CREATE), ("Step_0", STEP), ("Draw_64", DRAW)):
        for literal in re.findall(r'"(?:\\.|[^"\\])*"', gml):
            assert all(ord(ch) <= 255 for ch in literal[1:-1]), (
                f"Caractere não coberto pela fonte no evento {filename}: {literal!r}"
            )
    for gml in (CREATE, STEP, DRAW):
        balanced_gml(gml)


def test_physics_regressions() -> None:
    g = 9.8
    # Gerador original de lançamento oblíquo: todas as combinações precisam
    # aceitar um ângulo inteiro na faixa do controle com margem de 2 metros.
    for v in (20, 22, 25, 28, 30):
        for angle in range(20, 71):
            target = round(v * v * math.sin(math.radians(2 * angle)) / g)
            dif = min(abs(v*v*math.sin(math.radians(2*theta))/g - target)
                      for theta in range(5, 86))
            assert dif <= 2, ("Oblíquo sem solução", v, angle, dif)

    # Lançamento horizontal, parâmetro com casas decimais.
    for h in (20, 25, 30, 35, 40):
        t = math.sqrt(2*h/g)
        for v in range(8, 23):
            target = round(v * t)
            best_v = min(30, max(1, round((target / t) * 10) / 10))
            assert abs(best_v*t - target) <= 2

    # Frenagem MRUV com início em repouso final.
    for speed in (15, 20, 25):
        for a in (4, 5, 6, 8):
            target = round(speed*speed/(2*a))
            best_a = min(12, max(2, round((speed*speed/(2*target))*10)/10))
            assert abs(speed*speed/(2*best_a) - target) <= 2

    for expr in ("lv.v0 * dcos(sim.p)", "lv.v0 * dsin(sim.p)",
                 "sqrt(2 * lv.H / G)", "lv.v0 / param",
                 "abs(sim.miss) <= lv.tol"):
        assert expr in CREATE, "Física principal ausente: " + expr


if __name__ == "__main__":
    test_interface()
    test_physics_regressions()
    print("OK: GML delimitado, menu, interações, seis fases e modelos físicos.")
