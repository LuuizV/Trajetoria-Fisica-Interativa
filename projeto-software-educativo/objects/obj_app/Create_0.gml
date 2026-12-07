/// TRAJETORIA - Núcleo reaproveitado de Simulador_Claude (2).zip
/// Um controlador único: estado de jogo, física e interface separados por funções.

randomize();
window_set_caption("Trajetória - Laboratório Interativo de Física");

// Sistema de coordenadas lógico: o cenário mantém 16:9, sem esticar a arte.
SW = 1280;
SH = 720;

// Limites mínimos mantêm as letras legíveis mesmo com janela redimensionável.
window_set_min_width(960);
window_set_min_height(540);

gui_ultima_largura = -1;
gui_ultima_altura = -1;
gui_escala = 1;
gui_margem_x = 0;
gui_margem_y = 0;

function atualizar_gui_responsiva() {
    var largura = window_get_width();
    var altura = window_get_height();
    // Ao minimizar a janela, nunca calcular escala com altura zero.
    if (largura <= 0 || altura <= 0) return;
    if (largura == gui_ultima_largura && altura == gui_ultima_altura) return;

    gui_ultima_largura = largura;
    gui_ultima_altura = altura;
    gui_escala = min(largura / SW, altura / SH);
    gui_margem_x = (largura - SW * gui_escala) * 0.5;
    gui_margem_y = (altura - SH * gui_escala) * 0.5;

    // Dimensões do GUI e mouse compartilham as mesmas coordenadas lógicas.
    display_set_gui_maximise(gui_escala, gui_escala, gui_margem_x, gui_margem_y);
}

// Um único mapa de geometria garante equivalência entre desenho e clique.
// A barra começa imediatamente após o nome da grandeza e ocupa a área
// liberada pelos botões +/- removidos. Desenho e mouse usam estes valores.
CTRL_SLIDER_X1 = 345;
CTRL_SLIDER_X2 = 792;
CTRL_GUIDE_X1 = 837;
CTRL_GUIDE_X2 = 1005;
CTRL_SLIDER_Y = 668;
CTRL_SLIDER_HIT_TOP = 650;
CTRL_SLIDER_HIT_BOTTOM = 704;
CTRL_SLIDER_VALUE_Y = 684;
CTRL_SLIDER_LIMITS_Y = 638;
CTRL_ACTION_X1 = 1018;
CTRL_ACTION_X2 = 1264;
CTRL_ACTION_Y1 = 640;
CTRL_ACTION_Y2 = 703;
HUD_TOP_BOTTOM = 138;
HUD_FOOT_TOP = 628;
PAUSE_X1 = 1136;
PAUSE_Y1 = 22;
PAUSE_X2 = 1248;
PAUSE_Y2 = 60;
GUIDE_CLOSE_X1 = 865;
GUIDE_CLOSE_X2 = 1131;
GUIDE_CLOSE_Y1 = 530;
GUIDE_CLOSE_Y2 = 580;
// A área clicável do resultado compartilha valores com o desenho.
RESULT_ACTION_X1 = 755;
RESULT_ACTION_X2 = 1097;
RESULT_ACTION_Y1 = 503;
RESULT_ACTION_Y2 = 557;

atualizar_gui_responsiva();
G = 9.8;
GROUND_Y = 550; // referência de fallback; obj_solo na sala define a altura
ORIGIN_X = 100;
BALL_R = 12;
SLING_RELEASE_TIME = 0.16;
MAX_TRIES = 3;
TOTAL_LEVELS = 6;

COL_BG = make_colour_rgb(17, 40, 49);
COL_SURFACE = make_colour_rgb(23, 55, 67);
COL_SURFACE_2 = make_colour_rgb(36, 73, 84);
COL_STROKE = make_colour_rgb(77, 115, 120);
COL_TEXT = make_colour_rgb(247, 245, 232);
COL_MUTED = make_colour_rgb(190, 216, 208);
COL_ACCENT = make_colour_rgb(237, 199, 120);
COL_CYAN = make_colour_rgb(163, 216, 218);
COL_OK = make_colour_rgb(168, 212, 120);
COL_BAD = make_colour_rgb(255, 124, 136);
COL_GROUND = make_colour_rgb(59, 49, 62);
COL_GRASS = make_colour_rgb(87, 164, 132);
window_set_colour(COL_BG);

// Fonte de interface Windows com cobertura Latin-1 (U+0020 a U+00FF):
// acentos, cedilha, sinal de grau, símbolo de quadrado e pontuação.
// A fonte instalada no Windows é utilizada sem redistribuir arquivos TTF.
function carregar_fonte_ui(_tamanho, _negrito) {
    var id_fonte = font_add("Segoe UI", _tamanho, _negrito, false, 32, 255);
    if (id_fonte == -1) {
        id_fonte = font_add("Arial", _tamanho, _negrito, false, 32, 255);
    }
    return id_fonte; // -1 mantém a fonte padrão como último recurso.
}

fonte_corpo = carregar_fonte_ui(18, false);
fonte_destaque = carregar_fonte_ui(22, true);
fonte_titulo = carregar_fonte_ui(36, true);

function liberar_fontes_ui() {
    if (fonte_corpo != -1) font_delete(fonte_corpo);
    if (fonte_destaque != -1) font_delete(fonte_destaque);
    if (fonte_titulo != -1) font_delete(fonte_titulo);
    fonte_corpo = -1;
    fonte_destaque = -1;
    fonte_titulo = -1;
}

// Estados: menu | aim | run | result | end
state = "menu";
menu_view = "home"; // home | help | about | confirm
menu_focus = 0;
menu_confirm = ""; // replace | exit
pending_module = -1;
pending_phase = 0;
confirm_from = "home";
confirm_focus = 0;
paused = false;
pause_focus = 0;
pause_confirm = false;
session_active = false;
resume_state = "aim";
hint_open = false;

level = 0;
pontos = 0;
tries = 0;
levels = [];
lv = undefined;
param = 0;
sim = {t: 0, t_end: 1, rate: 1, p: 0, x_end: 0, miss: 0, explain: ""};
trail = [];
old_trails = [];
msg = "";
solved = false;
resolved = false;
level_pts = 0;
rep_t = 0;
mouse_gui_x = -1;
mouse_gui_y = -1;
mouse_clicked = false;
mouse_moved = false;
last_mouse_x = -1;
last_mouse_y = -1;
input_mode = "keyboard";

function fmt(_v, _dec) {
    return string_replace(string_format(_v, 1, _dec), ".", ",");
}

function key_rep(_k) {
    if (keyboard_check_pressed(_k)) { rep_t = 0; return true; }
    if (keyboard_check(_k)) {
        rep_t += 1;
        if (rep_t > 20 && rep_t mod 4 == 0) return true;
    }
    return false;
}

