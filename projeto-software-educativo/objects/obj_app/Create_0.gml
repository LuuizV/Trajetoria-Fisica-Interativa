/// TRAJETORIA - Núcleo reaproveitado de Simulador_Claude (2).zip
/// Um controlador único: estado de jogo, física e interface separados por funções.

randomize();
window_set_caption("Trajetória - Física Interativa");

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
MENU_X1 = 1136;
MENU_Y1 = 22;
MENU_X2 = 1248;
MENU_Y2 = 60;
GUIDE_CLOSE_X1 = 1080;
GUIDE_CLOSE_X2 = 1128;
GUIDE_CLOSE_Y1 = 148;
GUIDE_CLOSE_Y2 = 196;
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
COL_EASY = make_colour_rgb(155, 211, 123);
COL_MEDIUM = make_colour_rgb(239, 172, 82);
COL_HARD = make_colour_rgb(237, 116, 116);
COL_HARD_TEXT = make_colour_rgb(255, 150, 150);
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
settings_tab = 0;
match_menu = ""; // options | restart | settings
match_focus = 0;
catalog_scroll = 0;
catalog_drag = false;
catalog_drag_offset = 0;
CAT_TOP = 96;
CAT_BOTTOM = 688;
CAT_CARD_HEIGHT = 180;
CAT_GAP = 16;
ini_open("preferences.ini");
var saved_fullscreen = ini_read_real("video", "fullscreen", 0) != 0;
ini_close();
window_set_fullscreen(saved_fullscreen);
menu_confirm = ""; // replace | exit
pending_module = -1;
pending_phase = 0;
confirm_from = "home";
confirm_focus = 0;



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
    // Uma nova rodada deve ser diferente da anterior, mesmo em replays.
    if (array_length(candidates) == 0) {
        for (var alt_angle = 25; alt_angle <= 65; alt_angle += 5) {
            for (var j = 0; j < array_length(speeds); j++) {
                var alt_motion = oblique_motion(alt_angle, speeds[j], 4, wind);
                var alt_reach = oblique_position(alt_motion, alt_motion.duration).x;
                if (abs(alt_reach - _previous) > 6) {
                    array_push(candidates, {speed: speeds[j], reach: alt_reach});
                }
            }
            if (array_length(candidates) > 0) { angle = alt_angle; break; }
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

function toggle_fullscreen() {
    window_set_fullscreen(!window_get_fullscreen());
    gui_ultima_largura = -1;
    gui_ultima_altura = -1;
    ini_open("preferences.ini");
    ini_write_real("video", "fullscreen", window_get_fullscreen());
    ini_close();
}

function selected_angle() {
    return lv.easy ? lv.solution : param;
}

function horizontal_time(_height) { return sqrt(2 * _height / G); }
function horizontal_reach(_speed, _wind, _time) { return _speed * _time + 0.5 * _wind * sqr(_time); }
function horizontal_required_speed(_distance, _height, _wind) {
    var duration = horizontal_time(_height);
    return (_distance - horizontal_reach(0, _wind, duration)) / duration;
}

function make_level(_type, _phase = -1, _previous = -1000) {
    var L = {type: _type, tol: 2, ppm: 11, easy: false};
    switch (_type) {
        case 0: return make_oblique(_phase, _previous);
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
            L.wind = _phase == 4 ? 2 : (_phase == 5 ? -2.5 : 0);
            var fall = horizontal_time(h);
            if (_phase >= 0 && _previous != -1000) {
                var variants = [horizontal_speed - 4, horizontal_speed, horizontal_speed + 4];
                var choices = [];
                for (var j = 0; j < array_length(variants); j++) {
                    var variant = variants[j];
                    if (variant >= 1 && variant <= 30
                        && abs(round(horizontal_reach(variant, L.wind, fall)) - _previous) > 4) array_push(choices, variant);
                }
                if (array_length(choices)) horizontal_speed = choices[irandom(array_length(choices)-1)];
            }
            L.dist = round(horizontal_reach(horizontal_speed, L.wind, fall));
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
            L.data3 = L.wind == 0 ? "Sem vento" : (L.wind > 0 ? "Vento a favor: +" : "Vento contrário: ") + fmt(L.wind, 1) + " m/s²";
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
            if (_phase >= 0 && _previous != -1000) {
                var variants = [a - 2, a, a + 2];
                var choices = [];
                for (var j = 0; j < array_length(variants); j++) {
                    var variant = variants[j];
                    if (variant >= 2 && variant <= 12
                        && abs(round(v * v / (2 * variant)) - _previous) > 4) array_push(choices, variant);
                }
                if (array_length(choices)) a = choices[irandom(array_length(choices)-1)];
            }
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
    study_abandon();
    current_module = -1;
    current_phase = 0;
    session_active = true;
    if (study_resume_exercise(-1, 0)) return;
    hint_open = false;
    pontos = 0;
    levels = [];
    var order = [0, 1, 2, 0, 1, 2];
    for (var i = 0; i < TOTAL_LEVELS; i++) {
        array_push(levels, make_level(order[i]));
    }
    session_active = true;


    menu_view = "home";
    menu_focus = 0;
    load_level(0);
}

function start_phase(_module, _phase) {
    study_abandon();
    current_module = _module;
    current_phase = _phase;
    session_active = true;
    if (study_resume_exercise(_module, _phase)) return;
    pontos = 0;
    levels = [make_level(_module, _phase, study_previous_distance(_module, _phase))];
    load_level(0);
}

function restart_session() {
    if (current_module < 0) start_game();
    else start_phase(current_module, current_phase);
}

function reset_level_visuals() {
    match_menu = "";
    hint_open = false;
    hint_tab = 0;
    dragging_target = false;
    param = lv.pstart;
    if (lv.easy) lv.dist = lv.pstart;
    solved = false;
    resolved = false;
    trail = [];
    old_trails = [];
    msg = "";
    level_pts = 0;
    sim = {t: 0, t_end: 1, rate: 1, p: param, x_end: 0, miss: 0, explain: ""};
    state = "aim";
}

function load_level(_index) {
    level = _index;
    lv = levels[_index];
    tries = 0;
    reset_level_visuals();
    study_begin_exercise();
}

function phase_renews_on_retry() {
    return current_module >= 0 && current_phase < 2;
}

function prepare_retry(_restart) {
    var renew = study_exercise.needs_retry && phase_renews_on_retry();
    if (renew) {
        if (lv.easy) {
            lv = make_oblique(current_phase, lv.reach);
        } else {
            lv = make_level(current_module, current_phase, lv.dist);
        }
        levels[level] = lv;
    }
    if (_restart || renew) reset_level_visuals();
    else {
        sim.t = 0;
        state = "aim";
    }
    study_exercise.needs_retry = false;
    study_sync_resume();
    study_change();
}

function go_to_menu() {
    match_menu = "";
    hint_open = false;
    if (state != "menu") resume_state = state;
    state = "menu";


    menu_view = "home";
    menu_focus = 0;
}

function resume_game() {
    if (session_active) {
        state = resume_state;


    } else start_game();
}

function attempt_feedback() {
    return msg + (phase_renews_on_retry() ? " A próxima tentativa usa novos valores." : "");
}

// Posição e velocidade analíticas; não dependem de sprites nem da UI.
function state_at(_t) {
    var s = {x: 0, y: 0, vx: 0, vy: 0};
    switch (lv.type) {
        case 0: return oblique_position(sim.motion, _t);
        case 1: {
            s.x = horizontal_reach(sim.p, lv.wind, _t);
            s.y = max(0, lv.H - 0.5 * G * _t * _t);
            s.vx = sim.p + lv.wind * _t;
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
    if (state != "aim" || tries >= MAX_TRIES) return;
    hint_open = false;
    tries += 1;
    if (array_length(trail) > 0) array_push(old_trails, trail);
    trail = [];
    sim.p = param;
    sim.t = 0;
    sim.release_left = lv.type == 0 ? SLING_RELEASE_TIME : 0;
    if (lv.type != 2) {
        trail_prev_x = to_x(0);
        trail_prev_y = to_y(lv.H);
        trail_carry = 0;
    }
    switch (lv.type) {
        case 0: {
            sim.motion = oblique_motion(selected_angle(), lv.v0, lv.H, lv.wind);
            sim.t_end = sim.motion.duration;
            array_push(trail, [to_x(0), to_y(lv.H)]);
        } break;
        case 1: {
            sim.t_end = horizontal_time(lv.H);
            array_push(trail, [to_x(0), to_y(lv.H)]);
        } break;
        case 2: sim.t_end = lv.v0 / param; break;
    }
    sim.rate = max(1, sim.t_end / 8);
    state = "run";
    study_submit_attempt();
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
            var t = horizontal_time(lv.H);
            var horizontal_speed = horizontal_required_speed(lv.dist, lv.H, lv.wind);
            return "Queda livre: t = raiz(2 · altura / g) = " + fmt(t, 2) + " s\n"
                + (lv.wind == 0 ? "d = v0·t; v0 = d/t\n" : "d = v0·t + aV·t²/2; v0 = (d - aV·t²/2)/t\n")
                + "v0 = (" + fmt(lv.dist, 0) + (lv.wind == 0 ? "" : " - (" + fmt(lv.wind, 1) + ")·" + fmt(t, 2) + "²/2")
                + ") / " + fmt(t, 2) + " = " + fmt(horizontal_speed, 2) + " m/s.";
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
    if (state != "run") return;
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
        prepare_retry(false);
    }
}

// A lista e a geometria são compartilhadas pelo desenho e pela interação.
function menu_items() {
    var items = ["JOGAR", "MEU DESEMPENHO", "COMO JOGAR", "CONFIGURAÇÕES", "SAIR"];
    if (session_active) array_insert(items, 0, "CONTINUAR PARTIDA");
    return items;
}
function menu_box(_index) {
    var count = array_length(menu_items());
    var top = 450 - count * 33;
    var yy = top + _index * 66;
    return [414, yy, 866, yy + 56];
}
function menu_select(_index) {
    var items = menu_items();
    switch (items[clamp(_index, 0, array_length(items)-1)]) {
        case "CONTINUAR PARTIDA": resume_game(); break;
        case "JOGAR": menu_view = "modules"; catalog_scroll = 0; catalog_drag = false; break;
        case "MEU DESEMPENHO": menu_view = "study"; study_focus = 2; break;
        case "COMO JOGAR": menu_view = "help"; break;
        case "CONFIGURAÇÕES": menu_view = "settings"; settings_tab = 0; break;
        case "SAIR": study_request_exit(); break;
    }
    menu_focus = 0;
}
function settings_box(_index) {
    if (_index < 3) return [260 + _index*254, 194, 500 + _index*254, 246];
    if (_index == 3) return [800, 315, 984, 369];
    return [260, 572, 526, 628];
}
function settings_input(_accept, _back, _prev, _next) {
    var choices = settings_tab == 0 ? [0,1,2,3,4] : [0,1,2,4];
    var idx = 0;
    for (var k = 0; k < array_length(choices); k++) if (choices[k] == menu_focus) idx = k;
    if (_prev) idx = (idx + array_length(choices)-1) mod array_length(choices);
    if (_next) idx = (idx+1) mod array_length(choices);
    menu_focus = choices[idx];
    for (var k = 0; k < array_length(choices); k++) {
        var b = settings_box(choices[k]);
        if (mouse_clicked && hit(b[0],b[1],b[2],b[3])) { menu_focus = choices[k]; _accept = true; break; }
    }
    if (_back || (_accept && menu_focus == 4)) {
        if (match_menu == "settings") { match_menu = "options"; match_focus = 2; }
        else { menu_view = "home"; menu_focus = 0; }
        return;
    }
    if (_accept && menu_focus < 3) settings_tab = menu_focus;
    else if (_accept && menu_focus == 3) toggle_fullscreen();
}
function draw_settings() {
    ui_card(224, 110, 1056, 650, COL_SURFACE, true);
    ui_text(260, 133, "Configurações", 2.45, COL_TEXT, fa_left);
    var tabs = ["Vídeo", "Controles", "Sobre"];
    for (var i = 0; i < 3; i++) {
        var b = settings_box(i);
        ui_button(b[0],b[1],b[2],b[3],tabs[i],menu_focus==i,settings_tab==i);
    }
    ui_card(260, 268, 1018, 548, COL_SURFACE_2, false);
    if (settings_tab == 0) {
        ui_text(288, 302, "Modo de exibição", 1.65, COL_TEXT, fa_left);
        ui_text(288, 346, window_get_fullscreen() ? "Tela cheia" : "Janela", 1.24, COL_MUTED, fa_left);
        var b = settings_box(3);
        ui_button(b[0],b[1],b[2],b[3],"Alternar",menu_focus==3,true);
    } else if (settings_tab == 1) {
        var keys = ["Setas / Tab", "Enter / Espaço", "H", "Esc", "F11", "Shift"];
        var meanings = ["Navegar ou ajustar valores", "Confirmar / testar", "Abrir ou fechar dicas", "Abrir menu / voltar / fechar", "Alternar tela cheia", "Acelerar a simulação"];
        for (var i = 0; i < array_length(keys); i++) {
            var yy = 284 + i*41;
            ui_card(282,yy,475,yy+33,COL_SURFACE,false);
            ui_text(378,yy+6,keys[i],1.05,COL_ACCENT,fa_center);
            ui_text(505,yy+6,meanings[i],1.12,COL_TEXT,fa_left);
        }
    } else {
        ui_text(285, 286, "Trajetória - Física Interativa  ·  v0.4.8", 1.65, COL_ACCENT, fa_left);
        ui_text(285, 329, "Ciência da Computação - UESB", 1.13, COL_TEXT, fa_left);
        ui_wrap(285, 365, "Luiz Vicente Gomes Jirardi · Isis Caroline Lima Viana · Raimundo José Santiago Netto · Marcus Vinicius Magalhães França Filho · Kauan Rocha Barbosa · Raí Baleeiro Alves Silva · Jader Levi Nascimento A. Azevedo", 1.05, COL_TEXT, 700);
        ui_text(285, 482, "Recursos de cenário: Kenney Background Elements (CC0).", 1.02, COL_MUTED, fa_left);
    }
    var b = settings_box(4);
    ui_button(b[0],b[1],b[2],b[3],"VOLTAR",menu_focus==4,false);
}

function match_menu_box(_index) {
    if (_index == 4) return [874, 136, 922, 184];
    var yy=208+_index*75;
    return [368, yy, 912, yy+62];
}
function match_menu_open() {
    dragging_target=false;
    match_menu="options";
    match_focus=0;
}
function match_menu_close() { match_menu=""; match_focus=0; }
function match_restart_level() {
    // Uma tentativa enviada tem resultado definido, mesmo se a animação for interrompida.
    var was_running = state == "run";
    if (was_running) finish_run();
    match_menu_close();
    if (resolved) {
        // O resultado encerrado não pode ser desfeito na expedição.
        // Nas fases individuais, repetir é uma nova atividade com outros dados.
        if (!was_running && current_module >= 0) start_phase(current_module, current_phase);
        return;
    }
    prepare_retry(true);
}

function match_menu_input(_accept,_back,_prev,_next) {
    if (match_menu=="settings") { settings_input(_accept,_back,_prev,_next); return; }
    if (match_menu=="restart") {
        if (_back) { match_menu="options"; match_focus=1; return; }
        if (_prev || _next) match_focus=1-match_focus;
        if (mouse_clicked && hit(338,410,628,472)) { match_focus=0; _accept=true; }
        if (mouse_clicked && hit(652,410,942,472)) { match_focus=1; _accept=true; }
        if (_accept) {
            if (match_focus==0) match_restart_level();
            else { match_menu="options"; match_focus=1; }
        }
        return;
    }
    if (_back || (mouse_clicked && hit(MENU_X1,MENU_Y1,MENU_X2,MENU_Y2))) { match_menu_close(); return; }
    if (_prev) match_focus=(match_focus+4) mod 5;
    if (_next) match_focus=(match_focus+1) mod 5;
    for (var i=0;i<5;i++) {
        var b=match_menu_box(i);
        if (hit(b[0],b[1],b[2],b[3]) && (mouse_clicked || (input_mode=="mouse" && mouse_moved))) {
            match_focus=i; _accept=_accept || mouse_clicked; break;
        }
    }
    if (!_accept) return;
    switch (match_focus) {
        case 0: case 4: match_menu_close(); break;
        case 1: match_menu="restart"; match_focus=1; break;
        case 2: match_menu="settings"; settings_tab=0; menu_focus=0; break;
        case 3: go_to_menu(); break;
    }
}
function draw_match_menu() {
    draw_set_colour(COL_BG); draw_set_alpha(0.72);
    draw_rectangle(0,0,SW,SH,false); draw_set_alpha(1);
    if (match_menu=="settings") { draw_settings(); return; }
    if (match_menu=="restart") {
        ui_card(300,245,980,511,COL_SURFACE,true);
        ui_text(640,272,"Reiniciar fase?",2.3,COL_TEXT,fa_center);
        ui_wrap(338,333,(resolved ? "O resultado atual já foi registrado." : "As tentativas usadas serão mantidas. Nas fases fáceis, um erro gera novos dados."),1.12,COL_MUTED,600);
        ui_button(338,410,628,472,"REINICIAR",match_focus==0,false);
        ui_button(652,410,942,472,"CANCELAR",match_focus==1,true);
        return;
    }
    ui_card(334,116,946,540,COL_SURFACE,true);
    ui_text(368,142,"Menu",2.4,COL_TEXT,fa_left);
    var close_b=match_menu_box(4);
    ui_button(close_b[0],close_b[1],close_b[2],close_b[3],"",match_focus==4,false);
    draw_set_colour(COL_TEXT);
    draw_line_width(889,151,907,169,2); draw_line_width(907,151,889,169,2);
    var labels=["CONTINUAR JOGANDO","REINICIAR FASE","CONFIGURAÇÕES","MENU PRINCIPAL"];
    for (var i=0;i<array_length(labels);i++) {
        var b=match_menu_box(i);
        ui_button(b[0],b[1],b[2],b[3],labels[i],match_focus==i,i==0);
        var ix=b[0]+38, iy=(b[1]+b[3])/2;
        draw_set_colour(i==0 ? COL_BG : COL_MUTED);
        switch (i) {
            case 0: draw_triangle(ix-6,iy-9,ix-6,iy+9,ix+9,iy,false); break;
            case 1:
                draw_circle(ix,iy,9,true);
                draw_triangle(ix+3,iy-12,ix+12,iy-8,ix+3,iy-3,false);
                break;
            case 2:
                draw_circle(ix,iy,8,true); draw_circle(ix,iy,3,true);
                for (var j=0;j<8;j++) draw_line_width(ix+lengthdir_x(8,j*45),iy+lengthdir_y(8,j*45),ix+lengthdir_x(12,j*45),iy+lengthdir_y(12,j*45),2);
                break;
            case 3:
                draw_line_width(ix-11,iy-1,ix,iy-11,2); draw_line_width(ix,iy-11,ix+11,iy-1,2);
                draw_rectangle(ix-8,iy-2,ix+8,iy+10,true);
                break;
        }
    }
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

// Desenha índices matemáticos com a fonte Latin-1 existente, sem atlas Unicode extenso.
function math_parts(_value) {
    var parts = [];
    var plain = "";
    var at = 1;
    while (at <= string_length(_value)) {
        var token = "";
        var sub = "";
        if (string_copy(_value, at, 3) == "v0x") { token = "v0x"; sub = "0x"; }
        else if (string_copy(_value, at, 3) == "v0y") { token = "v0y"; sub = "0y"; }
        else if (string_copy(_value, at, 2) == "v0") { token = "v0"; sub = "0"; }
        else if (string_copy(_value, at, 2) == "aV") { token = "aV"; sub = "v"; }
        if (token != "") {
            plain += string_char_at(token, 1);
            array_push(parts, {label: plain, subscript: false});
            array_push(parts, {label: sub, subscript: true});
            plain = "";
            at += string_length(token);
        } else {
            plain += string_char_at(_value, at);
            at++;
        }
    }
    if (plain != "") array_push(parts, {label: plain, subscript: false});
    return parts;
}

function ui_math_text(_x, _y, _value, _scale, _color, _align, _max_width = 10000) {
    var fonte = fonte_corpo;
    var escala = max(0.72, _scale * 0.84);
    if (_scale >= 1.45) { fonte = fonte_destaque; escala = _scale / 1.65; }
    draw_set_font(fonte);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_colour(_color);
    var parts = math_parts(_value);
    var width_total = 0;
    for (var i = 0; i < array_length(parts); i++) {
        var piece = parts[i];
        width_total += string_width(piece.label) * (piece.subscript ? 0.70 : 1);
    }
    escala = min(escala, _max_width / max(1, width_total));
    var cursor = _x - (_align == fa_center ? width_total * escala / 2 : (_align == fa_right ? width_total * escala : 0));
    for (var i = 0; i < array_length(parts); i++) {
        var piece = parts[i];
        var factor = piece.subscript ? 0.70 : 1;
        var offset = piece.subscript ? string_height("0") * escala * 0.40 : 0;
        draw_text_transformed(cursor, _y + offset, piece.label, escala * factor, escala * factor, 0);
        cursor += string_width(piece.label) * escala * factor;
    }
}

function ui_math_lines(_x, _y, _value, _scale, _color, _max_width) {
    var lines = string_split(_value, "\n");
    for (var i = 0; i < array_length(lines); i++) {
        ui_math_text(_x, _y + i * 26, lines[i], _scale, _color, fa_left, _max_width);
    }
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
    var active = (input_mode == "keyboard" && _selected) || (input_mode == "mouse" && hit(_x1, _y1, _x2, _y2));
    var fill = _primary ? COL_OK : (active ? COL_SURFACE_2 : COL_SURFACE);
    var foreground = _primary ? COL_BG : COL_TEXT;
    if (active && hit(_x1, _y1, _x2, _y2) && mouse_check_button(mb_left)) {
        fill = merge_colour(fill, COL_BG, 0.20);
    }
    ui_card(_x1, _y1 + 3, _x2, _y2 + 3, COL_BG, false);
    ui_card(_x1, _y1, _x2, _y2, fill, !_primary);
    if (active) {
        draw_set_colour(_primary ? COL_BG : COL_CYAN);
        draw_roundrect(_x1 + 2, _y1 + 2, _x2 - 2, _y2 - 2, true);
        draw_roundrect(_x1 + 3, _y1 + 3, _x2 - 3, _y2 - 3, true);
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
        0.91, current_module >= 0 ? difficulty_text_color(current_phase) : COL_ACCENT, fa_left);
    if (current_module >= 0) {
        draw_set_colour(difficulty_color(current_phase));
        draw_roundrect(29, 23, 260, 54, true);
    }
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
    ui_button(MENU_X1, MENU_Y1, MENU_X2, MENU_Y2, "", false, false);
    draw_set_colour(COL_TEXT);
    for (var i = 0; i < 3; i++) draw_line_width(MENU_X1+12,MENU_Y1+12+i*7,MENU_X1+28,MENU_Y1+12+i*7,2);
    ui_text(MENU_X1 + 39, MENU_Y1 + 9, "Menu", 1.02, COL_TEXT, fa_left);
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
    draw_set_colour(surface_color);
    draw_rectangle(0, GROUND_Y, SW, GROUND_Y + 33, false);
    if (lv.type == 2) {
        // A pista é uma faixa dentro do terreno, não o limite inferior do cenário.
        // GROUND_Y continua sendo o plano de contato físico das rodas e da bandeira.
        draw_set_colour(make_colour_rgb(142, 174, 111));
        draw_rectangle(0, GROUND_Y - 38, SW, GROUND_Y + 33, false);
        draw_set_colour(make_colour_rgb(189, 173, 136));
        draw_rectangle(0, GROUND_Y - 31, SW, GROUND_Y + 14, false);
        draw_set_colour(make_colour_rgb(58, 70, 77));
        draw_rectangle(0, GROUND_Y - 28, SW, GROUND_Y + 10, false);
        draw_set_colour(make_colour_rgb(229, 219, 196));
        draw_line_width(0, GROUND_Y - 27, SW, GROUND_Y - 27, 2);
        draw_line_width(0, GROUND_Y + 9, SW, GROUND_Y + 9, 2);
        draw_set_colour(make_colour_rgb(238, 199, 110));
        for (var xx = 0; xx < SW; xx += 110) {
            draw_rectangle(xx, GROUND_Y - 19, xx + 57, GROUND_Y - 16, false);
        }
        draw_set_colour(make_colour_rgb(98, 144, 77));
        for (var grass_x = 28; grass_x < SW; grass_x += 113) {
            var gy = GROUND_Y + 27 + ((grass_x div 113) mod 2) * 2;
            draw_triangle(grass_x,gy,grass_x-7,gy-9,grass_x+2,gy-4,false);
            draw_triangle(grass_x,gy,grass_x+7,gy-10,grass_x+4,gy,false);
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
    draw_set_alpha(menu_view == "home" ? 0.25 : 0.62);
    draw_rectangle(0, 0, SW, SH, false);
    draw_set_alpha(1);
}
function draw_menu_home() {
    var items = menu_items();
    var first = menu_box(0);
    draw_logo_fit(spr_logo_trajetoria,640,first[1]-112,580,184);
    for (var i = 0; i < array_length(items); i++) {
        var b = menu_box(i);
        ui_button(b[0],b[1],b[2],b[3],items[i],menu_focus==i,i==0);
    }
    ui_text(1250, 690, "v0.4.8", 0.9, COL_TEXT, fa_right);
}

function draw_menu_help() {
    ui_text(640, 126, "Como jogar", 2.6, COL_TEXT, fa_center);
    ui_text(640, 197, "Uma experiência em quatro passos", 1.3, COL_MUTED, fa_center);

    var titles = ["Leia o desafio", "Ajuste a grandeza",
                  "Teste sua hipótese", "Analise o resultado"];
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
        ui_card(xx + 16, yy + 16, xx + 84, yy + 113, COL_SURFACE_2, false);
        ui_text(xx + 50, yy + 40, string(i+1), 2.15, COL_ACCENT, fa_center);
        ui_text(xx + 104, yy + 18, titles[i], 1.52, COL_TEXT, fa_left);
        ui_wrap(xx + 104, yy + 58, desc[i], 1.13, COL_MUTED, 410);
    }
    ui_button(73, 582, 352, 642, "VOLTAR AO MENU", menu_focus == 0, true);
}

function draw_menu_confirm() {
    ui_card(295, 184, 986, 567, COL_SURFACE, true);
    var restart = menu_confirm == "replace";
    ui_text(640, 223, restart ? "Começar novamente?" : "Deseja sair?",
            2.3, COL_TEXT, fa_center);
    ui_wrap(332, 300,
        restart
        ? "A nova partida substitui a partida em andamento. As estrelas registradas ficam salvas."
        : "O jogo será fechado. As estrelas já registradas ficam salvas.",
        1.35, COL_MUTED, 605);
    ui_button(332, 448, 625, 516,
              restart ? "SIM, RECOMEÇAR" : "SIM, SAIR", menu_focus == 0, false);
    ui_button(648, 448, 951, 516, "CANCELAR", menu_focus == 1, true);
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
        case "settings": draw_settings(); break;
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
// Catálogo declarativo; IDs e slots existentes permanecem estáveis para os saves.
module_catalog = [
    {mode_id: 0, title: module_titles[0], details: "Ângulo, velocidade inicial e influência do vento.", phase_count: 6, slot: 0, logo: spr_logo_obliquo, art: spr_card_obliquo},
    {mode_id: 1, title: module_titles[1], details: "Queda livre, velocidade horizontal e vento.", phase_count: 6, slot: 6, logo: spr_logo_horizontal, art: spr_card_horizontal},
    {mode_id: 2, title: module_titles[2], details: "Desaceleração e distância de parada.", phase_count: 6, slot: 12, logo: spr_logo_frenagem, art: spr_card_frenagem},
    {mode_id: -1, title: module_titles[3], details: "Seis desafios envolvendo os três movimentos.", phase_count: 0, slot: -1, logo: spr_logo_expedicao, art: spr_card_expedicao}
];
guide_titles = ["Entenda o movimento", "Identifique as grandezas", "Encontre a solução"];
// Estrelas pertencem à sessão de aprendizagem, não a um save permanente.
progress = array_create(18, 0);

function restore_session_progress(_data) {
    var result = array_create(18, 0);
    for (var i = 0; i < array_length(_data.records); i++) {
        var item = _data.records[i];
        // A expedição é independente das fases individuais.
        if (item.status != "won" || item.tier < 0 || item.phase < 1 || item.phase > 6 || floor(item.phase) != item.phase) continue;
        for (var j = 0; j < array_length(module_catalog); j++) {
            var entry = module_catalog[j];
            if (entry.mode_id < 0 || item.topic != entry.title || item.phase > entry.phase_count) continue;
            var slot = entry.slot + item.phase - 1;
            result[slot] = max(result[slot], clamp(floor(item.stars), 0, 3));
        }
    }
    return result;
}

function record_progress(_stars) {
    var slot = current_module * 6 + current_phase;
    if (slot < 0 || slot >= array_length(progress)) return;
    if (_stars <= progress[slot]) return;
    progress[slot] = clamp(_stars, 0, 3);
}

function difficulty_name(_phase) {
    var labels = ["Fácil", "Intermediário", "Difícil"];
    return labels[_phase div 2];
}

function difficulty_color(_phase) {
    if (_phase < 2) return COL_EASY;
    if (_phase < 4) return COL_MEDIUM;
    return COL_HARD;
}

function difficulty_text_color(_phase) {
    return _phase >= 4 ? COL_HARD_TEXT : difficulty_color(_phase);
}

function module_progress(_entry) {
    var completed = 0, stars = 0;
    for (var j = 0; j < _entry.phase_count; j++) {
        var slot = _entry.slot + j;
        var rating = slot >= 0 && slot < array_length(progress) ? clamp(progress[slot], 0, 3) : 0;
        completed += (rating > 0);
        stars += rating;
    }
    return {completed: completed, stars: stars, total: _entry.phase_count};
}
function catalog_total() {
    var completed = 0, stars = 0, total = 0;
    for (var i = 0; i < array_length(module_catalog); i++) {
        var value = module_progress(module_catalog[i]);
        completed += value.completed; stars += value.stars; total += value.total;
    }
    return {completed: completed, stars: stars, total: total};
}
function catalog_index_for_module(_module) {
    for (var i = 0; i < array_length(module_catalog); i++) if (module_catalog[i].mode_id == _module) return i;
    return 0;
}
function catalog_max_scroll() {
    return max(0, array_length(module_catalog)*(CAT_CARD_HEIGHT+CAT_GAP)-CAT_GAP-(CAT_BOTTOM-CAT_TOP));
}
function catalog_box(_index) {
    if (menu_view == "modules") {
        if (_index == array_length(module_catalog)) return [72, 19, 276, 71];
        var y1 = CAT_TOP + _index*(CAT_CARD_HEIGHT+CAT_GAP)-catalog_scroll;
        return [146, y1, 1120, y1+CAT_CARD_HEIGHT];
    }
    if (_index == 6) return [75, 590, 300, 645];
    var x2 = 75 + (_index div 2) * 385;
    var y2 = 246 + (_index mod 2) * 142;
    return [x2, y2, x2 + 355, y2 + 118];
}
function catalog_scrollbar() {
    var view_h = CAT_BOTTOM-CAT_TOP;
    var full_h = view_h + catalog_max_scroll();
    var thumb_h = max(44, view_h*view_h/max(1,full_h));
    var thumb_y = CAT_TOP + (view_h-thumb_h)*catalog_scroll/max(1,catalog_max_scroll());
    return [1140, thumb_y, 1156, thumb_y+thumb_h];
}
function catalog_reveal(_index) {
    if (_index >= array_length(module_catalog)) return;
    var _card_y = _index*(CAT_CARD_HEIGHT+CAT_GAP);
    if (_card_y < catalog_scroll) catalog_scroll = _card_y;
    if (_card_y+CAT_CARD_HEIGHT > catalog_scroll+CAT_BOTTOM-CAT_TOP)
        catalog_scroll = _card_y+CAT_CARD_HEIGHT-(CAT_BOTTOM-CAT_TOP);
    catalog_scroll = clamp(catalog_scroll,0,catalog_max_scroll());
}
function catalog_input(_accept, _back, _prev, _next) {
    var modules = menu_view == "modules";
    var last = modules ? array_length(module_catalog) : 6;
    menu_focus = clamp(menu_focus,0,last);
    if (_prev) menu_focus = (menu_focus + last) mod (last + 1);
    if (_next) menu_focus = (menu_focus + 1) mod (last + 1);
    if (modules) {
        if (_prev || _next || _accept) catalog_reveal(menu_focus);
        if (mouse_wheel_up()) { catalog_scroll -= 96; input_mode = "mouse"; }
        if (mouse_wheel_down()) { catalog_scroll += 96; input_mode = "mouse"; }
        var bar = catalog_scrollbar();
        if (mouse_clicked && hit(1128,CAT_TOP,1170,CAT_BOTTOM) && catalog_max_scroll()>0) {
            catalog_drag = true;
            catalog_drag_offset = hit(1128,bar[1],1170,bar[3]) ? mouse_gui_y-bar[1] : (bar[3]-bar[1])/2;
        }
        if (!mouse_check_button(mb_left)) catalog_drag = false;
        if (catalog_drag) {
            var thumb_h = bar[3]-bar[1];
            catalog_scroll = (mouse_gui_y-CAT_TOP-catalog_drag_offset)/max(1,CAT_BOTTOM-CAT_TOP-thumb_h)*catalog_max_scroll();
        }
        catalog_scroll = clamp(catalog_scroll,0,catalog_max_scroll());
    }
    for (var i = 0; i <= last; i++) {
        var b = catalog_box(i);
        if (modules && i < last && !hit(146,CAT_TOP,1120,CAT_BOTTOM)) continue;
        if (hit(b[0],b[1],b[2],b[3]) && (mouse_clicked || (input_mode=="mouse" && mouse_moved)) && !catalog_drag) {
            menu_focus = i;
            _accept = _accept || mouse_clicked;
            break;
        }
    }
    if (_back || (_accept && menu_focus == last)) {
        catalog_drag = false;
        menu_view = modules ? "home" : "modules";
        menu_focus = modules ? 0 : catalog_index_for_module(chosen_module);
    } else if (_accept) {
        if (!modules) request_session(chosen_module, menu_focus);
        else {
            var entry = module_catalog[menu_focus];
            if (entry.mode_id < 0) request_session(-1,0);
            else {
                chosen_module = entry.mode_id;
                menu_view = "phases";
                menu_focus = 0;
            }
        }
    }
}

function request_session(_module, _phase) {
    if (session_active && current_module == _module && (_module < 0 || current_phase == _phase)) {
        resume_game();
        return;
    }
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

function draw_logo_fit(_sprite, _cx, _cy, _max_w, _max_h) {
    var factor = min(_max_w/sprite_get_width(_sprite),_max_h/sprite_get_height(_sprite));
    draw_sprite_ext(_sprite,0,_cx,_cy,factor,factor,0,c_white,1);
}
function draw_module_catalog() {
    var count = array_length(module_catalog);
    for (var i = 0; i < count; i++) {
        var b = catalog_box(i);
        if (b[3] <= CAT_TOP || b[1] >= CAT_BOTTOM) continue;
        var xx=b[0], yy=b[1];
        var entry=module_catalog[i];
        var value=module_progress(entry);
        var selected=(input_mode=="keyboard" && menu_focus==i) ||
            (input_mode=="mouse" && hit(xx,max(yy,CAT_TOP),b[2],min(b[3],CAT_BOTTOM)));
        ui_card(xx,yy,b[2],b[3],selected ? COL_SURFACE_2 : COL_SURFACE,true);
        draw_logo_fit(entry.art,xx+137,yy+90,250,156);
        ui_text(xx+282,yy+20,entry.title,1.6,COL_TEXT,fa_left);
        ui_wrap(xx+282,yy+66,entry.details,1.05,COL_MUTED,650);
        if (entry.phase_count>0) {
            ui_text(xx+282,yy+113,string(value.completed)+"/"+string(value.total)+" concluídas",1.05,COL_TEXT,fa_left);
            draw_rating_star(xx+510,yy+126,COL_ACCENT);
            ui_text(xx+526,yy+113,string(value.stars)+"/"+string(value.total*3)+" estrelas",1.05,COL_ACCENT,fa_left);
            ui_card(xx+282,yy+150,xx+687,yy+158,COL_STROKE,false);
            if (value.completed>0) ui_card(xx+282,yy+150,xx+282+405*value.completed/value.total,yy+158,COL_OK,false);
        } else {
            ui_text(xx+282,yy+115,"Desafio misto · 6 etapas",1.05,COL_ACCENT,fa_left);
        }
        ui_button(xx+752,yy+112,xx+954,yy+160,entry.mode_id<0 ? "INICIAR" : "VER FASES",selected,true);
        if (selected) {
            draw_set_colour(COL_CYAN);
            draw_roundrect(xx+2,yy+2,b[2]-2,b[3]-2,true);
            draw_roundrect(xx+3,yy+3,b[2]-3,b[3]-3,true);
        }
    }
    // Cabeçalho e rodapé opacos recortam visualmente cartões parcialmente visíveis.
    draw_set_colour(COL_BG);
    draw_rectangle(0,0,SW,CAT_TOP-1,false);
    draw_rectangle(0,CAT_BOTTOM+1,SW,SH,false);
    draw_set_colour(COL_SURFACE);
    draw_rectangle(0,0,SW,84,false);
    var back_box=catalog_box(count);
    ui_button(back_box[0],back_box[1],back_box[2],back_box[3],"VOLTAR",menu_focus==count,false);
    var totals=catalog_total();
    draw_rating_star(888,44,COL_ACCENT);
    ui_text(908,30,string(totals.stars)+"/"+string(totals.total*3)+" estrelas",1.12,COL_ACCENT,fa_left);
    ui_text(1210,30,string(totals.completed)+"/"+string(totals.total)+" fases",1.12,COL_TEXT,fa_right);
    if (catalog_max_scroll()>0) {
        ui_card(1140,CAT_TOP,1156,CAT_BOTTOM,COL_BG,false);
        var thumb=catalog_scrollbar();
        ui_card(thumb[0],thumb[1],thumb[2],thumb[3],COL_MUTED,false);
    }
}
function draw_catalog() {
    if (menu_view=="modules") { draw_module_catalog(); return; }
    var entry=module_catalog[catalog_index_for_module(chosen_module)];
    draw_logo_fit(entry.logo,640,113,800,135);
    for (var i=0; i<entry.phase_count; i++) {
        var b=catalog_box(i);
        var xx=b[0], yy=b[1];
        var color=difficulty_color(i);
        var selected=(input_mode=="keyboard" && menu_focus==i) || (input_mode=="mouse" && hit(b[0],b[1],b[2],b[3]));
        ui_card(xx,yy,b[2],b[3],selected ? COL_SURFACE_2 : COL_SURFACE,false);
        draw_set_colour(color);
        draw_roundrect(xx,yy,b[2],b[3],true);
        draw_roundrect(xx+1,yy+1,b[2]-1,b[3]-1,true);
        if (selected) {
            draw_set_colour(COL_TEXT);
            draw_roundrect(xx+4,yy+4,b[2]-4,b[3]-4,true);
            draw_roundrect(xx+5,yy+5,b[2]-5,b[3]-5,true);
        }
        if (i mod 2 == 0) ui_text(xx,yy-42,difficulty_name(i),1.25,difficulty_text_color(i),fa_left);
        var rating=progress[entry.slot+i];
        ui_card(xx+14,yy+14,xx+100,yy+104,merge_colour(COL_BG,color,0.13),false);
        ui_text(xx+57,yy+33,string(i+1),2.45,difficulty_text_color(i),fa_center);
        ui_text(xx+118,yy+20,"Fase "+string(i+1),1.52,COL_TEXT,fa_left);
        ui_text(xx+118,yy+68,rating>0 ? "Concluída" : "Disponível",1.05,COL_MUTED,fa_left);
        for (var star_index=0;star_index<3;star_index++) {
            draw_rating_star(b[2]-29-(2-star_index)*27,yy+79,star_index<rating ? COL_ACCENT : COL_STROKE);
        }
    }
    var back_box=catalog_box(entry.phase_count);
    ui_button(back_box[0],back_box[1],back_box[2],back_box[3],"VOLTAR",menu_focus==entry.phase_count,false);
}

function draw_rating_star(_x, _y, _color) {
    var earned = _color == COL_ACCENT;
    draw_sprite_ext(spr_estrela, 0, _x, _y, 22/64, 22/64, 0,
        earned ? c_white : c_gray, earned ? 1 : 0.42);
}

function guide_concepts() {
    if (lv.type == 0) return [["Horizontal", lv.wind == 0 ? "Sem vento, a velocidade horizontal permanece constante." : "O vento acelera ou desacelera a bola horizontalmente."], ["Vertical", "A gravidade reduz a velocidade de subida e acelera a queda."]];
    if (lv.type == 1) return [["Horizontal", lv.wind == 0 ? "A velocidade na borda determina o alcance." : "O vento altera a velocidade horizontal durante a queda."], ["Vertical", "A altura determina o tempo de queda. O vento horizontal não altera esse tempo."]];
    return [["Velocidade", "O veículo perde velocidade de forma constante até parar."], ["Desaceleração", "Quanto maior a desaceleração, menor a distância de parada."]];
}
function guide_quantities() {
    if (lv.type == 0) {
        var items = [["v0", "Velocidade inicial", "m/s"], ["a", "Ângulo de lançamento", "°"], ["h", "Altura inicial", "m"], ["g", "Gravidade", "m/s²"], ["v0x", "Velocidade horizontal", "m/s"], ["v0y", "Velocidade vertical", "m/s"], ["t", "Tempo de voo", "s"], ["d", "Alcance", "m"]];
        if (lv.wind != 0) array_push(items,["aV", "Aceleração do vento", "m/s²"]);
        return items;
    }
    if (lv.type == 1) {
        var items = [["v0", "Velocidade na borda", "m/s"], ["h", "Altura inicial", "m"], ["g", "Gravidade", "m/s²"], ["t", "Tempo de queda", "s"], ["d", "Alcance", "m"]];
        if (lv.wind != 0) array_push(items,["aV", "Aceleração do vento", "m/s²"]);
        return items;
    }
    return [["v0", "Velocidade inicial", "m/s"], ["v", "Velocidade final", "m/s"], ["a", "Desaceleração", "m/s²"], ["d", "Distância de parada", "m"]];
}
function guide_steps() {
    if (lv.type == 0) return [["Separe a velocidade", "v0x = v0·cos(a)     v0y = v0·sen(a)", lv.easy ? "Use o ângulo informado." : "Escolha um ângulo para investigar."], ["Encontre o tempo de voo", "t = (v0y + raiz(v0y² + 2·g·h)) / g", "Use a componente vertical e a altura."], ["Calcule o alcance", lv.wind == 0 ? "d = v0x·t" : "d = v0x·t + aV·t²/2", lv.easy ? "Posicione o alvo nessa distância." : "Compare o alcance com o alvo e ajuste o ângulo."]];
    if (lv.type == 1) return [["Encontre o tempo de queda", "t = raiz(2·h/g)", "Use a altura e a gravidade."], ["Relacione distância e tempo", lv.wind == 0 ? "d = v0·t" : "d = v0·t + aV·t²/2", lv.wind == 0 ? "A velocidade horizontal é constante." : "Respeite o sinal da aceleração do vento."], ["Isole a velocidade inicial", lv.wind == 0 ? "v0 = d/t" : "v0 = (d - aV·t²/2)/t", "Ajuste a velocidade na borda com o valor encontrado."]];
    return [["Use a equação de Torricelli", "v² = v0² - 2·a·d", "A velocidade final é zero."], ["Isole a desaceleração", "a = v0² / (2·d)", "Use a velocidade inicial e a distância."], ["Ajuste o controle", "a em m/s²", "Compare a parada com o alvo."]];
}

function guide_tab_box(_index) {
    var xx = 148 + 330 * _index;
    return [xx, 205, xx + 315, 258];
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
    draw_set_alpha(0.80);
    draw_rectangle(0,0,SW,SH,false);
    draw_set_alpha(1);
    ui_card(115,128,1164,624,COL_SURFACE,true);
    draw_sprite_ext(spr_dica,0,170,169,0.57,0.57,0,c_white,1);
    ui_text(205,145,"Guia de Física",2.15,COL_TEXT,fa_left);
    ui_button(GUIDE_CLOSE_X1, GUIDE_CLOSE_Y1, GUIDE_CLOSE_X2, GUIDE_CLOSE_Y2,"",hint_focus==3,false);
    draw_set_colour(COL_TEXT);
    draw_line_width(1096,164,1112,180,2);
    draw_line_width(1112,164,1096,180,2);
    if (input_mode == "mouse" && hit(GUIDE_CLOSE_X1, GUIDE_CLOSE_Y1, GUIDE_CLOSE_X2, GUIDE_CLOSE_Y2)) {
        ui_text(1066, 162, "Fechar", 0.94, COL_MUTED, fa_right);
    }
    for (var i=0;i<3;i++) {
        var b=guide_tab_box(i);
        ui_button(b[0],b[1],b[2],b[3],guide_titles[i],hint_focus==i,hint_tab==i);
    }
    if (hint_tab == 0) {
        ui_card(148,278,465,590,COL_SURFACE_2,false);
        ui_text(306,298,"Esquema do movimento",1.15,COL_ACCENT,fa_center);
        draw_guide_diagram(199,374);
        var items=guide_concepts();
        for (var i=0;i<2;i++) {
            var yy=278+i*160;
            ui_card(481,yy,1130,yy+146,COL_SURFACE_2,false);
            ui_text(506,yy+18,items[i][0],1.65,i==0?COL_CYAN:COL_OK,fa_left);
            ui_wrap(506,yy+65,items[i][1],1.20,COL_TEXT,596);
        }
    } else if (hint_tab == 1) {
        var items=guide_quantities();
        for (var i=0;i<array_length(items);i++) {
            var xx=148+(i mod 3)*330;
            var yy=278+(i div 3)*107;
            ui_card(xx,yy,xx+315,yy+96,COL_SURFACE_2,false);
            ui_math_text(xx+18,yy+10,items[i][0],1.75,COL_ACCENT,fa_left,190);
            ui_text(xx+18,yy+49,items[i][1],1.03,COL_TEXT,fa_left);
            ui_text(xx+298,yy+12,items[i][2],1.02,COL_MUTED,fa_right);
        }
    } else {
        var items=guide_steps();
        for (var i=0;i<3;i++) {
            var yy=278+i*106;
            ui_card(148,yy,1130,yy+96,COL_SURFACE_2,false);
            ui_text(170,yy+12,string(i+1),1.65,COL_ACCENT,fa_left);
            ui_text(217,yy+10,items[i][0],1.35,COL_TEXT,fa_left);
            ui_math_text(217,yy+50,items[i][1],1.18,COL_ACCENT,fa_left,490);
            ui_wrap(732,yy+16,items[i][2],1.03,COL_MUTED,370);
        }
    }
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
    var span = SW + 160;
    var shift = (current_time / 1000 * (50 + abs(lv.wind)*24)) mod span;
    for (var i = 0; i < 5; i++) {
        var xx = ((i*span/5 + direction_sign*shift + span) mod span)-80;
        var yy = (lv.type == 1 ? 224 : 166) + 14 * (i mod 2);
        draw_sprite_ext(spr_vento, 0, xx, yy, direction_sign * 0.38, 0.38, 0, c_white, 0.75);
    }
}
function trail_add(_x, _y) {
    var length_px = point_distance(trail_prev_x, trail_prev_y, _x, _y);
    var spacing = 14;
    if (length_px > 0.0001) {
        var offset = spacing - trail_carry;
        while (offset <= length_px) {
            var ratio = offset / length_px;
            array_push(trail, [lerp(trail_prev_x, _x, ratio), lerp(trail_prev_y, _y, ratio)]);
            offset += spacing;
        }
        trail_carry = (trail_carry + length_px) mod spacing;
    }
    trail_prev_x = _x;
    trail_prev_y = _y;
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
        ui_math_text(_x + 142, _y + 92, "v0x", 1, COL_TEXT, fa_left);
        ui_math_text(_x + 12, _y + 5, "v0y", 1, COL_TEXT, fa_left);
        ui_math_text(_x + 125, _y + 20, "v0", 1, COL_ACCENT, fa_left);
    } else if (lv.type == 1) {
        draw_set_colour(COL_STROKE);
        draw_rectangle(_x, _y + 35, _x + 43, _y + 110, false);
        guide_arrow(_x + 44, _y + 33, 96, 0, COL_ACCENT);
        guide_arrow(_x + 54, _y + 40, 0, 69, COL_CYAN);
        ui_text(_x + 145, _y + 23, "v", 1, COL_TEXT, fa_left);
        ui_text(_x + 63, _y + 78, "g", 1, COL_TEXT, fa_left);
        if (lv.wind != 0) {
            guide_arrow(_x+92,_y+135,sign(lv.wind)*50,0,COL_CYAN);
            ui_math_text(_x+95,_y+149,"aV",1,COL_CYAN,fa_center);
        }
    } else {
        draw_set_colour(COL_STROKE);
        draw_line_width(_x + 5, _y + 90, _x + 182, _y + 90, 4);
        guide_arrow(_x + 46, _y + 39, 111, 0, COL_OK);
        guide_arrow(_x + 110, _y + 67, -65, 0, COL_ACCENT);
        ui_math_text(_x + 161, _y + 28, "v0", 1, COL_TEXT, fa_left);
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
