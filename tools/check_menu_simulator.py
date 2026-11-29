#!/usr/bin/env python3
"""Regressões do simulador reaproveitado e da navegação. NÃO compila GML."""
from __future__ import annotations

import math
import re
import json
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
    assert '"MOVIMENTO EM TEMPO REAL"' not in DRAW, "Painel de telemetria nao deve ser exibido"
    assert "var tele = state_at(sim.t);" not in DRAW, "Bloco de telemetria antigo retornou"
    assert "ui_button(CTRL_ACTION_X1, CTRL_ACTION_Y1" in DRAW
    assert "ui_button(RESULT_ACTION_X1, RESULT_ACTION_Y1" in DRAW
    assert "draw_set_font(fonte_corpo);" in DRAW, "Fonte principal ausente no Draw"
    assert "draw_set_font(-1);" in DRAW, "Estado de fonte não restaurado no final"
    assert "function carregar_fonte_ui(" in CREATE
    assert 'font_add("Segoe UI"' in CREATE and 'font_add("Arial"' in CREATE
    assert 'false, 32, 255' in CREATE, "Alfabeto português precisa do intervalo Latin-1"
    assert "font_delete(" in CREATE, "Fontes dinâmicas devem ser liberadas na saída"
    assert "draw_set_font(fonte_corpo);" in CREATE, "Texto de ajuda sem fonte selecionada"
    assert "function ui_step_button(" not in CREATE, "Botões +/- não devem ser desenhados"
    assert "ui_step_button(" not in DRAW, "Botões +/- não devem ser desenhados"
    assert "CTRL_DEC_X1" not in CREATE and "CTRL_INC_X1" not in CREATE
    assert "CTRL_DEC_X1" not in STEP and "CTRL_INC_X1" not in STEP
    assert "fmt(param, lv.dec) + lv.unit" in DRAW, "Valor do cursor não pode ser fixo"
    assert "ui_text(marker_x, CTRL_SLIDER_VALUE_Y" in DRAW, "Valor sob o marcador ausente"
    assert "fmt(lv.pmin, lv.dec)" in DRAW and "fmt(lv.pmax, lv.dec)" in DRAW
    assert '"Arraste ou use as setas"' in DRAW
    assert "if (key_rep(vk_right)) delta = lv.fine;" in STEP
    assert "if (key_rep(vk_left)) delta = -lv.fine;" in STEP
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