function hit(_x1, _y1, _x2, _y2) {
    return mouse_gui_x >= _x1 && mouse_gui_x <= _x2
        && mouse_gui_y >= _y1 && mouse_gui_y <= _y2;
}

function to_x(_m) { return ORIGIN_X + _m * lv.ppm; }
function to_y(_m) { return GROUND_Y - _m * lv.ppm - BALL_R; }

// Altura em metros relativa ao plano de contato da bola com o solo.
function oblique_motion(_angle, _speed, _height, _wind) {
    var vx = _speed * dcos(_angle);
    var vy = _speed * dsin(_angle);
    return {vx: vx, vy: vy, height: _height, wind: _wind,
        duration: (vy + sqrt(sqr(vy) + 2 * G * _height)) / G};
}

function oblique_position(_motion, _time) {
    return {
        x: _motion.vx * _time + 0.5 * _motion.wind * sqr(_time),
        y: max(0, _motion.height + _motion.vy * _time - 0.5 * G * sqr(_time)),
        vx: _motion.vx + _motion.wind * _time,
        vy: _motion.vy - G * _time
    };
}

function make_oblique(_phase, _previous) {
    var easy = _phase >= 0 && _phase < 2;
    var wind = _phase == 4 ? 2 : (_phase == 5 ? -2.5 : 0);
    var angle = easy ? (_phase == 0 ? 30 : 40) : irandom_range(25, 65);
    var speeds = easy ? [16, 19, 22, 25] : [19, 21, 23, 25];
    var candidates = [];
    for (var i = 0; i < array_length(speeds); i++) {
        var motion = oblique_motion(angle, speeds[i], 4, wind);
        var reach = oblique_position(motion, motion.duration).x;
        if (abs(reach - _previous) > 6) {
            array_push(candidates, {speed: speeds[i], reach: reach});
        }
    }
    var selected = candidates[irandom(array_length(candidates) - 1)];
    var target = easy ? 12 : round(selected.reach);
    return {
        type: 0, title: "Lançamento oblíquo", tol: 2, ppm: easy ? 13 : 11, H: 4,
        easy: easy, wind: wind, v0: selected.speed, solution: angle,
        reach: selected.reach, dist: target, pstart: easy ? target : 30,
        pmin: 5, pmax: 85, coarse: 5, fine: 1, dec: 0,
        param_name: easy ? "Distância do alvo" : "Ângulo de lançamento",
        unit: easy ? " m" : "°",
        objective: easy ? "Calcule onde a bola cai e arraste o alvo até esse ponto."
                          : "Qual ângulo faz a bola atingir o alvo a " + string(target) + " m?",
        data1: "Velocidade: " + string(selected.speed) + " m/s",
        data2: "Altura: 4 m · Gravidade: 9,8 m/s²",
        data3: easy ? "Ângulo: " + string(angle) + "°"
            : (wind == 0 ? "Sem vento" : (wind > 0 ? "Vento a favor: +" : "Vento contrário: ")
                + fmt(wind, 1) + " m/s²")
    };
}

function selected_angle() {
    return lv.easy ? lv.solution : param;
}

function make_level(_type, _phase = -1) {
    var L = {type: _type, tol: 2, ppm: 11, easy: false};
    switch (_type) {
        case 0: return make_oblique(_phase, -1000);
        case 1: {
            var h = choose(20, 25, 30, 35, 40);
            var horizontal_speed = irandom_range(8, 22);
            if (_phase >= 0) {
                var heights = [12, 20, 23, 29, 33, 37];
                h = heights[_phase];
                var speeds = [10, 14, 15.5, 18.3, 21.7, 23.4];
                horizontal_speed = speeds[_phase];
            }
            L.title = "Lançamento horizontal";
            L.H = h;
            L.ppm = min(11, 350 / h);
            L.dist = round(horizontal_speed * sqrt(2 * h / G));
            L.param_name = "Velocidade na borda";
            L.unit = " m/s";
            L.pmin = 1; L.pmax = 30; L.pstart = 10;
            L.coarse = 1; L.fine = 0.1; L.dec = 1;
            L.question = "Uma bola cai de um penhasco de " + string(h)
                + " m. Com que velocidade horizontal ela deve sair da borda para alcançar o alvo a "
                + string(L.dist) + " m da base? Gravidade: 9,8 m/s².";
            L.objective = "Qual velocidade horizontal leva a bola ao alvo a "
                + string(L.dist) + " m da base?";
            L.data1 = "Altura: " + string(h) + " m";
            L.data2 = "Gravidade: 9,8 m/s²";
            L.data3 = "Sem resistência do ar";
            L.hint = "A altura determina o tempo de queda. "
                + "A velocidade horizontal muda o ponto de chegada.";
        } break;
        case 2: {
            var v = choose(15, 20, 25);
            var a = choose(4, 5, 6, 8);
            if (_phase >= 0) {
                var speeds = [14, 16, 19, 22, 23, 26];
                v = speeds[_phase];
                var decelerations = [5, 6, 5.5, 6.4, 5.7, 5.3];
                a = decelerations[_phase];
            }
            L.title = "Frenagem (MRUV)";
            L.ppm = min(12, 1050 / (sqr(v) / 4));
            L.v0 = v;
            L.dist = round(v * v / (2 * a));
            L.param_name = "Desaceleração";
            L.unit = " m/s²";
            L.pmin = 2; L.pmax = 12; L.pstart = 5;
            L.coarse = 1; L.fine = 0.1; L.dec = 1;
            L.question = "Um veículo a " + string(v)
                + " m/s deve parar na faixa a " + string(L.dist)
                + " m. Qual desaceleração constante deve ser aplicada?";
            L.objective = "Qual desaceleração faz o veículo parar a "
                + string(L.dist) + " m?";
            L.data1 = "Velocidade inicial: " + string(v) + " m/s";
            L.data2 = "Distância: " + string(L.dist) + " m";
            L.data3 = "Frenagem constante";
            L.hint = "Uma desaceleração maior reduz a distância de parada. "
                + "Compare a posição final do veículo com o alvo.";
        } break;
    }
    return L;
}

function start_game() {
    current_module = -1;
    hint_open = false;
    pontos = 0;
    levels = [];
    var order = [0, 1, 2, 0, 1, 2];
    for (var i = 0; i < TOTAL_LEVELS; i++) {
        array_push(levels, make_level(order[i]));
    }
    session_active = true;
    paused = false;
    pause_confirm = false;
    menu_view = "home";
    menu_focus = 0;
    load_level(0);
}

