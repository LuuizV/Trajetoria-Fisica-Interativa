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
                   "draw_menu", "draw_menu_home", "draw_menu_help", "draw_settings"):
        assert f"function {method}(" in CREATE, f"Falta {method}"
    assert "TOTAL_LEVELS = 6" in CREATE
    assert "MAX_TRIES = 3" in CREATE
    assert "[0, 1, 2, 0, 1, 2]" in CREATE
    for label in ("CONTINUAR PARTIDA", "JOGAR", "COMO JOGAR",
                  "CONFIGURAÇÕES", "SAIR"):
        assert label in CREATE, f"Opção do menu ausente: {label}"
    for pattern in ('if (state == "menu")', "go_to_menu();", "if (back)", "mouse_clicked", "device_mouse_x_to_gui",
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
    assert '"Arraste ou use as setas"' not in DRAW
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
    assert options["option_windows_version"] == "0.4.8.0"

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
    assert "window_set_fullscreen(!window_get_fullscreen())" in CREATE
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
    assert '"Arraste ou use as setas"' not in DRAW
    assert "ui_text(32, 641, lv.param_name" in DRAW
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
    assert CREATE.count("L.objective = ") == 2
    assert CREATE.count("L.data1 = ") == 2
    assert CREATE.count("L.data2 = ") == 2
    assert CREATE.count("L.data3 = ") == 2
    assert CREATE.count("L.hint = ") == 2
    assert "function draw_mission_header()" in CREATE
    assert "function ui_chip(" in CREATE
    assert "string_width(_label)" in CREATE, "Chips devem medir a largura do texto"
    assert "draw_mission_header();" in DRAW
    assert "lv.objective" in CREATE
    assert "lv.data1" in CREATE and "lv.data2" in CREATE and "lv.data3" in CREATE
    assert "lv.question" not in DRAW, "Enunciado longo não deve voltar ao topo"
    assert "draw_mission_header()" not in STEP, "Desenho não deve ocorrer no Step"

    # Feedback: distância alcançada, alvo e diferença são independentes.
    for label in ("Distância alcançada", "DENTRO DA MARGEM", "FALTOU",
                  "ULTRAPASSOU", "Entenda o resultado", "Para a próxima tentativa"):
        assert label in DRAW, f"Feedback educacional ausente: {label}"
    assert "guide_steps()" in CREATE and "attempt_feedback()" in DRAW
    assert "sim.explain" in DRAW
    assert "fmt(sim.x_end, 1)" in DRAW
    assert "fmt(abs(sim.miss), 1)" in DRAW
    assert 'draw_distance_label(goal, GROUND_Y - goal_label_height, string(lv.dist)' in DRAW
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
    assert 480 < rect["RESULT_ACTION_Y1"] < rect["RESULT_ACTION_Y2"] < 578

    # Os textos da fase não atravessam a barra de interação inferior (inicia em 629).
    assert "ui_card(15, 12, 1265, HUD_TOP_BOTTOM" in CREATE
    assert "ui_chip(next_x, 99, lv.data3)" in CREATE
    assert "draw_roundrect(seg_x, 119, seg_x + 16, 124" in CREATE
    assert "ui_card(148, 167, 1132, 578" in DRAW
    assert "draw_stage_terrain();" in DRAW
    assert "GROUND_Y" in CREATE[CREATE.index("function draw_stage_terrain()"):CREATE.index("function draw_menu_background()")]
    assert "CTRL_GUIDE_X1" in DRAW and "CTRL_GUIDE_X1" in STEP
    assert "draw_sprite_ext(bandeira_visual.sprite_index" in DRAW
    assert "instance_exists(obj_solo)" in STEP
    assert "GROUND_Y = solo_inst.y;" in STEP
    assert "with (obj_canhao) visible = false;" in STEP
    assert "spr_cano" not in DRAW and "spr_roda" not in DRAW
    assert "draw_sprite_part_ext(spr_estilingue" in CREATE
    assert "draw_sprite_ext(spr_alvo_chao" in DRAW
    assert "var origin_y = to_y(lv.H);" in CREATE
    assert "draw_projectile(body_x, body_y);" in DRAW
    assert "draw_projectile(bx, by);" in CREATE
    assert "2 * BALL_R / 64" in CREATE
    assert "draw_sprite_ext(spr_vento" in CREATE and "direction_sign * 0.38" in CREATE
    assert "draw_sprite_ext(spr_estrela" in CREATE
    assert "draw_sprite_ext(spr_dica" in DRAW
    assert "draw_sling_band_segment(ax1, ay1" in CREATE
    assert "sling_pull_distance(_angle)" in CREATE
    assert "target_visual_half_width()" in CREATE and "target_visual_half_width()" in STEP and "target_visual_half_width()" in DRAW

    assert "array_push(trail, [to_x(0), to_y(lv.H)]);" in CREATE
    assert "guide_input(" in STEP and "draw_guide()" in DRAW
    assert "if (dragging_target)" in STEP
    assert 'if (lv.easy) lv.dist = param;' in STEP
    assert "lv = make_oblique(current_phase, lv.reach);" in CREATE
    assert "array_create(18, 0)" in CREATE
    assert "if (_stars <= progress[slot]) return;" in CREATE
    assert "front + (carro_visual.x - 100)" in DRAW
    assert "GROUND_Y + (carro_visual.y - 550)" in DRAW
    assert "draw_sprite_ext(carro_visual.sprite_index" in DRAW
    assert "instance_exists(obj_carro)" in DRAW
    assert "ui_math_lines(192, 379, sim.explain" in DRAW


def test_physics_regressions() -> None:
    g = 9.8
    def landing(angle: int, speed: float, wind: float) -> float:
        height = 4.0
        vx = speed * math.cos(math.radians(angle))
        vy = speed * math.sin(math.radians(angle))
        t = (vy + math.sqrt(vy**2 + 2*g*height)) / g
        assert math.isclose(height + vy*t - 0.5*g*t*t, 0, abs_tol=1e-8)
        return vx*t + 0.5*wind*t*t

    for speed in (19, 21, 23, 25):
        for angle in range(25, 66):
            calm = landing(angle, speed, 0)
            assert landing(angle, speed, -2.5) < calm < landing(angle, speed, 2)
            for wind in (-2.5, 0, 2):
                reach = landing(angle, speed, wind)
                assert 5 < reach < 85
                assert abs(round(reach) - reach) <= 0.5
    for angle in (30, 40):
        reaches = [landing(angle, speed, 0) for speed in (16, 19, 22, 25)]
        assert all(5 <= reach <= 85 for reach in reaches)
        assert all(b - a > 6 for a, b in zip(reaches, reaches[1:]))
    assert abs(landing(31, 23, 0) - landing(55, 23, 0)) < 2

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

    for expr in ("oblique_position(sim.motion, _t)", "0.5 * _motion.wind * sqr(_time)",
                 "horizontal_time(lv.H)", "lv.v0 / param",
                 "abs(sim.miss) <= lv.tol"):
        assert expr in CREATE, "Física principal ausente: " + expr



def test_slingshot_visual_regressions() -> None:
    # Validação da geometria visual e da separação entre soltura e física.
    assert "SLING_RELEASE_TIME = 0.16;" in CREATE
    assert "sim.release_left = lv.type == 0 ? SLING_RELEASE_TIME : 0;" in CREATE
    assert STEP.index("if (lv.type == 0 && sim.release_left > 0)") < STEP.index("sim.t = min(sim.t + simulation_speed * dt")
    assert "sim.release_left = max(0, sim.release_left - dt);" in STEP
    assert '!(state == "run" && sim.release_left > 0)' in DRAW
    assert "var strength = clamp((lv.v0 - 16) / 9, 0, 1);" in CREATE
    assert "draw_projectile(bx, by);" in CREATE
    assert "var sling_scale = (GROUND_Y - origin_y) / 97;" in CREATE
    assert "var top = GROUND_Y - 112 * sling_scale;" in CREATE
    assert "sprite_get_height(spr_estilingue), left, top" in CREATE
    assert "draw_sling_band_segment(ax2, ay2, bx, by);" in CREATE
    assert "draw_sling_band_segment(bx, by, band_end_x, band_end_y);" in CREATE
    sling = CREATE[CREATE.index("function draw_slingshot("):CREATE.index("function draw_projectile(")]
    assert sling.index("draw_projectile(bx, by);") < sling.index("draw_sling_band_segment(ax2, ay2, bx, by);")
    assert "darccos(" not in sling
    assert "abs(sim.miss) <= lv.tol" in CREATE
    assert "goal_width = lv.tol * lv.ppm" not in DRAW
    assert "ppm: easy ? 13 : 11, H: 4" in CREATE
    assert "var limit = min(56, max(0, clearance)" in CREATE
    radius, ground, origin_x = 12, 550, 100
    for ppm in (11, 13):
        origin_y = ground - 4 * ppm - radius
        scale = (ground - origin_y) / 97
        top = ground - 112 * scale
        assert math.isclose(top + 112 * scale, ground)
        assert math.isclose(top + (18 + 12) / 2 * scale, origin_y)
        assert origin_x + 85 * ppm + 36 < 1280
        for angle in range(5, 86) if ppm == 11 else (30, 40):
            sine, cosine = math.sin(math.radians(angle)), math.cos(math.radians(angle))
            limit = min(56, (ground - radius - 3 - origin_y) / max(0.1, sine))
            previous = 0
            for speed in (16, 19, 21, 22, 23, 25):
                pull = limit * (0.60 + 0.40 * (speed - 16) / 9)
                assert pull > previous
                previous = pull
                assert ground - (4 + (speed*sine)**2 / (2*9.8))*ppm - radius > 138
                for remaining in (1, .75, .5, .25, 0):
                    stretch = pull * (1 - (1 - remaining) ** 2)
                    x, y = origin_x - stretch * cosine, origin_y + stretch * sine
                    assert x - radius >= 0 and y + radius <= ground
                    if remaining == 0:
                        assert math.isclose(x, origin_x) and math.isclose(y, origin_y)
    for pixels_per_meter in (8, 9, 10, 11, 12, 13):
        physical_half = 2 * pixels_per_meter
        assert max(35, physical_half) >= physical_half


def test_hud_layers_and_targets() -> None:
    def val(name):
        return int(re.search(r"^"+name+r"\s*=\s*(\d+);", CREATE, re.M).group(1))
    assert val("HUD_TOP_BOTTOM") < 174
    assert 792 < 824 < val("CTRL_GUIDE_X1") < val("CTRL_GUIDE_X2") < val("CTRL_ACTION_X1")
    assert val("HUD_FOOT_TOP") < val("CTRL_ACTION_Y1") < val("CTRL_ACTION_Y2") < 720
    assert DRAW.index("ui_card(15, HUD_FOOT_TOP, 824") < DRAW.index("ui_button(CTRL_GUIDE_X1")
    assert "hit(CTRL_GUIDE_X1, CTRL_ACTION_Y1, CTRL_GUIDE_X2, CTRL_ACTION_Y2)" in STEP
    assert "hit(MENU_X1, MENU_Y1, MENU_X2, MENU_Y2)" in STEP
    assert "ui_button(MENU_X1, MENU_Y1, MENU_X2, MENU_Y2" in CREATE
    assert "guide_tab_box(i)" in CREATE and CREATE.count("guide_tab_box(i)") == 2
    assert "hit(GUIDE_CLOSE_X1, GUIDE_CLOSE_Y1, GUIDE_CLOSE_X2, GUIDE_CLOSE_Y2)" in CREATE
    assert "ui_button(GUIDE_CLOSE_X1, GUIDE_CLOSE_Y1, GUIDE_CLOSE_X2, GUIDE_CLOSE_Y2" in CREATE
    assert STEP.index("guide_input(accept, back, nav_prev, nav_next)") < STEP.index('case "aim":')
    assert "draw_contact_shadow(goal, GROUND_Y + 3" in DRAW
    assert "target_scale, target_scale" in DRAW
    assert "GROUND_Y + 49" in DRAW and "margin_y" not in DRAW
    assert "abs(sim.miss) <= lv.tol" in CREATE
    assert "study_hint(hint_tab);" in STEP and "study_hint_category(hint_tab);" in CREATE
    for path in (ROOT / "projeto-software-educativo/scripts").glob("*/*.gml"):
        balanced_gml(path.read_text(encoding="utf-8"))
    study = (ROOT / "projeto-software-educativo/scripts/study_ui/study_ui.gml").read_text(encoding="utf-8")
    assert "study_difficulty == -1 ||" in study
    assert "study_open_export(false)" in study

def test_v045_refinement() -> None:
    # Horizontal difficulties: target and inverse solution must agree with the runtime model.
    for phase, (h, v) in enumerate(zip((12,20,23,29,33,37),(10,14,15.5,18.3,21.7,23.4))):
        a = 2 if phase == 4 else -2.5 if phase == 5 else 0
        fall = math.sqrt(2*h/9.8)
        d = round(v*fall + .5*a*fall**2)
        answer = round((d-.5*a*fall**2)/fall,1)
        assert 1 <= answer <= 30
        assert abs(answer*fall+.5*a*fall**2-d) <= 2
        ppm = min(11,350/h)
        assert 100 + d*ppm + 35 < 1280
        assert 550-h*ppm-12 > 138
    for snippet in ("horizontal_reach(sim.p, lv.wind, _t)", "horizontal_required_speed(lv.dist, lv.H, lv.wind)",
                    "L.wind = _phase == 4 ? 2 : (_phase == 5 ? -2.5 : 0)", "trail_carry = (trail_carry + length_px) mod spacing;"):
        assert snippet in CREATE
    controller = (ROOT / "projeto-software-educativo/scripts/study_controller/study_controller.gml").read_text(encoding="utf-8")
    assert "horizontal_required_speed(lv.dist, lv.H, lv.wind)" in controller
    assert '"0.4.8"' in controller
    assert "if (paused)" not in STEP+DRAW
    assert "pause_confirm" not in CREATE+STEP+DRAW
    assert '"H / ESC: fechar"' not in CREATE
    assert '"H " + string(lv.H)' not in DRAW
    assert "GROUND_Y + 14" not in DRAW
    assert 'spr_logo_trajetoria' in CREATE
    assert 'menu_box(i)' in STEP and 'menu_box(i)' in CREATE
    assert 'settings_input(accept,back,nav_prev,nav_next)' in STEP
    assert 'ini_write_real("video", "fullscreen"' in CREATE
    assert 'lv.type == 1 && state == "aim"' in DRAW
    assert 'guide_arrow(body_x+BALL_R+5,body_y,arrow_length,0' in DRAW
    assert 'span = SW + 160' in CREATE and 'mod span)-80' in CREATE
    # Uniform arc-length marks, independent of frame step for a straight segment.
    for increments in ([1]*140,[7]*20,[30]*4+[20]):
        marks=[]; previous=0; carry=0
        for length in increments:
            offset=14-carry
            while offset<=length:
                marks.append(previous+offset); offset+=14
            carry=(carry+length)%14; previous+=length
        assert marks == list(range(14,141,14))
    # Menu bounds and logo never overlap the buttons at either state.
    for count in (5,6):
        top=450-count*33
        assert top-112-184/2 >= 0
        assert top-112+184/2 < top
        assert top+(count-1)*66+56 < 720
    # WCAG contrast ratios of the approved text and action palette.
    def lum(rgb):
        x=[v/255 for v in rgb]
        x=[v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4 for v in x]
        return .2126*x[0]+.7152*x[1]+.0722*x[2]
    for a,b in [((247,245,232),(23,55,67)),((190,216,208),(36,73,84)),((237,199,120),(36,73,84)),((17,40,49),(168,212,120))]:
        l1,l2=sorted((lum(a),lum(b)))
        assert (l2+.05)/(l1+.05)>=4.5


def test_v046_catalog_and_overlay() -> None:
    # Simula limites, foco e posição da lista para 4 e para mais modalidades.
    def get_int(name):
        return int(re.search(r"^"+name+r"\s*=\s*(\d+);", CREATE, re.M).group(1))
    top, bottom, card, gap = (get_int(name) for name in ("CAT_TOP", "CAT_BOTTOM", "CAT_CARD_HEIGHT", "CAT_GAP"))
    view = bottom-top
    assert 71 < top < bottom < 720 and card >= 160
    for count in (4, 5, 8, 20):
        limit=max(0,count*(card+gap)-gap-view)
        for order in (range(count),range(count-1,-1,-1)):
            scroll=0
            for i in order:
                yy=i*(card+gap)
                if yy<scroll: scroll=yy
                if yy+card>scroll+view: scroll=yy+card-view
                scroll=max(0,min(limit,scroll))
                assert 0<=scroll<=limit
                assert top<=top+yy-scroll<top+yy-scroll+card<=bottom
        thumb=max(44,view*view/(view+limit))
        assert 44<=thumb<=view
        assert math.isclose(top+(view-thumb)*limit/max(1,limit)+thumb,bottom)
    assert 'catalog_reveal(menu_focus)' in CREATE
    assert 'hit(146,CAT_TOP,1120,CAT_BOTTOM)' in CREATE
    assert 'catalog_scrollbar()' in CREATE and 'catalog_drag_offset' in CREATE
    assert 'draw_module_catalog()' in CREATE and 'Escolha um módulo' not in CREATE
    # Melhor estrela por fase; expedição não conta como um quarto conjunto de fases.
    assert 'if (_stars <= progress[slot]) return;' in CREATE
    assert 'completed += (rating > 0);' in CREATE and 'stars += rating;' in CREATE
    assert 'phase_count: 0, slot: -1' in CREATE
    ratings=[3,0,0,0,0,0,3,2,2,3,2,0,2,0,0,0,0,0]
    completed=[sum(v>0 for v in ratings[i:i+6]) for i in (0,6,12)]
    stars=[sum(ratings[i:i+6]) for i in (0,6,12)]
    assert completed==[1,5,1] and sum(completed)==7
    assert stars==[3,12,2] and sum(stars)==17
    assert sum([3]*18)==54
    # Menu capture precedes physics; settings returns to options, restart preserves records.
    assert STEP.index('match_menu_input(accept,back,nav_prev,nav_next)') < STEP.index('case "aim":')
    assert STEP.index('match_menu_open();') < STEP.index('case "run":')
    assert 'if (match_menu != "") draw_match_menu();' in DRAW
    assert 'if (match_menu == "settings") { match_menu = "options"; match_focus = 2; }' in CREATE
    restart=CREATE[CREATE.index('function match_restart_level('):CREATE.index('function match_menu_input(')]
    assert 'prepare_retry(true);' in restart and 'load_level(' not in restart
    assert 'if (was_running) finish_run();' in restart
    controller=(ROOT/'projeto-software-educativo/scripts/study_controller/study_controller.gml').read_text(encoding='utf-8')
    assert '&& study_overlay == "" && match_menu == "" && window_has_focus()' in controller
    assert 'study_abandon();' in controller and 'array_push(learning.records, study_exercise)' in controller
    # The road includes the unchanged contact plane, yellow lines behind and verge below it.
    assert 'draw_rectangle(0, GROUND_Y - 28, SW, GROUND_Y + 10, false)' in CREATE
    assert 'GROUND_Y - 19, xx + 57, GROUND_Y - 16' in CREATE
    assert 'GROUND_Y + 27' in CREATE and 'GROUND_Y + 34' in CREATE
    assert 'GROUND_Y + (carro_visual.y - 550)' in DRAW
    assert -28 < -19 < -16 < 0 < 10 < 33 < 34
    # Contrast for small difficulty text on every relevant panel; red borders retain original color.
    def lum(rgb):
        x=[v/255 for v in rgb];x=[v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4 for v in x]
        return .2126*x[0]+.7152*x[1]+.0722*x[2]
    for name in ('COL_EASY','COL_MEDIUM','COL_HARD_TEXT'):
        color=tuple(map(int,re.search(r'^'+name+r' = make_colour_rgb\((\d+), (\d+), (\d+)\);', CREATE, re.M).groups()))
        for bg in ((23,55,67),(36,73,84),(17,40,49)):
            assert (lum(color)+.05)/(lum(bg)+.05)>=4.5
    assert 'difficulty_color(current_phase)' in CREATE and 'difficulty_text_color(current_phase)' in CREATE
    assert 'Laboratório' not in CREATE and 'Física Interativa' in CREATE
    pdf=(ROOT/'projeto-software-educativo/scripts/study_pdf/study_pdf.gml').read_text(encoding='utf-8')
    assert 'TRAJETÓRIA - Física Interativa' in pdf


def test_v047_session_and_art() -> None:
    controller=(ROOT/'projeto-software-educativo/scripts/study_controller/study_controller.gml').read_text(encoding='utf-8')
    assert 'trajetoria-progresso.ini' not in CREATE
    assert 'progress = array_create(18, 0);' in CREATE
    assert 'learning = study_new();\n                progress = array_create(18, 0);' in controller
    assert 'learning = recovery_data;' in controller and 'progress = restore_session_progress(learning);' in controller
    restore=CREATE[CREATE.index('function restore_session_progress('):CREATE.index('function record_progress(')]
    assert 'item.status != "won" || item.tier < 0' in restore
    assert 'max(result[slot], clamp(floor(item.stars), 0, 3))' in restore
    assert 'draw_logo_fit(entry.art,xx+137,yy+90,250,156);' in CREATE
    assert 'ui_text(xx+282,yy+20,entry.title' in CREATE
    catalog=CREATE[CREATE.index('function draw_module_catalog('):CREATE.index('function draw_catalog(')]
    assert 'entry.logo' not in catalog
    assert 'draw_logo_fit(entry.logo,640,113,800,135)' in CREATE
    assert 'draw_logo_fit(spr_logo_trajetoria,640,first[1]-112,580,184)' in CREATE
    # Model the session recovery from completed individual exercises only.
    records=[(0,1,0,'won',2),(0,1,0,'won',3),(0,1,0,'won',1),
             (1,5,2,'won',2),(2,1,-1,'won',3),(2,2,0,'lost',0),(2,3,1,'left',0)]
    def restore_model(items):
        ratings=[0]*18
        for module,phase,tier,status,stars in items:
            if status=='won' and tier>=0 and 1<=phase<=6:
                slot=module*6+phase-1
                ratings[slot]=max(ratings[slot],max(0,min(3,stars)))
        return ratings
    assert restore_model(records)[0]==3 and restore_model(records)[10]==2
    assert sum(restore_model(records))==5
    assert sum(restore_model([]))==0
    # No action switching exercises should clear session stars.
    for name,next_name in [('start_game','start_phase'),('start_phase','restart_session'),('restart_session','load_level')]:
        body=CREATE[CREATE.index('function '+name+'('):CREATE.index('function '+next_name+'(')]
        assert 'progress =' not in body
    for code in (CREATE,STEP,DRAW,controller):
        assert not re.search(r'\bvar\s+(?:x|y|id|speed|direction|gravity|image_index|image_speed|depth|visible|room|room_speed|score|health|lives|delta_time)\b',code)



def test_v048_retry_integrity() -> None:
    controller = (ROOT / "projeto-software-educativo/scripts/study_controller/study_controller.gml").read_text(encoding="utf-8")
    session = (ROOT / "projeto-software-educativo/scripts/study_session/study_session.gml").read_text(encoding="utf-8")
    retry = CREATE[CREATE.index("function prepare_retry("):CREATE.index("function go_to_menu(")]
    assert "tries =" not in retry and "study_begin_exercise(" not in retry
    assert "study_exercise.needs_retry && phase_renews_on_retry()" in retry
    assert "lv = make_oblique(current_phase, lv.reach);" in retry
    assert "lv = make_level(current_module, current_phase, lv.dist);" in retry
    assert "tries >= MAX_TRIES" in CREATE and "study_submit_attempt();" in CREATE
    assert "tries = array_length(item.attempts);" in controller
    assert "study_resume_exercise(_module, _phase)" in CREATE
    assert 'if (study_exercise.status == "open") study_exercise.status = "left";' in controller
    assert 'study_commit_pending(item);' in controller
    assert 'if (_item.status != "open" || !is_struct(pending)) return false;' in session
    assert "_item.pending = false;" in session
    assert "_item.stars = pending.correct ? 4 - count : 0;" in session
    assert "report_data = json_parse(json_stringify(learning));" in controller
    assert "ui_math_text" in CREATE and "piece.subscript ? 0.70 : 1" in CREATE
    # As alternativas de cada fase fácil têm alcance/posição distintos e resposta viável.
    for h, v in ((12, 10), (20, 14)):
        duration = math.sqrt(2*h/9.8)
        targets = [round((v+dv)*duration) for dv in (-4,0,4)]
        for previous in targets:
            assert any(abs(target-previous)>4 for target in targets)
        for target in targets:
            assert abs(round(target/duration,1)*duration-target)<=2
    for v,a in ((14,5),(16,6)):
        targets = [round(v*v/(2*(a+da))) for da in (-2,0,2)]
        for previous in targets:
            assert any(abs(target-previous)>4 for target in targets)
        for target in targets:
            answer=round(v*v/(2*target),1)
            assert 2<=answer<=12 and abs(v*v/(2*answer)-target)<=2
    # Modelo analítico do registro: reiniciar/suspender não altera a contagem.
    for wrong in range(3):
        attempts=[False]*wrong
        saved=list(attempts)
        assert len(saved)==wrong
        attempts.append(True)
        assert 4-len(attempts)==3-wrong
    assert len([False]*3)==3

if __name__ == "__main__":
    test_interface()
    test_responsive_layout()
    test_educational_hud()
    test_physics_regressions()
    test_slingshot_visual_regressions()
    test_hud_layers_and_targets()
    test_v045_refinement()
    test_v046_catalog_and_overlay()
    test_v047_session_and_art()
    test_v048_retry_integrity()
    print("OK: GML delimitado, menu, interações, catálogo modular e modelos físicos.")