def test_responsive_layout() -> None:
    options = json.loads((ROOT / "projeto-software-educativo/options/windows/options_windows.yy")
                         .read_text(encoding="utf-8"))
    assert options["option_windows_resize_window"] is True
    assert options["option_windows_allow_fullscreen_switching"] is True
    assert options["option_windows_version"] == "0.1.7.0"

    # O tamanho lógico é sempre 1280x720; a janela pode mudar sem distorcer.
    assert "display_set_gui_size(1280, 720)" not in CREATE
    assert "function atualizar_gui_responsiva()" in CREATE
    assert "display_set_gui_maximise(gui_escala, gui_escala, gui_margem_x, gui_margem_y);" in CREATE
    assert "gui_escala = min(largura / SW, altura / SH)" in CREATE
    assert "gui_margem_x = (largura - SW * gui_escala) * 0.5" in CREATE
    assert "gui_margem_y = (altura - SH * gui_escala) * 0.5" in CREATE
    assert "window_set_min_width(960)" in CREATE
    assert "window_set_min_height(540)" in CREATE
    assert "atualizar_gui_responsiva();" in STEP
    assert STEP.index("atualizar_gui_responsiva();") < STEP.index("device_mouse_x_to_gui(0)")
    assert "window_set_fullscreen(!window_get_fullscreen())" in STEP
    assert "CTRL_SLIDER_X1" in DRAW and "CTRL_SLIDER_X1" in STEP
    assert "CTRL_SLIDER_X2" in DRAW and "CTRL_SLIDER_X2" in STEP

    values: dict[str, int] = {}
    for name in ("SW", "SH", "CTRL_SLIDER_X1", "CTRL_SLIDER_X2",
                 "CTRL_SLIDER_Y", "CTRL_SLIDER_HIT_TOP",
                 "CTRL_SLIDER_HIT_BOTTOM", "CTRL_SLIDER_VALUE_Y",
                 "CTRL_SLIDER_LIMITS_Y", "CTRL_ACTION_X1",
                 "CTRL_ACTION_X2", "CTRL_ACTION_Y1", "CTRL_ACTION_Y2"):
        match = re.search(r"^\s*" + name + r"\s*=\s*(\d+);", CREATE, flags=re.M)
        assert match, f"Constante do layout ausente: {name}"
        values[name] = int(match.group(1))

    def v(key: str) -> int:
        return values[key]

    assert v("SW") == 1280 and v("SH") == 720
    # Regra IHC: nome e instrução à esquerda, régua larga e ação à direita.
    assert 250 < v("CTRL_SLIDER_X1") < v("CTRL_SLIDER_X2") < v("CTRL_ACTION_X1")
    assert v("CTRL_ACTION_X1") < v("CTRL_ACTION_X2") < v("SW")
    assert 629 < v("CTRL_SLIDER_LIMITS_Y") < v("CTRL_SLIDER_Y") < v("CTRL_SLIDER_VALUE_Y") < 712
    assert v("CTRL_SLIDER_HIT_TOP") <= v("CTRL_SLIDER_Y") <= v("CTRL_SLIDER_HIT_BOTTOM")
    assert 629 < v("CTRL_ACTION_Y1") < v("CTRL_ACTION_Y2") < 712

    # O problema visto na captura anterior: rótulos duplicados colidindo.
    for stale in ("SETAS/RODA:", "AJUSTE FINO", "ARRASTE PARA AJUSTAR"):
        assert f'"{stale}"' not in DRAW, f"Rótulo antigo sobreposto: {stale}"
    assert '"Arraste ou use as setas"' in DRAW
    assert "ui_text(31, 643, lv.param_name" in DRAW
    # O valor não pode coincidir com as extremidades da régua ou ficar acima do marcador.
    assert "ui_text(marker_x, CTRL_SLIDER_VALUE_Y, fmt(param, lv.dec) + lv.unit" in DRAW
    assert "ui_text(CTRL_SLIDER_X1, CTRL_SLIDER_LIMITS_Y" in DRAW
    assert "ui_text(CTRL_SLIDER_X2, CTRL_SLIDER_LIMITS_Y" in DRAW
    for val in (0, 0.25, 0.5, 0.75, 1):
        marker_x = v("CTRL_SLIDER_X1") + (v("CTRL_SLIDER_X2") - v("CTRL_SLIDER_X1")) * val
        assert v("CTRL_SLIDER_X1") <= marker_x <= v("CTRL_SLIDER_X2")

    # Todos os pontos do canvas permanecem dentro da área segura, inclusive
    # em janelas 4:3, 16:10, ultrawide e tela cheia.
    for width, height in (
        (960, 540), (1280, 720), (1366, 768), (1920, 1080),
        (1920, 1200), (1024, 768), (2560, 1440), (3440, 1440),
    ):
        scale = min(width / v("SW"), height / v("SH"))
        offset_x = (width - v("SW") * scale) / 2
        offset_y = (height - v("SH") * scale) / 2
        assert scale > 0
        assert offset_x >= -1e-6 and offset_y >= -1e-6
        assert offset_x + v("SW") * scale <= width + 1e-6
        assert offset_y + v("SH") * scale <= height + 1e-6
        for x in (v("CTRL_SLIDER_X1"), v("CTRL_SLIDER_X2"), v("CTRL_ACTION_X2")):
            window_x = offset_x + x * scale
            assert 0 <= window_x <= width
            recovered_x = (window_x - offset_x) / scale
            assert math.isclose(recovered_x, x, abs_tol=1e-6)