function start_phase(_module, _phase) {
    current_module = _module;
    current_phase = _phase;
    pontos = 0;
    levels = [make_level(_module, _phase)];
    session_active = true;
    paused = false;
    pause_confirm = false;
    load_level(0);
}

function restart_session() {
    if (current_module < 0) start_game();
    else start_phase(current_module, current_phase);
}

function load_level(_index) {
    hint_open = false;
    hint_tab = 0;
    dragging_target = false;
    level = _index;
    lv = levels[_index];
    param = lv.pstart;
    tries = 0;
    solved = false;
    resolved = false;
    trail = [];
    old_trails = [];
    msg = "";
    level_pts = 0;
    sim = {t: 0, t_end: 1, rate: 1, p: param, x_end: 0, miss: 0, explain: ""};
    state = "aim";
    study_begin_exercise();
}

function go_to_menu() {
    hint_open = false;
    if (state != "menu") resume_state = state;
    state = "menu";
    paused = false;
    pause_confirm = false;
    menu_view = "home";
    menu_focus = 0;
}

function resume_game() {
    if (session_active) {
        state = resume_state;
        paused = false;
        pause_confirm = false;
    } else start_game();
}

function attempt_feedback() {
    return msg + (lv.easy ? " A próxima tentativa usa novos valores." : "");
}

// Posição e velocidade analíticas; não dependem de sprites nem da UI.
function state_at(_t) {
    var s = {x: 0, y: 0, vx: 0, vy: 0};
    switch (lv.type) {
        case 0: return oblique_position(sim.motion, _t);
        case 1: {
            s.x = sim.p * _t;
            s.y = max(0, lv.H - 0.5 * G * _t * _t);
            s.vx = sim.p;
            s.vy = -G * _t;
        } break;
        case 2: {
            s.x = lv.v0 * _t - 0.5 * sim.p * _t * _t;
            s.vx = max(0, lv.v0 - sim.p * _t);
        } break;
    }
    return s;
}

function launch() {
    if (state != "aim") return;
    hint_open = false;
    tries += 1;
    if (array_length(trail) > 0) array_push(old_trails, trail);
    trail = [];
    sim.p = param;
    sim.t = 0;
    sim.release_left = lv.type == 0 ? SLING_RELEASE_TIME : 0;
    switch (lv.type) {
        case 0: {
            sim.motion = oblique_motion(selected_angle(), lv.v0, lv.H, lv.wind);
            sim.t_end = sim.motion.duration;
            array_push(trail, [to_x(0), to_y(lv.H)]);
        } break;
        case 1: sim.t_end = sqrt(2 * lv.H / G); break;
        case 2: sim.t_end = lv.v0 / param; break;
    }
    sim.rate = max(1, sim.t_end / 8);
    state = "run";
}

function make_explain() {
    switch (lv.type) {
        case 0: {
            var angle = solved || lv.easy ? selected_angle() : lv.solution;
            var motion = oblique_motion(angle, lv.v0, lv.H, lv.wind);
            var t = motion.duration;
            var distance = oblique_position(motion, t).x;
            return "Com " + fmt(angle, 0) + "°, v0x = " + fmt(motion.vx, 2)
                + " m/s e v0y = " + fmt(motion.vy, 2) + " m/s.\n"
                + "t = (v0y + raiz(v0y² + 2·g·h)) / g = " + fmt(t, 2) + " s.\n"
                + "d = v0x·t" + (lv.wind != 0 ? " + aV·t²/2" : "")
                + " = " + fmt(distance, 2) + " m.";
        }
        case 1: {
            var t = sqrt(2 * lv.H / G);
            var horizontal_speed = lv.dist / t;
            return "Queda livre: t = raiz(2 · altura / g) = " + fmt(t, 2) + " s\n"
                + "Movimento horizontal: distância = velocidade · tempo\n"
                + "Velocidade aprox. " + fmt(lv.dist, 0) + " / " + fmt(t, 2)
                + " = " + fmt(horizontal_speed, 2) + " m/s.";
        }
        case 2: {
            var a = sqr(lv.v0) / (2 * lv.dist);
            return "Equação de Torricelli: v² = v0² - 2 · a · d\n"
                + "Na parada, v = 0. Logo, a = v0² / (2 · d)\n"
                + "a aprox. " + fmt(sqr(lv.v0), 0) + " / (2 · "
                + fmt(lv.dist, 0) + ") = " + fmt(a, 2) + " m/s².";
        }
    }
    return "";
}

function finish_run() {
    impact_at = current_time;
    var s = state_at(sim.t_end);
    sim.x_end = s.x;
    sim.miss = s.x - lv.dist;
    solved = abs(sim.miss) <= lv.tol;
    if (solved) {
        level_pts = max(0, 100 - (tries - 1) * 35);
        pontos += level_pts;
        msg = "O movimento terminou em " + fmt(s.x, 1) + " m. "
            + "O alvo está em " + fmt(lv.dist, 0) + " m.";
    } else {
        level_pts = 0;
        if (sim.miss < 0) {
            msg = "Resultado: " + fmt(s.x, 1) + " m. Faltaram "
                + fmt(abs(sim.miss), 1) + " m para atingir o alvo.";
        } else {
            msg = "Resultado: " + fmt(s.x, 1) + " m. Ultrapassou o alvo em "
                + fmt(abs(sim.miss), 1) + " m.";
        }
    }
    resolved = solved || tries >= MAX_TRIES;
    study_attempt();
    if (resolved) {
        sim.explain = make_explain();
        if (current_module >= 0 && solved) record_progress(MAX_TRIES + 1 - tries);
    }
    state = "result";
}

function next_after_result() {
    if (state != "result") return;
    if (resolved) {
        if (current_module >= 0) {
            session_active = false;
            state = "menu";
            chosen_module = current_module;
            menu_view = "phases";
            menu_focus = current_phase;
            exit;
        }
        if (level + 1 >= TOTAL_LEVELS) {
            state = "end";
            session_active = false; // rodada concluída: menu não deve oferecer "continuar"
        }
        else load_level(level + 1);
    } else {
        sim.t = 0;
        state = "aim";
        if (lv.easy) {
            lv = make_oblique(current_phase, lv.reach);
            levels[level] = lv;
            param = lv.pstart;
            trail = [];
            old_trails = [];
            msg = "";
            sim.explain = "";
        }
    }
}

// As 4 opções são alcançáveis por teclado e mouse.
function menu_label(_index) {
    if (_index == 4) return "MEU DESEMPENHO";
    if (session_active) {
        switch (_index) {
            case 0: return "CONTINUAR PARTIDA";
            case 1: return "JOGAR";
            case 2: return "COMO JOGAR";
            case 3: return "SAIR";
        }
    } else {
        switch (_index) {
            case 0: return "JOGAR";
            case 1: return "COMO JOGAR";
            case 2: return "SOBRE O JOGO";
            case 3: return "SAIR";
        }
    }
    return "";
}

