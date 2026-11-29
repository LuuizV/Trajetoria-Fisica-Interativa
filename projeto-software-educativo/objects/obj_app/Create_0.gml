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

atualizar_gui_responsiva();
G = 9.8;
GROUND_Y = 550; // referência de fallback; obj_solo na sala define a altura
ORIGIN_X = 100;
BALL_R = 8;
// Coordenadas da boca no PNG do cano, relativas à origem (57,64).
// Mesma transformação é usada no desenho e no lançamento físico.
CANNON_MUZZLE_DX = 57;
CANNON_MUZZLE_DY = -30;
CANNON_ART_ANGLE = 27.7585;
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

// Pivô do canhão na sala: a base está apoiada no nível físico do solo.
// As instâncias são configuráveis pelo Room Editor e os sprites pelo Sprite Editor.
function cannon_pivot() {
    var p = {x: ORIGIN_X, y: GROUND_Y - 67, sx: 1, sy: 1};
    if (instance_exists(obj_canhao)) {
        var cannon = instance_find(obj_canhao, 0);
        p.x = cannon.x;
        p.sx = cannon.image_xscale;
        p.sy = cannon.image_yscale;
        if (cannon.sprite_index >= 0) {
            p.y = GROUND_Y - (sprite_get_height(cannon.sprite_index)
                 - sprite_get_yoffset(cannon.sprite_index)) * p.sy;
        }
    }
    return p;
}

// A rotação visual e o ponto de disparo usam o MESMO pivô e a MESMA arte.
// A boca é medida dentro do sprite, não inferida da base ou de um ângulo fixo.
function cannon_muzzle(_angle) {
    var pivot = cannon_pivot();
    var rotation = _angle - CANNON_ART_ANGLE;
    var dx = CANNON_MUZZLE_DX * pivot.sx;
    var dy = CANNON_MUZZLE_DY * pivot.sy;
    return {
        x: pivot.x + dx * dcos(rotation) + dy * dsin(rotation),
        y: pivot.y - dx * dsin(rotation) + dy * dcos(rotation)
    };
}

function cannon_flight_time(_angle, _v0, _ppm) {
    var muzzle = cannon_muzzle(_angle);
    var h = max(0, (GROUND_Y - BALL_R - muzzle.y) / _ppm);
    var vy = _v0 * dsin(_angle);
    return (vy + sqrt(vy * vy + 2 * G * h)) / G;
}

function cannon_range(_angle, _v0, _ppm) {
    var muzzle = cannon_muzzle(_angle);
    var t = cannon_flight_time(_angle, _v0, _ppm);
    return (muzzle.x - ORIGIN_X) / _ppm + _v0 * dcos(_angle) * t;
}

// O gerador e os 3 modelos abaixo são adaptação direta do jogo enviado.
function make_level(_type) {
    var L = {type: _type, tol: 2, ppm: 11};
    switch (_type) {
        case 0: {
            var v0 = choose(20, 22, 25, 28, 30);
            var angle = irandom_range(20, 70);
            L.title = "Lançamento oblíquo";
            L.v0 = v0;
            L.solution = angle;
            // O alvo considera a altura verdadeira de saída da boca do canhão.
            L.dist = round(cannon_range(angle, v0, L.ppm));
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
            L.data2 = "Gravidade: 9,8 m/s²";
            L.data3 = "Sem resistência do ar";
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
            L.data2 = "Gravidade: 9,8 m/s²";
            L.data3 = "Sem resistência do ar";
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
            L.data2 = "Distância: " + string(L.dist) + " m";
            L.data3 = "Frenagem constante";
            L.hint = "Uma desaceleração maior reduz a distância de parada. "
                + "Compare a posição final do veículo com o alvo.";
        } break;
    }
    return L;
}