def test_educational_hud() -> None:
    # O cabeçalho da missão foi refeito com pergunta e três dados objetivos.
    assert CREATE.count("L.objective = ") == 3
    assert CREATE.count("L.data1 = ") == 3
    assert CREATE.count("L.data2 = ") == 3
    assert CREATE.count("L.data3 = ") == 3
    assert CREATE.count("L.hint = ") == 3
    assert "function draw_mission_header()" in CREATE
    assert "function ui_chip(" in CREATE
    assert "string_width(_label)" in CREATE, "Chips devem medir a largura do texto"
    assert "draw_mission_header();" in DRAW
    assert "lv.objective" in CREATE
    assert "lv.data1" in CREATE and "lv.data2" in CREATE and "lv.data3" in CREATE
    assert "lv.question" not in DRAW, "Enunciado longo não deve voltar ao topo"
    assert "draw_mission_header()" not in STEP, "Desenho não deve ocorrer no Step"

    # Feedback: distância alcançada, alvo e diferença são independentes.
    for label in ("DISTÂNCIA ALCANÇADA", "DENTRO DA MARGEM", "FALTOU",
                  "ULTRAPASSOU", "ENTENDA O RESULTADO", "PARA A PRÓXIMA TENTATIVA"):
        assert label in DRAW, f"Feedback educacional ausente: {label}"
    assert "lv.hint" in CREATE and "dica_contextual()" in DRAW
    assert "sim.explain" in DRAW
    assert "fmt(sim.x_end, 1)" in DRAW
    assert "fmt(abs(sim.miss), 1)" in DRAW
    assert '"ALVO " + string(lv.dist)' in DRAW
    assert '"Margem: ±" + string(lv.tol)' not in DRAW, "Texto da margem deve sair"
    assert "abs(sim.miss) <= lv.tol" in CREATE, "Tolerancia de 2 m deve continuar"

    # O CTA é clicável onde está desenhado; geometria compartilhada.
    assert "RESULT_ACTION_X1" in DRAW and "RESULT_ACTION_X1" in STEP
    assert "RESULT_ACTION_Y2" in DRAW and "RESULT_ACTION_Y2" in STEP
    rect = {}
    for name in ("RESULT_ACTION_X1", "RESULT_ACTION_X2",
                 "RESULT_ACTION_Y1", "RESULT_ACTION_Y2"):
        match = re.search(r"^\s*" + name + r"\s*=\s*(\d+);", CREATE, flags=re.M)
        assert match, f"Constante de resultado ausente: {name}"
        rect[name] = int(match.group(1))
    assert 148 < rect["RESULT_ACTION_X1"] < rect["RESULT_ACTION_X2"] < 1132
    assert 445 < rect["RESULT_ACTION_Y1"] < rect["RESULT_ACTION_Y2"] < 532

    # Os textos da fase não atravessam a barra de interação inferior (inicia em 629).
    assert "ui_card(15, 13, 1265, 174" in CREATE
    assert "ui_chip(next_x, 121, lv.data3)" in CREATE
    assert "draw_roundrect(seg_x, 161, seg_x + 26, 165" in CREATE
    assert "ui_card(148, 175, 1132, 532" in DRAW
    assert "draw_sprite_ext(solo_visual.sprite_index" in DRAW
    assert "draw_sprite_ext(bandeira_visual.sprite_index" in DRAW
    assert "draw_sprite_ext(hint_visual.sprite_index" in DRAW
    assert "instance_exists(obj_solo)" in STEP
    assert "GROUND_Y = solo_inst.y;" in STEP
    assert "instance_exists(obj_dica)" in STEP
    assert "function dica_contextual()" in CREATE
    assert "hint_open = true;" in CREATE
    assert "dica_contextual()" in DRAW
    assert "GROUND_Y = 550;" in CREATE
    assert "ORIGIN_X = canhao_inst.x;" in STEP
    assert "canhao_inst.visible = false;" in STEP, "Evita desenho duplicado da base"
    assert "var cannon = cannon_pivot();" in DRAW
    assert "draw_sprite_ext(spr_roda, 0, cannon.x, cannon.y" in DRAW
    assert "draw_sprite_ext(spr_cano, 0, cannon.x, cannon.y" in DRAW
    assert "param - CANNON_ART_ANGLE" in DRAW, "Rotacao deve compensar o angulo original"
    assert "function cannon_muzzle(" in CREATE
    assert "CANNON_MUZZLE_DX = 57;" in CREATE
    assert "CANNON_MUZZLE_DY = -30;" in CREATE
    assert "L.dist = round(cannon_range(angle, v0, L.ppm));" in CREATE
    assert "sim.t_end = cannon_flight_time(param, lv.v0, lv.ppm);" in CREATE
    assert "array_push(trail, [muzzle.x, muzzle.y]);" in CREATE
    assert "var muzzle = cannon_muzzle(sim.p);" in CREATE
    assert "s.x = muzzle_x + vx0 * _t;" in CREATE
    assert "s.y = max(0, muzzle_h + vy0 * _t - 0.5 * G * _t * _t);" in CREATE
    assert "front + (carro_visual.x - 100)" in DRAW
    assert "GROUND_Y + (carro_visual.y - 550)" in DRAW
    assert "draw_sprite_ext(carro_visual.sprite_index" in DRAW
    assert "instance_exists(obj_carro)" in DRAW
    assert "ui_wrap(192, 382, sim.explain" in DRAW