function menu_select(_index) {
    switch (_index) {
        case 0: {
            if (session_active) resume_game();
            else menu_view = "modules";
        } break;
        case 1: {
            if (session_active) {
                menu_view = "modules";
            } else menu_view = "help";
        } break;
        case 2: {
            menu_view = session_active ? "help" : "about";
        } break;
        case 3: study_request_exit(); break;
        case 4:
            menu_view = "study";
            study_focus = 2;
            break;
    }
    menu_focus = menu_view == "confirm" ? 1 : 0;
}

function confirm_menu_action() {
    if (menu_confirm == "replace") {
        if (pending_module < 0) start_game();
        else start_phase(pending_module, pending_phase);
    }
    else if (menu_confirm == "exit") {
        study_request_exit();
    }
}

function adjust_param(_change) {
    param = clamp(round((param + _change) * 10) / 10, lv.pmin, lv.pmax);
    sim.p = param;
    if (lv.easy) lv.dist = param;
}

// DESENHO: helpers são métodos de instância declarados no Create, não closures locais.
function ui_text(_x, _y, _string, _scale, _color, _align) {
    // Hierarquia visual sem depender de escalar a fonte padrão de 12pt.
    var fonte = fonte_corpo;
    var escala = max(0.72, _scale * 0.84);
    if (_scale >= 2.0) {
        fonte = fonte_titulo;
        escala = _scale / 2.8;
    } else if (_scale >= 1.45) {
        fonte = fonte_destaque;
        escala = _scale / 1.65;
    }
    draw_set_font(fonte);
    draw_set_halign(_align);
    draw_set_valign(fa_top);
    draw_set_colour(_color);
    draw_text_transformed(_x, _y, _string, escala, escala, 0);
}

function ui_wrap(_x, _y, _string, _scale, _color, _width) {
    var escala = max(0.88, _scale * 0.80);
    draw_set_font(fonte_corpo);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_colour(_color);
    draw_text_ext_transformed(_x, _y, _string, 26, _width / escala, escala, escala, 0);
}

function ui_card(_x1, _y1, _x2, _y2, _fill, _outline) {
    draw_set_colour(_fill);
    draw_roundrect(_x1, _y1, _x2, _y2, false);
    if (_outline) {
        draw_set_colour(COL_STROKE);
        draw_roundrect(_x1, _y1, _x2, _y2, true);
    }
}

// Campo informativo de largura medida na fonte usada: evita rótulos colidirem.
function ui_chip(_x, _y, _label) {
    draw_set_font(fonte_corpo);
    var chip_width = string_width(_label) * 0.78 + 24;
    ui_card(_x, _y, _x + chip_width, _y + 30, COL_SURFACE_2, false);
    ui_text(_x + 12, _y + 5, _label, 0.93, COL_TEXT, fa_left);
    return _x + chip_width + 8;
}