function start_game() {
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

function load_level(_index) {
    hint_open = false;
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

// Dicas relacionadas ao resultado, sem revelar o valor da incógnita.
function dica_contextual() {
    if (tries == 0 || solved) return lv.hint;
    if (lv.type == 0) {
        return "No lançamento oblíquo, o alcance depende de sen(2 × ângulo). "
             + "Aumentar o ângulo nem sempre aumenta a distância. Compare a trajetória.";
    }
    if (lv.type == 1) {
        if (sim.miss < 0) return "A bola caiu antes do alvo: tente uma velocidade horizontal maior.";
        return "A bola ultrapassou o alvo: tente uma velocidade horizontal menor.";
    }
    if (sim.miss < 0) return "O veículo parou antes do alvo: reduza a desaceleração.";
    return "O veículo passou do alvo: aumente a desaceleração.";
}

// Posição e velocidade analíticas; não dependem de sprites nem da UI.
function state_at(_t) {
    var s = {x: 0, y: 0, vx: 0, vy: 0};
    switch (lv.type) {
        case 0: {
            var vx0 = lv.v0 * dcos(sim.p);
            var vy0 = lv.v0 * dsin(sim.p);
            var muzzle = cannon_muzzle(sim.p);
            var muzzle_x = (muzzle.x - ORIGIN_X) / lv.ppm;
            var muzzle_h = max(0, (GROUND_Y - BALL_R - muzzle.y) / lv.ppm);
            s.x = muzzle_x + vx0 * _t;
            s.y = max(0, muzzle_h + vy0 * _t - 0.5 * G * _t * _t);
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
    hint_open = false;
    tries += 1;
    if (array_length(trail) > 0) array_push(old_trails, trail);
    trail = [];
    sim.p = param;
    sim.t = 0;
    switch (lv.type) {
        case 0: {
            sim.t_end = cannon_flight_time(param, lv.v0, lv.ppm);
            var muzzle = cannon_muzzle(param);
            // O primeiro ponto da trilha coincide com a saída do cano.
            array_push(trail, [muzzle.x, muzzle.y]);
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
            var muzzle = cannon_muzzle(lv.solution);
            var h = max(0, (GROUND_Y - BALL_R - muzzle.y) / lv.ppm);
            var x0 = (muzzle.x - ORIGIN_X) / lv.ppm;
            return "O projétil sai da boca do canhão, a " + fmt(h, 1)
                + " m de altura.\n"
                + "t = (v0·sen(a) + raiz[(v0·sen(a))² + 2·g·h]) / g.\n"
                + "Alcance = " + fmt(x0, 1) + " + v0·cos(a)·t; "
                + "ângulo de referência: " + fmt(lv.solution, 0) + "°.";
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
}

function next_after_result() {
    if (state != "result") return;
    if (resolved) {
        if (level + 1 >= TOTAL_LEVELS) {
            state = "end";
            session_active = false; // rodada concluída: menu não deve oferecer "continuar"
        }
        else load_level(level + 1);
    } else {
        sim.t = 0;
        state = "aim";
        hint_open = true; // retorno de uma tentativa errada: mostrar orientação
    }
}

// As 4 opções são alcançáveis por teclado e mouse.
function menu_label(_index) {
    if (session_active) {
        switch (_index) {
            case 0: return "CONTINUAR EXPEDIÇÃO";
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
    var chip_width = string_width(_label) * 0.86 + 27;
    ui_card(_x, _y, _x + chip_width, _y + 29, COL_SURFACE_2, false);
    ui_text(_x + 13, _y + 4, _label, 1.00, COL_MUTED, fa_left);
    return _x + chip_width + 10;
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

    var next_x = 33;
    next_x = ui_chip(next_x, 121, lv.data1);
    next_x = ui_chip(next_x, 121, lv.data2);
    ui_chip(next_x, 121, lv.data3);

    // Progresso discreto: seis marcadores não competem com a pergunta.
    for (var progress_index = 0; progress_index < TOTAL_LEVELS; progress_index++) {
        draw_set_colour(progress_index < level ? COL_OK :
                        (progress_index == level ? COL_ACCENT : COL_STROKE));
        var seg_x = 33 + progress_index * 34;
        draw_roundrect(seg_x, 161, seg_x + 26, 165, false);
    }
    ui_text(1242, 133, "ESC: PAUSAR", 0.88, COL_MUTED, fa_right);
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
    ui_text(1213, 42, "LABORATÓRIO INTERATIVO   /   v0.1.4", 0.92, COL_MUTED, fa_right);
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
    ui_text(1075, 564, "EXPLICAÇÕES", 1.0, COL_TEXT, fa_center);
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
        : "O jogo será fechado. O progresso desta rodada não é salvo em disco.",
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
