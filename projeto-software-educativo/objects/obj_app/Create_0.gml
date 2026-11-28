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
CTRL_SLIDER_X1 = 320;
CTRL_SLIDER_X2 = 917;
CTRL_SLIDER_Y = 665;
CTRL_SLIDER_HIT_TOP = 649;
CTRL_SLIDER_HIT_BOTTOM = 701;
CTRL_SLIDER_VALUE_Y = 687;
CTRL_SLIDER_LIMITS_Y = 635;
CTRL_ACTION_X1 = 975;
CTRL_ACTION_X2 = 1252;
CTRL_ACTION_Y1 = 642;
CTRL_ACTION_Y2 = 701;
// A área clicável do resultado compartilha valores com o desenho.
RESULT_ACTION_X1 = 755;
RESULT_ACTION_X2 = 1097;
RESULT_ACTION_Y1 = 454;
RESULT_ACTION_Y2 = 512;
// Entrada do Caderno no cabeçalho da missão.
NB_BUTTON_X1 = 1070;
NB_BUTTON_Y1 = 116;
NB_BUTTON_X2 = 1247;
NB_BUTTON_Y2 = 157;


atualizar_gui_responsiva();
G = 9.8;
GROUND_Y = 590;
ORIGIN_X = 100;
BALL_R = 8;
MAX_TRIES = 3;
TOTAL_LEVELS = 6;

COL_BG = make_colour_rgb(11, 17, 34);
COL_SURFACE = make_colour_rgb(25, 36, 62);
COL_SURFACE_2 = make_colour_rgb(36, 49, 78);
COL_STROKE = make_colour_rgb(73, 91, 123);
COL_TEXT = make_colour_rgb(243, 246, 255);
COL_MUTED = make_colour_rgb(178, 193, 216);
COL_ACCENT = make_colour_rgb(255, 208, 100);
COL_CYAN = make_colour_rgb(92, 219, 236);
COL_OK = make_colour_rgb(95, 223, 164);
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
menu_confirm = ""; // restart | exit
paused = false;
pause_focus = 0;
pause_confirm = false;
session_active = false;
resume_state = "aim";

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

// Caderno: páginas independentes por desafio, em coordenadas GUI.
notebook_open = false;
notebook_page = 0;
notebook_pages = [];
notebook_selected = -1;
notebook_dragging = false;
notebook_drag_dx = 0;
notebook_drag_dy = 0;
notebook_editing = false;
notebook_edit_original = "";
notebook_edit_buffer = "";
notebook_last_save_ok = true;
notebook_autosave_tick = 0;
notebook_save_filename = "trajetoria_caderno_v2.sav";
mission_hitboxes = [];


// Fundo determinístico durante uma sessão: evita cintilação aleatória por frame.
stars = [];
for (var j = 0; j < 76; j++) {
    array_push(stars, {x: irandom_range(18, 1262), y: irandom_range(20, 650),
                       r: choose(1, 1, 1, 2), phase: random(6.28)});
}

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

// O gerador e os 3 modelos abaixo são adaptação direta do jogo enviado.
function make_level(_type) {
    var L = {type: _type, tol: 2, ppm: 11};
    switch (_type) {
        case 0: {
            var v0 = choose(20, 22, 25, 28, 30);
            var angle = irandom_range(20, 70);
            L.title = "Lançamento oblíquo";
            L.v0 = v0;
            L.dist = round(v0 * v0 * dsin(2 * angle) / G);
            L.param_name = "Ângulo de lançamento";
            L.unit = "°";
            L.pmin = 5; L.pmax = 85; L.pstart = 30;
            L.coarse = 5; L.fine = 1; L.dec = 0;
            L.question = "Um canhão dispara com velocidade de " + string(v0)
                + " m/s. Qual ângulo permite atingir o alvo a " + string(L.dist)
                + " m? Gravidade: 9,8 m/s². Despreze o ar.";
            L.objective = "Qual ângulo faz o projétil atingir o alvo a "
                + string(L.dist) + " m?";
            L.data1 = "Velocidade: " + string(v0) + " m/s";
            L.data2 = "Alvo: " + string(L.dist) + " m";
            L.data3 = "Gravidade: 9,8 m/s²";
            L.data4 = "Sem resistência do ar";
            L.hint = "Observe a distância alcançada e ajuste o ângulo. "
                + "Ângulos diferentes podem produzir o mesmo alcance.";
        } break;
        case 1: {
            var h = choose(20, 25, 30, 35, 40);
            var horizontal_speed = irandom_range(8, 22);
            L.title = "Lançamento horizontal";
            L.H = h;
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
            L.data2 = "Alvo: " + string(L.dist) + " m";
            L.data3 = "Gravidade: 9,8 m/s²";
            L.data4 = "Sem resistência do ar";
            L.hint = "A altura determina o tempo de queda. "
                + "A velocidade horizontal muda o ponto de chegada.";
        } break;
        case 2: {
            var v = choose(15, 20, 25);
            var a = choose(4, 5, 6, 8);
            L.title = "Frenagem (MRUV)";
            L.ppm = 12;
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
            L.data2 = "Alvo: " + string(L.dist) + " m";
            L.data3 = "Velocidade final: 0 m/s";
            L.data4 = "Frenagem constante";
            L.hint = "Uma desaceleração maior reduz a distância de parada. "
                + "Compare a posição final do veículo com o alvo.";
        } break;
    }
    return L;
}