function ui_button(_x1, _y1, _x2, _y2, _label, _selected, _primary) {
    var active = _selected || (input_mode == "mouse" && hit(_x1, _y1, _x2, _y2));
    var fill = _primary ? COL_OK : (active ? COL_SURFACE_2 : COL_SURFACE);
    var foreground = _primary ? COL_BG : COL_TEXT;
    if (active && hit(_x1, _y1, _x2, _y2) && mouse_check_button(mb_left)) {
        fill = merge_colour(fill, COL_BG, 0.20);
    }
    ui_card(_x1, _y1 + 3, _x2, _y2 + 3, COL_BG, false);
    ui_card(_x1, _y1, _x2, _y2, fill, !_primary);
    if (active) {
        draw_set_colour(_primary ? COL_TEXT : COL_CYAN);
        draw_roundrect(_x1 + 2, _y1 + 2, _x2 - 2, _y2 - 2, true);
    }
    // Texto centralizado e ajustado à largura, inclusive nas abas e nos modais.
    draw_set_font(fonte_corpo);
    var fit = min(1, (_x2 - _x1 - 24) / max(1, string_width(_label)));
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_colour(foreground);
    draw_text_transformed((_x1 + _x2) / 2, (_y1 + _y2) / 2, _label, fit, fit, 0);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

function draw_mission_header() {
    ui_card(15, 12, 1265, HUD_TOP_BOTTOM, COL_SURFACE, false);
    ui_card(29, 23, 260, 54, COL_SURFACE_2, false);
    ui_text(42, 29, current_module >= 0 ? "FASE " + string(current_phase + 1) + " · " + difficulty_name(current_phase) : "DESAFIO " + string(level + 1) + "/" + string(TOTAL_LEVELS),
        0.91, COL_ACCENT, fa_left);
    ui_text(280, 23, lv.title, 1.57, COL_TEXT, fa_left);
    ui_text(1114, 29, "Pontos " + string(pontos) + "   ·   Tentativa " + string(min(tries + (state == "aim" ? 1 : 0), MAX_TRIES)) + "/" + string(MAX_TRIES), 0.92, COL_MUTED, fa_right);
    ui_text(30, 65, lv.objective, 1.13, COL_TEXT, fa_left);
    var next_x = 30;
    next_x = ui_chip(next_x, 99, lv.data1);
    next_x = ui_chip(next_x, 99, lv.data2);
    ui_chip(next_x, 99, lv.data3);
    for (var progress_index = 0; progress_index < array_length(levels); progress_index++) {
        draw_set_colour(progress_index < level ? COL_OK : (progress_index == level ? COL_ACCENT : COL_STROKE));
        var seg_x = 1240 - (array_length(levels) - progress_index) * 23;
        draw_roundrect(seg_x, 119, seg_x + 16, 124, false);
    }
    ui_button(PAUSE_X1, PAUSE_Y1, PAUSE_X2, PAUSE_Y2, "", false, false);
    draw_set_colour(COL_TEXT);
    draw_rectangle(PAUSE_X1 + 13, PAUSE_Y1 + 11, PAUSE_X1 + 17, PAUSE_Y2 - 11, false);
    draw_rectangle(PAUSE_X1 + 21, PAUSE_Y1 + 11, PAUSE_X1 + 25, PAUSE_Y2 - 11, false);
    ui_text(PAUSE_X1 + 34, PAUSE_Y1 + 10, "Pausa", 0.88, COL_TEXT, fa_left);
}

function landscape_sprite(_module) {
    if (_module == 1) return spr_penhasco_organico;
    if (_module == 2) return spr_estrada_organica;
    return spr_campo_organico;
}

function draw_landscape_crop(_module, _x, _y, _width, _height) {
    var sprite = landscape_sprite(_module);
    var scale = max(_width / 1280, _height / 550);
    var crop_w = floor(_width / scale);
    var crop_h = floor(_height / scale);
    draw_sprite_part_ext(sprite, 0, (1280 - crop_w) div 2, (550 - crop_h) div 2,
        crop_w, crop_h, _x, _y, _width / crop_w, _height / crop_h, c_white, 1);
}

function draw_stage_terrain() {
    // O plano físico passa pelo contato dos objetos; a régua fica em uma faixa própria.
    draw_sprite_stretched(landscape_sprite(lv.type), 0, 0, 0, SW, GROUND_Y);
    var surface_color = make_colour_rgb(166, 185, 53);
    if (lv.type == 1) surface_color = make_colour_rgb(175, 129, 79);
    if (lv.type == 2) surface_color = make_colour_rgb(58, 70, 77);
    draw_set_colour(surface_color);
    draw_rectangle(0, GROUND_Y, SW, GROUND_Y + 33, false);
    if (lv.type == 2) {
        draw_set_colour(make_colour_rgb(216, 191, 121));
        for (var xx = 0; xx < SW; xx += 110) {
            draw_rectangle(xx, GROUND_Y + 24, xx + 57, GROUND_Y + 27, false);
        }
    }
    draw_set_colour(COL_BG);
    draw_rectangle(0, GROUND_Y + 34, SW, SH, false);
    draw_set_colour(COL_SURFACE);
    draw_rectangle(0, GROUND_Y + 34, SW, HUD_FOOT_TOP - 3, false);
    draw_set_colour(COL_STROKE);
    draw_line(0, GROUND_Y + 34, SW, GROUND_Y + 34);
}

function draw_contact_shadow(_cx, _cy, _rx, _ry) {
    draw_set_colour(make_colour_rgb(26, 39, 30));
    draw_set_alpha(0.20);
    draw_ellipse(_cx - _rx, _cy - _ry, _cx + _rx, _cy + _ry, false);
    draw_set_alpha(1);
}

function draw_distance_label(_cx, _cy, _label) {
    draw_set_font(fonte_corpo);
    var half_width = string_width(_label) * 0.43 + 13;
    var center_x = clamp(_cx, half_width + 8, SW - half_width - 8);
    ui_card(center_x - half_width, _cy, center_x + half_width, _cy + 28, COL_SURFACE, false);
    ui_text(center_x, _cy + 4, _label, 0.94, COL_TEXT, fa_center);
}

function draw_menu_background() {
    draw_landscape_crop(menu_view == "phases" ? chosen_module : 0, 0, 0, SW, SH);
    draw_set_colour(COL_BG);
    draw_set_alpha(0.46);
    draw_rectangle(0, 0, SW, SH, false);
    draw_set_alpha(1);
    ui_card(45, 23, 1235, 85, COL_SURFACE, false);
    ui_text(72, 39, "TRAJETÓRIA", 1.5, COL_TEXT, fa_left);
    ui_text(1213, 42, "LABORATÓRIO INTERATIVO DE FÍSICA   /   v0.4.4", 0.92, COL_MUTED, fa_right);
    ui_card(45, 671, 1235, 711, COL_SURFACE, false);
    ui_text(68, 679, "SETAS/TAB: NAVEGAR   ·   ENTER: CONFIRMAR   ·   ESC: VOLTAR   ·   F11: TELA CHEIA",
        0.9, COL_MUTED, fa_left);
}

function draw_menu_home() {
    ui_text(73, 136, "TRAJETÓRIA", 3.1, COL_TEXT, fa_left);
    ui_text(73, 202, "Laboratório de Física", 1.65, COL_ACCENT, fa_left);
    ui_wrap(74, 257,
        "Resolva desafios, teste hipóteses e entenda cada movimento. "
        + "A Física ganha vida quando você experimenta.",
        1.25, COL_MUTED, 480);

    for (var i = 0; i < 5; i++) {
        var y1 = 353 + i * 59;
        ui_button(72, y1, 493, y1 + 51,
            menu_label(i), menu_focus == i, i == 0);
    }

    ui_card(554, 160, 1207, 597, COL_SURFACE, true);
    draw_landscape_crop(0, 566, 172, 629, 336);
    ui_text(581, 531, "18 fases em 3 módulos", 1.5, COL_TEXT, fa_left);
    ui_text(581, 566, "Selecione um movimento ou inicie a expedição.", 1.05, COL_MUTED, fa_left);
}

function draw_menu_help() {
    ui_text(72, 126, "COMO JOGAR", 2.6, COL_TEXT, fa_left);
    ui_text(74, 197, "Uma experiência em quatro passos.", 1.3, COL_MUTED, fa_left);

    var titles = ["01   LEIA O DESAFIO", "02   AJUSTE A GRANDEZA",
                  "03   TESTE SUA HIPÓTESE", "04   ANALISE O RESULTADO"];
    var desc = [
        "Entenda os dados e descubra qual valor precisa encontrar.",
        "Use as setas ou o controle deslizante para ajustar o valor.",
        "Pressione Enter ou clique em TESTAR para observar o movimento.",
        "Compare o resultado com o alvo. Você tem até três tentativas por fase."
    ];
    for (var i = 0; i < 4; i++) {
        var xx = 73 + (i mod 2) * 574;
        var yy = 245 + (i div 2) * 148;
        ui_card(xx, yy, xx + 540, yy + 129, COL_SURFACE, true);
        ui_text(xx + 22, yy + 21, titles[i], 1.3, COL_ACCENT, fa_left);
        ui_wrap(xx + 22, yy + 62, desc[i], 1.13, COL_TEXT, 490);
    }
    ui_button(73, 582, 352, 642, "VOLTAR AO MENU", menu_focus == 0, true);
    ui_text(415, 604, "SHIFT: acelerar a simulação  ·  ESC: pausar e voltar ao menu", 1.06, COL_MUTED, fa_left);
}

function draw_menu_about() {
    ui_text(73, 131, "SOBRE O JOGO", 2.4, COL_TEXT, fa_left);
    ui_text(74, 199, "Aprender Física é investigar, não apenas decorar fórmulas.", 1.28, COL_CYAN, fa_left);
    ui_card(73, 257, 1206, 549, COL_SURFACE, true);
    ui_text(101, 293, "UM LABORATÓRIO PARA EXPLORAR", 1.42, COL_ACCENT, fa_left);
    ui_wrap(101, 344,
        "Trajetória é um laboratório de Física com dezoito fases de movimento. "
        + "Em cada etapa, você altera uma grandeza, testa sua hipótese "
        + "e compara a previsão com a simulação. "
        + "O importante não é apenas acertar: é compreender o que aconteceu.",
        1.33, COL_TEXT, 1046);
    ui_button(73, 582, 352, 642, "VOLTAR AO MENU", menu_focus == 0, true);
}

function draw_menu_confirm() {
    ui_card(295, 184, 986, 567, COL_SURFACE, true);
    var restart = menu_confirm == "replace";
    ui_text(330, 223, restart ? "COMEÇAR NOVAMENTE?" : "DESEJA SAIR?",
            2.0, COL_TEXT, fa_left);
    ui_wrap(332, 300,
        restart
        ? "A nova partida substitui a partida em andamento. As estrelas registradas ficam salvas."
        : "O jogo será fechado. As estrelas já registradas ficam salvas.",
        1.35, COL_MUTED, 605);
    ui_button(332, 448, 625, 516,
              restart ? "SIM, RECOMEÇAR" : "SIM, SAIR", menu_focus == 0, false);
    ui_button(648, 448, 951, 516, "CANCELAR", menu_focus == 1, true);
    ui_text(332, 533, "ESC cancela esta ação.", 1.0, COL_MUTED, fa_left);
}

function draw_menu() {
    if (menu_view == "study") {
        study_draw_dashboard();
        return;
    }
    draw_menu_background();
    switch (menu_view) {
        case "home": draw_menu_home(); break;
        case "modules":
        case "phases": draw_catalog(); break;
        case "help": draw_menu_help(); break;
        case "about": draw_menu_about(); break;
        case "confirm": draw_menu_confirm(); break;
    }
}


current_module = -1;
current_phase = 0;
chosen_module = 0;
dragging_target = false;
hint_tab = 0;
hint_focus = 0;
impact_at = 0;
module_titles = ["Lançamento oblíquo", "Lançamento horizontal", "Frenagem (MRUV)", "Expedição completa"];
module_details = ["Ângulo, tempo de voo e vento", "Queda livre e velocidade horizontal",
    "Desaceleração e distância de parada", "Seis desafios com os três movimentos"];
guide_titles = ["Entenda o movimento", "Identifique as grandezas", "Encontre a solução"];
progress = load_progress();

function load_progress() {
    var result = array_create(18, 0);
    if (!file_exists("trajetoria-progresso.ini")) return result;
    ini_open("trajetoria-progresso.ini");
    for (var i = 0; i < 18; i++) {
        var value = ini_read_string("estrelas", string(i), "0");
        if (value == "1" || value == "2" || value == "3") result[i] = real(value);
    }
    ini_close();
    return result;
}

function record_progress(_stars) {
    var slot = current_module * 6 + current_phase;
    if (_stars <= progress[slot]) return;
    progress[slot] = _stars;
    ini_open("trajetoria-progresso.ini");
    ini_write_string("estrelas", string(slot), string(_stars));
    ini_close();
}

function difficulty_name(_phase) {
    var labels = ["Fácil", "Intermediário", "Difícil"];
    return labels[_phase div 2];
}

function catalog_box(_index) {
    if (menu_view == "modules") {
        if (_index == 4) return [75, 590, 300, 645];
        var x1 = 75 + (_index mod 2) * 577;
        var y1 = 202 + (_index div 2) * 178;
        return [x1, y1, x1 + 545, y1 + 155];
    }
    if (_index == 6) return [75, 590, 300, 645];
    var x2 = 75 + (_index div 2) * 385;
    var y2 = 246 + (_index mod 2) * 142;
    return [x2, y2, x2 + 355, y2 + 118];
}

function catalog_input(_accept, _back, _prev, _next) {
    var modules = menu_view == "modules";
    var last = modules ? 4 : 6;
    if (_prev) menu_focus = (menu_focus + last) mod (last + 1);
    if (_next) menu_focus = (menu_focus + 1) mod (last + 1);
    for (var i = 0; i <= last; i++) {
        var box = catalog_box(i);
        if (hit(box[0], box[1], box[2], box[3]) && (mouse_moved || mouse_clicked)) {
            menu_focus = i;
            _accept = _accept || mouse_clicked;
            break;
        }
    }
    if (_back || (_accept && menu_focus == last)) {
        menu_view = modules ? "home" : "modules";
        menu_focus = modules ? 0 : chosen_module;
    } else if (_accept) {
        if (!modules) request_session(chosen_module, menu_focus);
        else if (menu_focus == 3) request_session(-1, 0);
        else {
            chosen_module = menu_focus;
            menu_view = "phases";
            menu_focus = 0;
        }
    }
}

function request_session(_module, _phase) {
    if (!session_active) {
        if (_module < 0) start_game();
        else start_phase(_module, _phase);
        return;
    }
    pending_module = _module;
    pending_phase = _phase;
    confirm_from = menu_view;
    confirm_focus = menu_focus;
    menu_confirm = "replace";
    menu_view = "confirm";
    menu_focus = 1;
}

function cancel_menu_confirmation() {
    menu_view = confirm_from;
    menu_focus = confirm_focus;
}

function draw_catalog() {
    var modules = menu_view == "modules";
    var count = modules ? 4 : 6;
    ui_text(75, 126, modules ? "Escolha um módulo" : module_titles[chosen_module],
        2.65, COL_TEXT, fa_left);
    for (var i = 0; i < count; i++) {
        var box = catalog_box(i);
        var xx = box[0];
        var yy = box[1];
        var selected = menu_focus == i;
        ui_card(xx, yy, box[2], box[3], selected ? COL_SURFACE_2 : COL_SURFACE, true);
        if (selected) {
            draw_set_colour(COL_CYAN);
            draw_roundrect(xx, yy, box[2], box[3], true);
        }
        if (modules) {
            draw_landscape_crop(i mod 3, xx + 12, yy + 11, 178, 132);
            ui_text(xx + 211, yy + 19, module_titles[i], 1.48, COL_TEXT, fa_left);
            ui_wrap(xx + 211, yy + 58, module_details[i], 1.08, COL_MUTED, 309);
            var completed = 0;
            if (i < 3) {
                for (var j = 0; j < 6; j++) completed += (progress[i * 6 + j] > 0);
            }
            ui_text(xx + 211, yy + 108, i < 3 ? string(completed) + "/6 concluídas" : "Iniciar expedição",
                1.05, COL_ACCENT, fa_left);

        } else {
            if (i mod 2 == 0) ui_text(xx, yy - 42, difficulty_name(i), 1.25, COL_CYAN, fa_left);
            var rating = progress[chosen_module * 6 + i];
            draw_landscape_crop(chosen_module, xx + 13, yy + 13, 108, 92);
            ui_text(xx + 140, yy + 20, "Fase " + string(i + 1), 1.52, COL_TEXT, fa_left);
            ui_text(xx + 140, yy + 68, rating > 0 ? "Concluída" : "Disponível", 1.05, COL_MUTED, fa_left);
            for (var index = 0; index < 3; index++) {
                draw_rating_star(box[2] - 29 - (2 - index) * 27, yy + 79,
                    index < rating ? COL_ACCENT : COL_STROKE);
            }
        }
    }
    var back_box = catalog_box(count);
    ui_button(back_box[0], back_box[1], back_box[2], back_box[3],
        "VOLTAR", menu_focus == count, false);
}

function draw_rating_star(_x, _y, _color) {
    var earned = _color == COL_ACCENT;
    draw_sprite_ext(spr_estrela, 0, _x, _y, 22/64, 22/64, 0,
        earned ? c_white : c_gray, earned ? 1 : 0.42);
}

function guide_content() {
    switch (lv.type) {
        case 0:
            if (hint_tab == 0) return "A velocidade inicial tem uma parte horizontal e outra vertical. A gravidade acelera a bola para baixo. No modelo com vento, só a velocidade horizontal muda por causa do vento.";
            if (hint_tab == 1) return "v0: velocidade inicial (m/s). a: ângulo de lançamento (°). h: altura inicial (m). g: gravidade (m/s²). aV: aceleração horizontal do vento (m/s²).\n"
                + "v0x = v0·cos(a), v0y = v0·sen(a). t é o tempo de voo (s).\n"
                + "t = (v0y + raiz(v0y² + 2·g·h)) / g. Distância d (m) = v0x·t + aV·t²/2.";
            if (lv.easy) return "1. Separe a velocidade inicial em duas componentes.\n2. Use a componente vertical e a altura para achar o tempo de voo.\n3. Multiplique a componente horizontal pelo tempo e posicione o alvo nessa distância.";
            return "1. Escolha um ângulo e calcule as duas componentes da velocidade.\n2. Resolva o tempo de voo com a componente vertical e a altura.\n3. Compare o alcance calculado com o alvo."
                + (lv.wind != 0 ? " Some o termo do vento com o sinal informado no desafio." : " Dois ângulos podem alcançar o mesmo alvo.");
        case 1:
            if (hint_tab == 0) return "A bola sai da borda com velocidade horizontal. A gravidade muda apenas o movimento vertical. A altura define quanto tempo ela fica no ar.";
            if (hint_tab == 1) return "h: altura da plataforma (m). g: gravidade (m/s²). t: tempo de queda (s). v: velocidade horizontal (m/s). d: distância da base ao alvo (m).\nt = raiz(2·h/g). d = v·t.";
            return "1. Calcule o tempo de queda usando a altura.\n2. Divida a distância ao alvo pelo tempo.\n3. Ajuste a velocidade horizontal com o valor encontrado.";
        default:
            if (hint_tab == 0) return "Na frenagem, a velocidade cai a uma taxa constante até zero. Quanto maior a velocidade inicial, mais espaço o veículo precisa para parar. Aumentar a desaceleração encurta a parada.";
            if (hint_tab == 1) return "v0: velocidade inicial (m/s). v: velocidade final (m/s). a: módulo da desaceleração (m/s²). d: distância de parada (m).\nTorricelli: v² = v0² - 2·a·d.";
            return "1. Substitua a velocidade final por zero.\n2. Isole a desaceleração: a = v0² / (2·d).\n3. Use a distância do desafio e ajuste o controle.";
    }
}

function guide_tab_box(_index) {
    var xx = 148 + 330 * _index;
    return [xx, 223, xx + 315, 276];
}

function guide_input(_accept, _back, _prev, _next) {
    if (_back || keyboard_check_pressed(ord("H"))) {
        hint_open = false;
        return;
    }
    if (_prev) hint_focus = (hint_focus + 3) mod 4;
    if (_next) hint_focus = (hint_focus + 1) mod 4;
    if (mouse_clicked) {
        for (var i = 0; i < 3; i++) {
            var bounds = guide_tab_box(i);
            if (hit(bounds[0], bounds[1], bounds[2], bounds[3])) { hint_focus = i; _accept = true; }
        }
        if (hit(GUIDE_CLOSE_X1, GUIDE_CLOSE_Y1, GUIDE_CLOSE_X2, GUIDE_CLOSE_Y2)) { hint_focus = 3; _accept = true; }
    }
    if (_accept) {
        if (hint_focus == 3) hint_open = false;
        else if (hint_tab != hint_focus) {
            hint_tab = hint_focus;
            study_hint_category(hint_tab);
        }
    }
}

function draw_guide() {
    draw_set_colour(COL_BG);
    draw_set_alpha(0.65);
    draw_rectangle(0, 0, SW, SH, false);
    draw_set_alpha(1);
    ui_card(115, 142, 1164, 604, COL_SURFACE, true);
    draw_sprite_ext(spr_dica, 0, 170, 182, 0.57, 0.57, 0, c_white, 1);
    ui_text(205, 158, "Guia de Física", 2.15, COL_TEXT, fa_left);
    ui_text(1130, 177, "H / ESC: fechar", 0.91, COL_MUTED, fa_right);
    for (var i = 0; i < 3; i++) {
        var bounds = guide_tab_box(i);
        ui_button(bounds[0], bounds[1], bounds[2], bounds[3], guide_titles[i], hint_focus == i, hint_tab == i);
    }
    ui_card(147, 296, 1131, 507, COL_SURFACE_2, false);
    draw_guide_diagram(165, 335);
    ui_wrap(365, 312, guide_content(), 1.08, COL_TEXT, 740);
    ui_text(151, 545, "Use as grandezas do exercício para calcular sua resposta.", 0.94, COL_MUTED, fa_left);
    ui_button(GUIDE_CLOSE_X1, GUIDE_CLOSE_Y1, GUIDE_CLOSE_X2, GUIDE_CLOSE_Y2, "VOLTAR AO JOGO", hint_focus == 3, true);
}

// A arte e o elástico são apenas visuais; a física começa em to_x(0), to_y(lv.H).
function sling_pull_distance(_angle) {
    var strength = clamp((lv.v0 - 16) / 9, 0, 1);
    // Mantém a bola acima do solo, inclusive nos ângulos mais altos.
    var clearance = GROUND_Y - BALL_R - 3 - to_y(lv.H);
    var limit = min(56, max(0, clearance) / max(0.1, dsin(_angle)));
    return limit * lerp(0.60, 1.0, strength);
}

function target_visual_half_width() {
    return max(35, lv.tol * lv.ppm);
}

function draw_sling_band_segment(_x1, _y1, _x2, _y2) {
    draw_set_colour(make_colour_rgb(105, 65, 36));
    draw_line_width(_x1, _y1, _x2, _y2, 6);
    draw_set_colour(make_colour_rgb(244, 204, 139));
    draw_line_width(_x1, _y1, _x2, _y2, 3.5);
}

function draw_slingshot(_angle) {
    var origin_y = to_y(lv.H);
    // Escala uniforme, sem recorte nem distorção. A média das faixas (20,15)
    // coincide com o lançamento; a última linha visível da haste toca o chão.
    var sling_scale = (GROUND_Y - origin_y) / 97;
    var left = ORIGIN_X - 20 * sling_scale;
    var top = GROUND_Y - 112 * sling_scale;
    draw_contact_shadow(left + 9 * sling_scale, GROUND_Y + 1, 12 * sling_scale, 3);
    draw_sprite_part_ext(spr_estilingue, 0, 0, 0, sprite_get_width(spr_estilingue),
        sprite_get_height(spr_estilingue), left, top, sling_scale, sling_scale, c_white, 1);

    // Pontos de fixação nas duas faixas da madeira.
    var ax1 = left + 10 * sling_scale;
    var ay1 = top + 18 * sling_scale;
    var ax2 = left + 30 * sling_scale;
    var ay2 = top + 12 * sling_scale;
    var held = state == "aim" || (state == "run" && sim.release_left > 0);
    if (held) {
        var remaining = state == "aim" ? 1 : clamp(sim.release_left / SLING_RELEASE_TIME, 0, 1);
        // A soltura acelera em direção à origem, antes de avançar sim.t.
        var pull = sling_pull_distance(_angle) * (1 - sqr(1 - remaining));
        var bx = ORIGIN_X - lengthdir_x(pull, _angle);
        var by = origin_y - lengthdir_y(pull, _angle);

        // A faixa distante fica atrás da bola; a faixa próxima cruza seu centro.
        draw_sling_band_segment(ax1, ay1, bx, by);
        draw_projectile(bx, by);
        var band_angle = point_direction(ax2, ay2, bx, by);
        var band_end_x = bx + lengthdir_x((BALL_R - 2) * remaining, band_angle);
        var band_end_y = by + lengthdir_y((BALL_R - 2) * remaining, band_angle);
        draw_sling_band_segment(ax2, ay2, bx, by);
        draw_sling_band_segment(bx, by, band_end_x, band_end_y);

        if (state == "aim") {
            draw_set_colour(COL_ACCENT);
            for (var i = 1; i <= 3; i++) {
                draw_circle(ORIGIN_X + lengthdir_x(18 + i * 9, _angle),
                    origin_y + lengthdir_y(18 + i * 9, _angle), 2, false);
            }
        }
    } else {
        // Depois da soltura, só o elástico oscila; a bola segue a física.
        var sway = state == "run" ? 6 * sin(sim.t * 34) * max(0, 1 - sim.t * 5) : 0;
        var mx = ORIGIN_X + lengthdir_x(sway, _angle);
        var my = origin_y + lengthdir_y(sway, _angle);
        draw_sling_band_segment(ax1, ay1, mx, my);
        draw_sling_band_segment(mx, my, ax2, ay2);
    }
}

function draw_projectile(_x, _y) {
    var scale_ball = 2 * BALL_R / 64;
    draw_sprite_ext(spr_projeteil_bola, 0, _x, _y, scale_ball, scale_ball, 0, c_white, 1);
}

function draw_wind() {
    var direction_sign = sign(lv.wind);
    for (var i = 0; i < 5; i++) {
        var xx = 235 + i * 208 + direction_sign * ((current_time div 20) mod 50);
        var yy = 164 + 10 * (i mod 2);
        draw_sprite_ext(spr_vento, 0, xx, yy, direction_sign * 0.38, 0.38, 0, c_white, 0.75);
    }
}

function guide_arrow(_x, _y, _dx, _dy, _color) {
    var arrow_angle = point_direction(_x, _y, _x + _dx, _y + _dy);
    draw_set_colour(_color);
    draw_line_width(_x, _y, _x + _dx, _y + _dy, 3);
    draw_triangle(_x + _dx, _y + _dy,
        _x + _dx + lengthdir_x(10, arrow_angle + 150),
        _y + _dy + lengthdir_y(10, arrow_angle + 150),
        _x + _dx + lengthdir_x(10, arrow_angle - 150),
        _y + _dy + lengthdir_y(10, arrow_angle - 150), false);
}

function draw_guide_diagram(_x, _y) {
    if (lv.type == 0) {
        guide_arrow(_x + 28, _y + 100, 107, 0, COL_CYAN);
        guide_arrow(_x + 28, _y + 100, 0, -70, COL_CYAN);
        guide_arrow(_x + 28, _y + 100, 92, -62, COL_ACCENT);
        ui_text(_x + 142, _y + 92, "v0x", 1, COL_TEXT, fa_left);
        ui_text(_x + 12, _y + 5, "v0y", 1, COL_TEXT, fa_left);
        ui_text(_x + 125, _y + 20, "v0", 1, COL_ACCENT, fa_left);
    } else if (lv.type == 1) {
        draw_set_colour(COL_STROKE);
        draw_rectangle(_x, _y + 35, _x + 43, _y + 110, false);
        guide_arrow(_x + 44, _y + 33, 96, 0, COL_ACCENT);
        guide_arrow(_x + 54, _y + 40, 0, 69, COL_CYAN);
        ui_text(_x + 145, _y + 23, "v", 1, COL_TEXT, fa_left);
        ui_text(_x + 63, _y + 78, "g", 1, COL_TEXT, fa_left);
    } else {
        draw_set_colour(COL_STROKE);
        draw_line_width(_x + 5, _y + 90, _x + 182, _y + 90, 4);
        guide_arrow(_x + 46, _y + 39, 111, 0, COL_OK);
        guide_arrow(_x + 110, _y + 67, -65, 0, COL_ACCENT);
        ui_text(_x + 161, _y + 28, "v0", 1, COL_TEXT, fa_left);
        ui_text(_x + 20, _y + 55, "a", 1, COL_TEXT, fa_left);
    }
}

learning = study_new();
recovery_data = study_recover();
study_exercise = undefined;
study_overlay = is_undefined(recovery_data) ? "" : "recover";
study_focus = 0;
study_tab = 0;
study_topic = 0;
study_difficulty = -2;
study_page = 0;
study_detail = undefined;
study_detail_page = 0;
study_export_exit = false;
study_message = "";
study_save_error = false;
study_normal_exit = false;
study_checkpoint_seconds = 0;