def test_physics_regressions() -> None:
    g = 9.8
    # Gerar a distância a partir da boca real do sprite em cada ângulo.
    # A primeira amostra da trajetória deve ser o centro da boca.
    pivot_x, pivot_y = 100.0, 550.0 - (98 - 31)
    image_dx, image_dy = 57.0, -30.0
    art_angle = math.degrees(math.atan2(-image_dy, image_dx))
    assert math.isclose(art_angle, 27.7585, abs_tol=0.001)

    def launch_geometry(degrees: float, speed: float):
        r = math.radians(degrees - art_angle)
        muzzle_x = pivot_x + image_dx*math.cos(r) + image_dy*math.sin(r)
        muzzle_y = pivot_y - image_dx*math.sin(r) + image_dy*math.cos(r)
        height = (550 - 8 - muzzle_y) / 11
        x0 = (muzzle_x - pivot_x) / 11
        vy = speed * math.sin(math.radians(degrees))
        vx = speed * math.cos(math.radians(degrees))
        t = (vy + math.sqrt(vy*vy + 2*g*height)) / g
        landing = x0 + vx*t
        return muzzle_x, muzzle_y, height, x0, vx, vy, t, landing

    for speed in (20, 22, 25, 28, 30):
        for angle in range(5, 86):
            mx, my, h, x0, vx, vy, t, landing = launch_geometry(angle, speed)
            # Coordenada world no tempo zero === origem da boca, sem salto.
            assert math.isclose(100 + 11*x0, mx, abs_tol=1e-8)
            assert math.isclose(550 - 8 - 11*h, my, abs_tol=1e-8)
            assert h > 0 and t > 0
            assert abs(h + vy*t - 0.5*g*t*t) < 1e-8
            assert math.isclose(x0 + vx*t, landing, abs_tol=1e-8)
            if 20 <= angle <= 70:
                target = round(landing)
                assert abs(landing-target) <= 0.5
                assert abs(landing-target) <= 2, ("Oblíquo sem solução", speed, angle)

    # Checar o pivô visual e a boca para ângulos extremos e intermediários.
    for angle in (5, 20, 30, 45, 60, 70, 85):
        mx, my, *_ = launch_geometry(angle, 25)
        assert mx > pivot_x
        assert my < pivot_y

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
    test_responsive_layout()
    test_educational_hud()
    test_physics_regressions()
    print("OK: GML delimitado, menu, interações, seis fases e modelos físicos.")