function start_game() {
    // Nova expedição: páginas novas, sem misturar dados anteriores.
    notebook_pages = [];
    for (var nb_reset = 0; nb_reset < TOTAL_LEVELS; nb_reset++) {
        array_push(notebook_pages, {cards: [], next_id: 1});
    }
    notebook_open = false;
    notebook_editing = false;
    notebook_selected = -1;
    notebook_dragging = false;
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

function load_level(_index) {
    level = _index;
    notebook_open = false;
    notebook_page = level;
    notebook_selected = -1;
    notebook_dragging = false;
    notebook_editing = false;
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
    notebook_save();
}

function go_to_menu() {
    notebook_close();
    if (state != "menu") resume_state = state;
    state = "menu";
    notebook_save();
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

// Posição e velocidade analíticas; não dependem de sprites nem da UI.
function state_at(_t) {
    var s = {x: 0, y: 0, vx: 0, vy: 0};
    switch (lv.type) {
        case 0: {
            var vx0 = lv.v0 * dcos(sim.p);
            var vy0 = lv.v0 * dsin(sim.p);
            s.x = vx0 * _t;
            s.y = max(0, vy0 * _t - 0.5 * G * _t * _t);
            s.vx = vx0;
            s.vy = vy0 - G * _t;
        } break;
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
    tries += 1;
    notebook_save();
    if (array_length(trail) > 0) array_push(old_trails, trail);
    trail = [];
    sim.p = param;
    sim.t = 0;
    switch (lv.type) {
        case 0: sim.t_end = 2 * lv.v0 * dsin(param) / G; break;
        case 1: sim.t_end = sqrt(2 * lv.H / G); break;
        case 2: sim.t_end = lv.v0 / param; break;
    }
    sim.rate = max(1, sim.t_end / 8);
    state = "run";
}

function make_explain() {
    switch (lv.type) {
        case 0: {
            var arg = clamp(lv.dist * G / sqr(lv.v0), 0, 1);
            var a = 0.5 * darcsin(arg);
            return "Alcance = v0² · sen(2·ângulo) / g\n"
                + "sen(2·ângulo) = " + fmt(lv.dist, 0) + " · 9,8 / "
                + fmt(sqr(lv.v0), 0) + " = " + fmt(arg, 3) + "\n"
                + "Ângulo aprox. " + fmt(a, 1) + "° ou " + fmt(90 - a, 1) + "°.";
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
    if (resolved) sim.explain = make_explain();
    state = "result";
    notebook_save();
}

function next_after_result() {
    if (state != "result") return;
    if (resolved) {
        if (level + 1 >= TOTAL_LEVELS) {
            state = "end";
            resume_state = "end"; // o aluno pode revisar o caderno ao terminar
            notebook_save();
        }
        else load_level(level + 1);
    } else {
        sim.t = 0;
        state = "aim";
    }
}

// As 4 opções são alcançáveis por teclado e mouse.
function menu_label(_index) {
    if (session_active) {
        switch (_index) {
            case 0: return resume_state == "end" ? "REVISAR EXPEDIÇÃO" : "CONTINUAR EXPEDIÇÃO";
            case 1: return "NOVA EXPEDIÇÃO";
            case 2: return "COMO JOGAR";
            case 3: return "SAIR";
        }
    } else {
        switch (_index) {
            case 0: return "COMEÇAR EXPEDIÇÃO";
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
            else start_game();
        } break;
        case 1: {
            if (session_active) {
                menu_confirm = "restart";
                menu_view = "confirm";
            } else menu_view = "help";
        } break;
        case 2: {
            menu_view = session_active ? "help" : "about";
        } break;
        case 3: {
            menu_confirm = "exit";
            menu_view = "confirm";
        } break;
    }
    menu_focus = 0;
}

function confirm_menu_action() {
    if (menu_confirm == "restart") start_game();
    else if (menu_confirm == "exit") {
        notebook_save();
        liberar_fontes_ui();
        game_end();
    }
}

function adjust_param(_change) {
    param = clamp(round((param + _change) * 10) / 10, lv.pmin, lv.pmax);
    sim.p = param;
}

// DESENHO: helpers são métodos de instância declarados no Create, não closures locais.
function ui_text(_x, _y, _string, _scale, _color, _align) {
    // Hierarquia visual sem depender de escalar a fonte padrão de 12pt.
    var fonte = fonte_corpo;
    var escala = max(0.86, _scale * 0.84);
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
    var chip_width = string_width(_label) * 0.86 + 46;
    var em_foco = !notebook_open && input_mode == "mouse"
        && hit(_x, _y, _x + chip_width, _y + 31);
    ui_card(_x, _y, _x + chip_width, _y + 31,
            em_foco ? COL_SURFACE_2 : COL_SURFACE, true);
    ui_text(_x + 11, _y + 4, _label, 1.00, COL_TEXT, fa_left);
    ui_text(_x + chip_width - 12, _y + 4, "+", 1.00, COL_CYAN, fa_right);
    return _x + chip_width + 9;
}

// Cabeçalho compacto: missão > pergunta > grandezas físicas.
// O painel não cresce conforme o texto gerado; os enunciados são curtos.
function draw_mission_header() {
    ui_card(15, 13, 1265, 174, COL_SURFACE, true);

    ui_text(33, 26, "DESAFIO " + string(level + 1) + "/" + string(TOTAL_LEVELS),
            1.08, COL_ACCENT, fa_left);
    ui_text(246, 23, lv.title, 1.57, COL_TEXT, fa_left);
    ui_text(1242, 28, "PONTOS: " + string(pontos) +
            "     TENTATIVA: " + string(min(tries + (state == "aim" ? 1 : 0), MAX_TRIES))
            + "/" + string(MAX_TRIES), 1.03, COL_MUTED, fa_right);

    draw_set_colour(COL_STROKE);
    draw_line(33, 66, 1247, 66);
    ui_text(33, 78, lv.objective, 1.35, COL_TEXT, fa_left);

    // A hitbox usa exatamente a geometria que foi desenhada.
    mission_hitboxes = [];
    var labels = [lv.data1, lv.data2, lv.data3, lv.data4];
    var next_x = 33;
    for (var chip_i = 0; chip_i < array_length(labels); chip_i++) {
        var chip_start = next_x;
        next_x = ui_chip(chip_start, 121, labels[chip_i]);
        array_push(mission_hitboxes, {x1: chip_start, x2: next_x - 9,
                                     y1: 121, y2: 152, evidence: chip_i});
    }

    // Progresso discreto: seis marcadores não competem com a pergunta.
    for (var progress_index = 0; progress_index < TOTAL_LEVELS; progress_index++) {
        draw_set_colour(progress_index < level ? COL_OK :
                        (progress_index == level ? COL_ACCENT : COL_STROKE));
        var seg_x = 33 + progress_index * 34;
        draw_roundrect(seg_x, 161, seg_x + 26, 165, false);
    }
    ui_card(NB_BUTTON_X1, NB_BUTTON_Y1, NB_BUTTON_X2, NB_BUTTON_Y2,
            input_mode == "mouse" && hit(NB_BUTTON_X1, NB_BUTTON_Y1,
                                         NB_BUTTON_X2, NB_BUTTON_Y2)
            ? COL_SURFACE_2 : COL_SURFACE, true);
    ui_text((NB_BUTTON_X1 + NB_BUTTON_X2) * 0.5, NB_BUTTON_Y1 + 8,
            "CADERNO [C]", 1.03, COL_CYAN, fa_center);
}

function ui_button(_x1, _y1, _x2, _y2, _label, _selected, _primary) {
    var active = _selected || (input_mode == "mouse" && hit(_x1, _y1, _x2, _y2));
    var fill = _primary ? COL_ACCENT : (active ? COL_SURFACE_2 : COL_SURFACE);
    var foreground = _primary ? COL_BG : COL_TEXT;
    ui_card(_x1, _y1, _x2, _y2, fill, !_primary);
    if (active) {
        draw_set_colour(_primary ? COL_TEXT : COL_CYAN);
        draw_roundrect(_x1 + 2, _y1 + 2, _x2 - 2, _y2 - 2, true);
    }
    ui_text(_x1 + 23, _y1 + 18, _label, 1.22, foreground, fa_left);
    ui_text(_x2 - 26, _y1 + 17, ">", 1.45, foreground, fa_right);
}

function draw_stars() {
    for (var i = 0; i < array_length(stars); i++) {
        var st = stars[i];
        draw_set_alpha(0.3 + 0.25 * (1 + sin(current_time / 1250 + st.phase)));
        draw_set_colour(COL_MUTED);
        draw_circle(st.x, st.y, st.r, false);
    }
    draw_set_alpha(1);
}

function draw_menu_background() {
    draw_rectangle_colour(0, 0, SW, SH,
        COL_BG, COL_BG, make_colour_rgb(20, 31, 57),
        make_colour_rgb(20, 31, 57), false);
    draw_stars();
    draw_set_colour(COL_STROKE);
    draw_line(65, 96, 1215, 96);
    draw_line(65, 667, 1215, 667);
    ui_card(66, 31, 106, 69, COL_ACCENT, false);
    ui_text(86, 39, "T", 1.45, COL_BG, fa_center);
    ui_text(121, 39, "TRAJETÓRIA", 1.5, COL_TEXT, fa_left);
    ui_text(1213, 42, "LABORATÓRIO INTERATIVO   /   v0.2.0", 0.92, COL_MUTED, fa_right);
    ui_text(68, 682, "SETAS/TAB: NAVEGAR  ·  ENTER: CONFIRMAR  ·  ESC: VOLTAR  ·  F11: TELA CHEIA", 0.9, COL_MUTED, fa_left);
}

function draw_menu_home() {
    ui_text(73, 148, "FÍSICA É", 3.1, COL_TEXT, fa_left);
    ui_text(73, 202, "EXPERIMENTAR.", 3.1, COL_ACCENT, fa_left);
    ui_wrap(74, 286,
        "Resolva desafios, teste hipóteses e entenda cada movimento. "
        + "A Física ganha vida quando você experimenta.",
        1.25, COL_MUTED, 480);

    for (var i = 0; i < 4; i++) {
        var y1 = 384 + i * 66;
        ui_button(72, y1, 493, y1 + 57,
            menu_label(i), menu_focus == i, i == 0);
    }

    ui_card(554, 123, 1207, 634, COL_SURFACE, true);
    ui_text(581, 148, "SUA PRÓXIMA DESCOBERTA", 1.05, COL_CYAN, fa_left);
    ui_text(581, 180, "Transforme números", 1.6, COL_TEXT, fa_left);
    ui_text(581, 210, "em movimento.", 1.6, COL_TEXT, fa_left);

    // Composição geométrica original: planeta, órbitas e pequena nave.
    var px = 960, py = 405;
    draw_set_colour(COL_STROKE);
    draw_ellipse(px - 193, py - 124, px + 193, py + 124, true);
    draw_ellipse(px - 245, py - 160, px + 245, py + 160, true);
    draw_set_alpha(0.2);
    draw_set_colour(COL_CYAN);
    draw_circle(px, py, 133, false);
    draw_set_alpha(1);
    draw_set_colour(make_colour_rgb(50, 102, 138));
    draw_circle(px, py, 112, false);
    draw_set_colour(make_colour_rgb(79, 151, 166));
    draw_circle(px - 24, py - 14, 80, false);
    draw_set_colour(make_colour_rgb(35, 73, 110));
    draw_circle(px + 25, py + 30, 62, false);
    draw_set_colour(COL_CYAN);
    draw_line_width(770, 363, 824, 342, 3);
    draw_line_width(824, 342, 884, 330, 3);
    draw_set_colour(COL_ACCENT);
    draw_triangle(754, 346, 789, 330, 775, 370, false);
    draw_set_colour(COL_TEXT);
    draw_circle(770, 348, 5, false);

    ui_card(580, 554, 762, 602, COL_SURFACE_2, false);
    ui_card(776, 554, 957, 602, COL_SURFACE_2, false);
    ui_card(971, 554, 1179, 602, COL_SURFACE_2, false);
    ui_text(671, 564, "03  MOVIMENTOS", 1.0, COL_TEXT, fa_center);
    ui_text(866, 564, "06  DESAFIOS", 1.0, COL_TEXT, fa_center);
    ui_text(1075, 564, "CADERNO", 1.0, COL_TEXT, fa_center);
}

function draw_menu_help() {
    ui_text(72, 126, "COMO JOGAR", 2.6, COL_TEXT, fa_left);
    ui_text(74, 197, "Uma experiência em quatro passos.", 1.3, COL_MUTED, fa_left);

    var titles = ["01   LEIA O DESAFIO", "02   AJUSTE A GRANDEZA",
                  "03   TESTE SUA HIPÓTESE", "04   ANALISE O RESULTADO"];
    var desc = [
        "Clique nos dados do desafio para levá-los ao Caderno Investigativo.",
        "Arraste os cartões, faça anotações e organize suas hipóteses.",
        "Use a régua ou as setas e clique em TESTAR para observar o movimento.",
        "Analise o resultado e revise seus cálculos. Você tem três tentativas."
    ];
    for (var i = 0; i < 4; i++) {
        var xx = 73 + (i mod 2) * 574;
        var yy = 245 + (i div 2) * 148;
        ui_card(xx, yy, xx + 540, yy + 129, COL_SURFACE, true);
        ui_text(xx + 22, yy + 21, titles[i], 1.3, COL_ACCENT, fa_left);
        ui_wrap(xx + 22, yy + 62, desc[i], 1.13, COL_TEXT, 490);
    }
    ui_button(73, 582, 352, 642, "VOLTAR AO MENU", menu_focus == 0, true);
    ui_text(415, 604, "C: abrir caderno  ·  ESC: pausar  ·  SHIFT: acelerar", 1.06, COL_MUTED, fa_left);
}

function draw_menu_about() {
    ui_text(73, 131, "SOBRE O JOGO", 2.4, COL_TEXT, fa_left);
    ui_text(74, 199, "Aprender Física é investigar, não apenas decorar fórmulas.", 1.28, COL_CYAN, fa_left);
    ui_card(73, 257, 1206, 549, COL_SURFACE, true);
    ui_text(101, 293, "UM LABORATÓRIO PARA EXPLORAR", 1.42, COL_ACCENT, fa_left);
    ui_wrap(101, 344,
        "Trajetória é um laboratório de Física com seis desafios de movimento. "
        + "Em cada etapa, você altera uma grandeza, testa sua hipótese "
        + "e compara a previsão com a simulação. "
        + "O importante não é apenas acertar: é compreender o que aconteceu.",
        1.33, COL_TEXT, 1046);
    ui_button(73, 582, 352, 642, "VOLTAR AO MENU", menu_focus == 0, true);
}

function draw_menu_confirm() {
    ui_card(295, 184, 986, 567, COL_SURFACE, true);
    var restart = menu_confirm == "restart";
    ui_text(330, 223, restart ? "COMEÇAR NOVAMENTE?" : "DESEJA SAIR?",
            2.0, COL_TEXT, fa_left);
    ui_wrap(332, 300,
        restart
        ? "Uma nova expedição cria seis desafios e zera a pontuação da rodada atual."
        : "O jogo será fechado. A expedição e o caderno ficam salvos neste computador.",
        1.35, COL_MUTED, 605);
    ui_button(332, 448, 625, 516,
              restart ? "SIM, RECOMEÇAR" : "SIM, SAIR", menu_focus == 0, false);
    ui_button(648, 448, 951, 516, "CANCELAR", menu_focus == 1, true);
    ui_text(332, 533, "ESC cancela esta ação.", 1.0, COL_MUTED, fa_left);
}

function draw_menu() {
    draw_menu_background();
    switch (menu_view) {
        case "home": draw_menu_home(); break;
        case "help": draw_menu_help(); break;
        case "about": draw_menu_about(); break;
        case "confirm": draw_menu_confirm(); break;
    }
}


// CADERNO INVESTIGATIVO: modelo de evidências e manipulação de cartões.
// O dado numérico vem do objeto da fase, nunca de interpretar a frase da UI.
function notebook_sources(_phase) {
    var n = levels[_phase];
    var a = [];
    if (n.type == 0) {
        array_push(a, {label:"Velocidade inicial", text:"v0 = " + string(n.v0) + " m/s", kind:"data"});
        array_push(a, {label:"Alvo", text:"R = " + string(n.dist) + " m", kind:"data"});
        array_push(a, {label:"Gravidade", text:"g = 9,8 m/s²", kind:"data"});
        array_push(a, {label:"Hipótese", text:"Sem resistência do ar", kind:"data"});
        array_push(a, {label:"Incógnita", text:"Ângulo = ?", kind:"question"});
    } else if (n.type == 1) {
        array_push(a, {label:"Altura", text:"h = " + string(n.H) + " m", kind:"data"});
        array_push(a, {label:"Alvo", text:"d = " + string(n.dist) + " m", kind:"data"});
        array_push(a, {label:"Gravidade", text:"g = 9,8 m/s²", kind:"data"});
        array_push(a, {label:"Hipótese", text:"Sem resistência do ar", kind:"data"});
        array_push(a, {label:"Incógnita", text:"vx = ?", kind:"question"});
    } else {
        array_push(a, {label:"Velocidade inicial", text:"v0 = " + string(n.v0) + " m/s", kind:"data"});
        array_push(a, {label:"Alvo", text:"d = " + string(n.dist) + " m", kind:"data"});
        array_push(a, {label:"Velocidade final", text:"v = 0 m/s", kind:"data"});
        array_push(a, {label:"Hipótese", text:"Frenagem constante", kind:"data"});
        array_push(a, {label:"Incógnita", text:"a = ?", kind:"question"});
    }
    return a;
}
function notebook_cards() { return notebook_pages[notebook_page].cards; }
function notebook_clamp_card(_c, _x, _y) {
    _c.x = clamp(_x, 349, 1230 - _c.w);
    _c.y = clamp(_y, 211, 612 - _c.h);
}
function notebook_add_card(_kind, _text, _label) {
    var p = notebook_pages[notebook_page];
    var n = array_length(p.cards);
    if (n >= 40) return;
    var c = {id:p.next_id, kind:_kind, text:_text, label:_label,
             w:_kind == "note" ? 295 : 225,
             h:_kind == "note" ? 138 : 83, x:350, y:220};
    p.next_id += 1;
    notebook_clamp_card(c, 354 + (n mod 3) * 275, 230 + (floor(n / 3) mod 4) * 95);
    array_push(p.cards, c);
    notebook_selected = array_length(p.cards) - 1;
    notebook_save();
}
function notebook_add_evidence(_idx) {
    var sources = notebook_sources(notebook_page);
    if (_idx < 0 || _idx >= array_length(sources)) return;
    var src = sources[_idx];
    notebook_add_card(src.kind, src.text, src.label);
}
function notebook_new_note() {
    if (array_length(notebook_cards()) >= 40) return;
    notebook_add_card("note", "", "Anotação");
    if (notebook_selected >= 0) notebook_begin_edit();
}
function notebook_begin_edit() {
    var a = notebook_cards();
    if (notebook_selected < 0 || notebook_selected >= array_length(a)) return;
    if (a[notebook_selected].kind != "note") return;
    notebook_editing = true;
    notebook_edit_original = a[notebook_selected].text;
    notebook_edit_buffer = notebook_edit_original;
    keyboard_string = notebook_edit_original;
}
function notebook_finish_edit(_confirm) {
    if (!notebook_editing) return;
    var a = notebook_cards();
    if (notebook_selected >= 0 && notebook_selected < array_length(a)) {
        a[notebook_selected].text = _confirm
            ? string_copy(notebook_edit_buffer, 1, 400) : notebook_edit_original;
    }
    keyboard_string = "";
    notebook_editing = false;
    notebook_save();
}
function notebook_duplicate() {
    var a = notebook_cards();
    if (array_length(a) >= 40) return;
    if (notebook_selected < 0 || notebook_selected >= array_length(a)) return;
    var c = a[notebook_selected];
    notebook_add_card(c.kind, c.text, c.label);
    var duplicate = notebook_cards()[notebook_selected];
    notebook_clamp_card(duplicate, c.x + 28, c.y + 24);
    notebook_save();
}
function notebook_delete() {
    var a = notebook_cards();
    if (notebook_selected < 0 || notebook_selected >= array_length(a)) return;
    array_delete(a, notebook_selected, 1);
    notebook_selected = -1;
    notebook_dragging = false;
    notebook_save();
}
function notebook_open_view(_page) {
    if (array_length(notebook_pages) != TOTAL_LEVELS) return;
    notebook_page = clamp(_page, 0, level);
    notebook_open = true;
    notebook_editing = false;
    notebook_selected = -1;
    notebook_dragging = false;
}
function notebook_close() {
    if (!notebook_open) return;
    if (notebook_editing) notebook_finish_edit(true);
    notebook_open = false;
    notebook_dragging = false;
    notebook_selected = -1;
    notebook_save();
}
function notebook_switch_page(_delta) {
    if (notebook_editing) notebook_finish_edit(true);
    notebook_page = clamp(notebook_page + _delta, 0, level);
    notebook_selected = -1;
    notebook_dragging = false;
    notebook_save();
}


// Persistência local da EXPEDIÇÃO inteira (parâmetros + páginas).
// Não sobrepõe as anotações com números de uma nova partida.
function notebook_save() {
    if (!session_active || array_length(notebook_pages) != TOTAL_LEVELS) return;
    var saved_state = state == "menu" ? resume_state : state;
    var data = {
        version:2, active:true, levels:levels, level:level,
        pontos:pontos, tries:tries, param:param, sim:sim,
        trail:trail, old_trails:old_trails, solved:solved,
        resolved:resolved, level_pts:level_pts, msg:msg,
        play_state:saved_state, pages:notebook_pages, notebook_page:notebook_page
    };
    // buffer_string mantém UTF-8 (acentos e símbolos de Física) no salvamento.
    var buff = -1;
    try {
        var json = json_stringify(data);
        buff = buffer_create(string_byte_length(json) + 1, buffer_grow, 1);
        buffer_write(buff, buffer_string, json);
        buffer_save(buff, notebook_save_filename);
        buffer_delete(buff);
        notebook_last_save_ok = true;
        notebook_autosave_tick = 0;
    } catch (_error) {
        if (buff >= 0) buffer_delete(buff);
        notebook_last_save_ok = false;
        show_debug_message("Trajetória: falha ao salvar o Caderno Investigativo.");
    }
}
function notebook_restore() {
    if (!file_exists(notebook_save_filename)) return;
    var buff = -1;
    try {
        buff = buffer_load(notebook_save_filename);
        if (buff < 0) return;
        if (buffer_get_size(buff) > 1000000) {
            buffer_delete(buff);
            return;
        }
        buffer_seek(buff, buffer_seek_start, 0);
        var raw = buffer_read(buff, buffer_string);
        buffer_delete(buff);
        buff = -1;
        var data = json_parse(raw);

        if (!is_struct(data)) return;
        if (!variable_struct_exists(data,"version") || data.version != 2) return;
        if (!variable_struct_exists(data,"active") || !data.active) return;
        if (!variable_struct_exists(data,"levels") || !is_array(data.levels)
            || array_length(data.levels) != TOTAL_LEVELS) return;
        if (!variable_struct_exists(data,"pages") || !is_array(data.pages)
            || array_length(data.pages) != TOTAL_LEVELS) return;
        if (!variable_struct_exists(data,"level") || !is_real(data.level)) return;
        if (!variable_struct_exists(data,"sim") || !is_struct(data.sim)) return;
        if (!variable_struct_exists(data,"play_state")) return;
        if (!variable_struct_exists(data,"param") || !is_real(data.param)) return;

        // Validar cada etapa e cada cartão ANTES de restaurar.
        var validated_pages = [];
        for (var i = 0; i < TOTAL_LEVELS; i++) {
            var l = data.levels[i];
            var page = data.pages[i];
            if (!is_struct(l) || !variable_struct_exists(l,"type")
                || !variable_struct_exists(l,"objective")
                || !variable_struct_exists(l,"data4")
                || !variable_struct_exists(l,"dist")
                || !variable_struct_exists(l,"pmin")
                || !variable_struct_exists(l,"pmax")
                || !variable_struct_exists(l,"pstart")
                || !variable_struct_exists(l,"ppm")
                || !is_struct(page)
                || !variable_struct_exists(page,"cards")
                || !is_array(page.cards)) return;
            if (array_length(page.cards) > 40) return;
            var validated_cards = [];
            for (var ci = 0; ci < array_length(page.cards); ci++) {
                var c = page.cards[ci];
                if (!is_struct(c) || !variable_struct_exists(c,"kind")
                    || !variable_struct_exists(c,"text")
                    || !variable_struct_exists(c,"x")
                    || !variable_struct_exists(c,"y")) continue;
                if (c.kind != "data" && c.kind != "question" && c.kind != "note") continue;
                if (!is_string(c.text) || !is_real(c.x) || !is_real(c.y)) continue;
                var safe = {
                    id:ci + 1, kind:c.kind,
                    text:string_copy(c.text,1,400),
                    label:variable_struct_exists(c,"label") && is_string(c.label)
                        ? string_copy(c.label,1,50) : "",
                    x:350, y:211,
                    w:c.kind == "note" ? 295 : 225,
                    h:c.kind == "note" ? 138 : 83
                };
                notebook_clamp_card(safe,c.x,c.y);
                array_push(validated_cards,safe);
            }
            array_push(validated_pages,{cards:validated_cards,
                                        next_id:array_length(validated_cards)+1});
        }

        // Restaurar o mesmo conjunto de questões, nunca sortear novamente.
        levels = data.levels;
        level = clamp(floor(data.level),0,TOTAL_LEVELS-1);
        lv = levels[level];
        notebook_pages = validated_pages;
        pontos = variable_struct_exists(data,"pontos") && is_real(data.pontos)
            ? clamp(data.pontos,0,600) : 0;
        tries = variable_struct_exists(data,"tries") && is_real(data.tries)
            ? clamp(floor(data.tries),0,MAX_TRIES) : 0;
        param = clamp(data.param,lv.pmin,lv.pmax);
        sim = data.sim;
        if (!variable_struct_exists(sim,"p") || !variable_struct_exists(sim,"t")
            || !variable_struct_exists(sim,"t_end") || !variable_struct_exists(sim,"rate")
            || !variable_struct_exists(sim,"x_end") || !variable_struct_exists(sim,"miss")
            || !variable_struct_exists(sim,"explain")) {
            sim = {t:0,t_end:1,rate:1,p:param,x_end:0,miss:0,explain:""};
            resume_state = "aim";
        } else resume_state = data.play_state;
        if (resume_state != "aim" && resume_state != "run"
            && resume_state != "result" && resume_state != "end") resume_state = "aim";
        trail = variable_struct_exists(data,"trail") && is_array(data.trail)
            ? data.trail : [];
        old_trails = variable_struct_exists(data,"old_trails") && is_array(data.old_trails)
            ? data.old_trails : [];
        solved = variable_struct_exists(data,"solved") && is_bool(data.solved)
            ? data.solved : false;
        resolved = variable_struct_exists(data,"resolved") && is_bool(data.resolved)
            ? data.resolved : false;
        msg = variable_struct_exists(data,"msg") && is_string(data.msg) ? data.msg : "";
        level_pts = variable_struct_exists(data,"level_pts") && is_real(data.level_pts)
            ? data.level_pts : 0;
        notebook_page = variable_struct_exists(data,"notebook_page")
                && is_real(data.notebook_page)
            ? clamp(floor(data.notebook_page),0,level) : level;

        state = "menu";
        menu_view = "home";
        session_active = true;
        paused = false;
        notebook_open = false;
        notebook_editing = false;
        notebook_selected = -1;
        notebook_dragging = false;
        notebook_last_save_ok = true;
    } catch (_error) {
        if (buff >= 0) buffer_delete(buff);
        notebook_last_save_ok = false;
        show_debug_message("Trajetória: arquivo de caderno inválido ou incompleto.");
    }
}


// INTERAÇÃO - todas as ações do caderno são tratadas antes das teclas do jogo.
function notebook_input() {
    var clicked = mouse_clicked;
    var released = mouse_check_button_released(mb_left);

    // Editor modal: o teclado não dispara atalhos de jogo enquanto digita.
    if (notebook_editing) {
        var cards_edit = notebook_cards();
        if (notebook_selected < 0 || notebook_selected >= array_length(cards_edit)) {
            notebook_editing = false;
            keyboard_string = "";
            return;
        }
        notebook_edit_buffer = string_copy(keyboard_string, 1, 400);
        cards_edit[notebook_selected].text = notebook_edit_buffer;
        if (keyboard_check_pressed(vk_escape)
            || (clicked && hit(986, 540, 1105, 594))) {
            notebook_finish_edit(false);
            return;
        }
        if (clicked && hit(414, 540, 581, 594)) {
            keyboard_string = string_copy(notebook_edit_buffer + "\n", 1, 400);
            return;
        }
        if ((keyboard_check_pressed(vk_enter) && !keyboard_check(vk_shift))
            || (clicked && hit(1115, 540, 1231, 594))) {
            notebook_finish_edit(true);
            return;
        }
        if (keyboard_check_pressed(vk_enter) && keyboard_check(vk_shift)) {
            keyboard_string = string_copy(notebook_edit_buffer + "\n", 1, 400);
        }
        return;
    }

    if (keyboard_check_pressed(vk_escape) || keyboard_check_pressed(ord("C"))
        || (clicked && hit(1082, 27, 1238, 76))) {
        notebook_close();
        return;
    }

    if (clicked && hit(568, 28, 620, 76)) {
        notebook_switch_page(-1);
        return;
    }
    if (clicked && hit(755, 28, 807, 76)) {
        notebook_switch_page(1);
        return;
    }
    if (clicked && hit(345, 110, 500, 164)
        || keyboard_check_pressed(ord("N"))) {
        notebook_new_note();
        return;
    }
    if (clicked && hit(511, 110, 650, 164)
        || keyboard_check_pressed(ord("D"))) {
        notebook_duplicate();
        return;
    }
    if (clicked && hit(662, 110, 798, 164)
        || keyboard_check_pressed(ord("E"))) {
        notebook_begin_edit();
        return;
    }
    if (clicked && hit(809, 110, 946, 164)
        || keyboard_check_pressed(vk_delete)) {
        notebook_delete();
        return;
    }

    if (clicked) {
        // Evidências ficam na lateral e podem ser adicionadas várias vezes.
        for (var e = 0; e < 5; e++) {
            var ry = 190 + e * 77;
            if (hit(39, ry, 295, ry + 66)) {
                notebook_add_evidence(e);
                return;
            }
        }
    }

    var cards = notebook_cards();
    if (clicked) {
        notebook_selected = -1;
        notebook_dragging = false;
        for (var i = array_length(cards) - 1; i >= 0; i--) {
            var card = cards[i];
            if (hit(card.x,card.y,card.x + card.w,card.y + card.h)) {
                notebook_drag_dx = mouse_gui_x - card.x;
                notebook_drag_dy = mouse_gui_y - card.y;
                // Elevar o cartão selecionado acima dos demais.
                array_delete(cards,i,1);
                array_push(cards,card);
                notebook_selected = array_length(cards) - 1;
                notebook_dragging = true;
                break;
            }
        }
    }
    if (notebook_dragging) {
        if (mouse_check_button(mb_left) && notebook_selected >= 0) {
            var selected = cards[notebook_selected];
            notebook_clamp_card(selected,
                mouse_gui_x - notebook_drag_dx, mouse_gui_y - notebook_drag_dy);
        }
        if (released || !mouse_check_button(mb_left)) {
            notebook_dragging = false;
            notebook_save();
        }
        return;
    }

    // Alternativas de teclado para selecionar/mover cartões.
    if (keyboard_check_pressed(vk_tab) && array_length(cards) > 0) {
        notebook_selected = (notebook_selected + 1) mod array_length(cards);
    }
    if (notebook_selected >= 0 && notebook_selected < array_length(cards)) {
        var c = cards[notebook_selected];
        var dx = 0;
        var dy = 0;
        if (keyboard_check_pressed(vk_left)) dx = -12;
        if (keyboard_check_pressed(vk_right)) dx = 12;
        if (keyboard_check_pressed(vk_up)) dy = -12;
        if (keyboard_check_pressed(vk_down)) dy = 12;
        if (dx != 0 || dy != 0) {
            notebook_clamp_card(c,c.x + dx,c.y + dy);
            notebook_save();
        }
    }
}


// APRESENTAÇÃO - o caderno é uma camada GUI, sem criar novos objetos .yy.
function notebook_button(_x1,_y1,_x2,_y2,_caption,_selected) {
    var hover = input_mode == "mouse" && hit(_x1,_y1,_x2,_y2);
    ui_card(_x1,_y1,_x2,_y2,_selected ? COL_ACCENT :
           (hover ? COL_SURFACE_2 : COL_SURFACE),true);
    var col = _selected ? COL_BG : COL_TEXT;
    ui_text((_x1 + _x2) * 0.5,_y1 + 12,_caption,0.99,col,fa_center);
}
function notebook_draw_card(_card,_selected) {
    var color_accent = _card.kind == "note" ? COL_CYAN :
                       (_card.kind == "question" ? COL_BAD : COL_ACCENT);
    ui_card(_card.x,_card.y,_card.x + _card.w,_card.y + _card.h,
            _selected ? COL_SURFACE_2 : COL_SURFACE,true);
    draw_set_colour(color_accent);
    draw_roundrect(_card.x + 9,_card.y + 11,
                   _card.x + 15,_card.y + _card.h - 11,false);
    ui_text(_card.x + 28,_card.y + 13,
            _card.kind == "note" ? "MINHA ANOTAÇÃO" : _card.label,
            0.93,color_accent,fa_left);
    var text_preview = _card.text;
    if (text_preview == "") text_preview = "Selecione EDITAR para escrever...";
    text_preview = string_replace_all(text_preview,"\n"," ");
    var preview_limit = _card.kind == "note" ? 84 : 42;
    if (string_length(text_preview) > preview_limit) {
        text_preview = string_copy(text_preview,1,preview_limit - 3) + "...";
    }
    ui_wrap(_card.x + 28,_card.y + 39,text_preview,0.99,COL_TEXT,_card.w - 47);
    if (_selected) {
        draw_set_colour(COL_CYAN);
        draw_roundrect(_card.x + 3,_card.y + 3,
                       _card.x + _card.w - 3,_card.y + _card.h - 3,true);
    }
}
function notebook_draw_editor() {
    draw_set_alpha(0.84);
    draw_set_colour(COL_BG);
    draw_rectangle(0,0,SW,SH,false);
    draw_set_alpha(1);
    ui_card(333,174,1246,621,COL_SURFACE,true);
    ui_text(364,197,"EDITAR ANOTAÇÃO",1.6,COL_ACCENT,fa_left);
    ui_text(364,248,"Escreva hipóteses, contas ou observações do experimento.",
            1.05,COL_MUTED,fa_left);
    ui_card(360,284,1223,517,COL_SURFACE_2,true);
    var display_text = string_copy(notebook_edit_buffer,1,260);
    if (string_length(notebook_edit_buffer) > 260) display_text += "...";
    if (display_text == "") display_text = "Digite sua anotação...";
    ui_wrap(376,302,display_text,1.06,COL_TEXT,821);
    ui_text(364,602,"ENTER: salvar   ·   SHIFT+ENTER: nova linha   ·   ESC: cancelar",
            0.89,COL_MUTED,fa_left);
    notebook_button(414,540,581,594,"NOVA LINHA",false);
    notebook_button(986,540,1105,594,"CANCELAR",false);
    notebook_button(1115,540,1231,594,"SALVAR",true);
}
function notebook_draw() {
    draw_set_alpha(0.94);
    draw_set_colour(COL_BG);
    draw_rectangle(0,0,SW,SH,false);
    draw_set_alpha(1);
    ui_card(12,12,1268,709,COL_SURFACE,true);
    ui_text(33,23,"CADERNO DE INVESTIGAÇÃO",1.72,COL_TEXT,fa_left);
    ui_text(34,62,"Organize evidências e teste suas hipóteses.",0.99,COL_MUTED,fa_left);

    notebook_button(568,28,620,76,"<",false);
    notebook_button(755,28,807,76,">",false);
    ui_text(687,41,"FASE " + string(notebook_page + 1) + "/" + string(TOTAL_LEVELS),
            1.03,COL_ACCENT,fa_center);
    notebook_button(1082,27,1238,76,"FECHAR [C]",true);

    ui_card(25,102,314,634,COL_SURFACE_2,true);
    ui_text(40,122,"DADOS DISPONÍVEIS",1.16,COL_TEXT,fa_left);
    ui_wrap(41,154,"Clique para levar ao caderno.",0.89,COL_MUTED,260);
    var evidence = notebook_sources(notebook_page);
    for (var e = 0; e < array_length(evidence); e++) {
        var y0 = 190 + e * 77;
        var hover = input_mode == "mouse" && hit(39,y0,295,y0 + 66);
        ui_card(39,y0,295,y0 + 66,
                hover ? COL_SURFACE : COL_SURFACE_2,true);
        ui_text(52,y0 + 7,evidence[e].label,0.87,COL_MUTED,fa_left);
        ui_text(52,y0 + 34,evidence[e].text,1.04,COL_TEXT,fa_left);
        ui_text(279,y0 + 20,"+",1.35,COL_CYAN,fa_right);
    }

    ui_card(328,102,1255,635,COL_SURFACE_2,true);
    notebook_button(345,110,500,164,"NOVA NOTA",true);
    notebook_button(511,110,650,164,"DUPLICAR",false);
    notebook_button(662,110,798,164,"EDITAR",false);
    notebook_button(809,110,946,164,"EXCLUIR",false);
    ui_text(1233,120,"Cartões: " + string(array_length(notebook_cards())) + "/40",
            0.87,COL_MUTED,fa_right);

    // Superfície de investigação: cartões em posições livres e sobrepostos.
    ui_card(339,180,1242,619,COL_BG,false);
    var cards = notebook_cards();
    for (var ci = 0; ci < array_length(cards); ci++) {
        notebook_draw_card(cards[ci],ci == notebook_selected);
    }
    if (array_length(cards) == 0) {
        ui_text(791,327,"COMECE SUA INVESTIGAÇÃO",1.44,COL_MUTED,fa_center);
        ui_wrap(548,382,
            "Clique em um dos dados à esquerda, crie uma anotação "
            + "e arraste os cartões para organizar seu raciocínio.",
            1.08,COL_MUTED,528);
    }

    ui_text(32,659,"ARRASTE: ORGANIZAR  ·  TAB: SELECIONAR  ·  SETAS: MOVER",
            0.91,COL_MUTED,fa_left);
    ui_text(32,684,"N: NOVA NOTA  ·  E: EDITAR  ·  D: DUPLICAR  ·  DELETE: EXCLUIR",
            0.87,COL_MUTED,fa_left);
    ui_text(1245,669,
            notebook_last_save_ok ? "Salvo no computador" : "Falha ao salvar",
            0.90,notebook_last_save_ok ? COL_OK : COL_BAD,fa_right);

    if (notebook_editing) notebook_draw_editor();
}

// Restaurar APÓS inicializar as funções e o controlador.
notebook_restore();
