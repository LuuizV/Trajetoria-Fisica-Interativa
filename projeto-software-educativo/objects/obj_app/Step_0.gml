/// TRAJETORIA - Navegação consistente e interface redimensionável
// Sincronizar dimensões antes de consultar o mouse na camada GUI.
if (keyboard_check_pressed(vk_f11)) {
    window_set_fullscreen(!window_get_fullscreen());
    gui_ultima_largura = -1;
    gui_ultima_altura = -1;
}
atualizar_gui_responsiva();
// O solo posicionado no Room Editor define onde os objetos tocam o chão.
if (instance_exists(obj_solo)) {
    var solo_inst = instance_find(obj_solo, 0);
    GROUND_Y = solo_inst.y;
}
if (instance_exists(obj_canhao)) {
    // A instância guarda posição e escala; somente Draw GUI pinta as duas peças.
    // Evita a cópia automática sobreposta ao desenho articulado do canhão.
    var canhao_inst = instance_find(obj_canhao, 0);
    ORIGIN_X = canhao_inst.x;
    canhao_inst.visible = false;
}
mouse_gui_x = device_mouse_x_to_gui(0);
mouse_gui_y = device_mouse_y_to_gui(0);
mouse_clicked = mouse_check_button_pressed(mb_left);
mouse_moved = abs(mouse_gui_x - last_mouse_x) > 1 || abs(mouse_gui_y - last_mouse_y) > 1;
last_mouse_x = mouse_gui_x;
last_mouse_y = mouse_gui_y;
if (mouse_moved || mouse_clicked) input_mode = "mouse";

var accept = keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space);
var back = keyboard_check_pressed(vk_escape);
var tab_pressed = keyboard_check_pressed(vk_tab);
var nav_prev = keyboard_check_pressed(vk_up) || keyboard_check_pressed(vk_left)
             || (tab_pressed && keyboard_check(vk_shift));
var nav_next = keyboard_check_pressed(vk_down) || keyboard_check_pressed(vk_right)
             || (tab_pressed && !keyboard_check(vk_shift));
if (accept || back || nav_prev || nav_next) input_mode = "keyboard";

// Menu principal: opções e confirmações preservam a partida em memória.
if (state == "menu") {
    if (back) {
        if (menu_view != "home") {
            menu_view = "home";
            menu_focus = 0;
        } else if (session_active) {
            resume_game();
        } else {
            menu_confirm = "exit";
            menu_view = "confirm";
            menu_focus = 1;
        }
        exit;
    }

    if (menu_view == "home") {
        if (nav_prev) menu_focus = (menu_focus + 3) mod 4;
        if (nav_next) menu_focus = (menu_focus + 1) mod 4;
        for (var i = 0; i < 4; i++) {
            var y1 = 384 + i * 66;
            if (hit(72, y1, 493, y1 + 57) && (mouse_moved || mouse_clicked)) {
                menu_focus = i;
                if (mouse_clicked) {
                    menu_select(i);
                    exit;
                }
            }
        }
        if (accept) menu_select(menu_focus);
    } else if (menu_view == "confirm") {
        if (nav_prev || nav_next) menu_focus = 1 - menu_focus;
        if (mouse_clicked && hit(332, 448, 625, 516)) {
            confirm_menu_action();
            exit;
        }
        if (mouse_clicked && hit(648, 448, 951, 516)) {
            menu_view = "home";
            menu_focus = 0;
            exit;
        }
        if (accept) {
            if (menu_focus == 0) confirm_menu_action();
            else {
                menu_view = "home";
                menu_focus = 0;
            }
        }
    } else {
        if (mouse_clicked && hit(73, 582, 352, 642)) {
            menu_view = "home";
            menu_focus = 0;
        } else if (accept) {
            menu_view = "home";
            menu_focus = 0;
        }
    }
    exit;
}

// Ao pausar, o estado físico permanece intacto, inclusive no meio da animação.
if (paused) {
    if (pause_confirm) {
        if (back) {
            pause_confirm = false;
            exit;
        }
        if (nav_prev || nav_next) pause_focus = 1 - pause_focus;
        if (mouse_clicked && hit(372, 456, 627, 516)) {
            start_game();
            exit;
        }
        if (mouse_clicked && hit(650, 456, 900, 516)) {
            pause_confirm = false;
            pause_focus = 0;
            exit;
        }
        if (accept) {
            if (pause_focus == 0) start_game();
            else { pause_confirm = false; pause_focus = 0; }
        }
    } else {
        if (back) {
            paused = false;
            exit;
        }
        if (nav_prev) pause_focus = (pause_focus + 2) mod 3;
        if (nav_next) pause_focus = (pause_focus + 1) mod 3;

        for (var p = 0; p < 3; p++) {
            var py = 258 + p * 78;
            if (hit(410, py, 865, py + 62) && (mouse_moved || mouse_clicked)) {
                pause_focus = p;
                if (mouse_clicked) accept = true;
            }
        }
        if (accept) {
            switch (pause_focus) {
                case 0: paused = false; break;
                case 1: go_to_menu(); break;
                case 2: pause_confirm = true; pause_focus = 1; break;
            }
        }
    }
    exit;
}

// Encerrar não deve ser o comportamento de ESC durante a experiência.
if (back) {
    if (state == "end") go_to_menu();
    else {
        paused = true;
        pause_focus = 0;
    }
    exit;
}

switch (state) {
    case "aim": {
        // O botão é um sprite e uma instância reposicionável no Room Editor.
        if (keyboard_check_pressed(ord("H"))) {
            hint_open = !hint_open;
        }
        if (mouse_clicked && instance_exists(obj_dica)) {
            var dica_inst = instance_find(obj_dica, 0);
            var hint_w = sprite_get_width(dica_inst.sprite_index) * dica_inst.image_xscale;
            var hint_h = sprite_get_height(dica_inst.sprite_index) * dica_inst.image_yscale;
            if (hit(dica_inst.x, dica_inst.y,
                    dica_inst.x + hint_w, dica_inst.y + hint_h)) {
                hint_open = !hint_open;
                exit;
            }
        }
        sim.t = 0;
        var delta = 0;
        if (key_rep(vk_up)) delta = lv.coarse;
        if (key_rep(vk_down)) delta = -lv.coarse;
        if (key_rep(vk_right)) delta = lv.fine;
        if (key_rep(vk_left)) delta = -lv.fine;
        if (mouse_wheel_up()) delta = lv.fine;
        if (mouse_wheel_down()) delta = -lv.fine;
        if (delta != 0) adjust_param(delta);

        // Ajuste pelo mouse: o cursor acompanha a posição escolhida na régua.
        // Setas e roda do mouse continuam disponíveis para precisão.
        if (mouse_check_button(mb_left)
            && hit(CTRL_SLIDER_X1, CTRL_SLIDER_HIT_TOP,
                   CTRL_SLIDER_X2, CTRL_SLIDER_HIT_BOTTOM)) {
            var ratio = clamp((mouse_gui_x - CTRL_SLIDER_X1)
                        / (CTRL_SLIDER_X2 - CTRL_SLIDER_X1), 0, 1);
            var value = lv.pmin + ratio * (lv.pmax - lv.pmin);
            param = (lv.dec == 0) ? round(value) : round(value * 10) / 10;
            sim.p = param;
        }

        if (accept || (mouse_clicked && hit(CTRL_ACTION_X1, CTRL_ACTION_Y1,
                                              CTRL_ACTION_X2, CTRL_ACTION_Y2))) {
            launch();
        }
    } break;

    case "run": {
        var simulation_speed = sim.rate * (keyboard_check(vk_shift) ? 3 : 1);
        var dt = clamp(delta_time / 1000000, 0, 0.05);
        sim.t = min(sim.t + simulation_speed * dt, sim.t_end);

        if (lv.type != 2) {
            var particle = state_at(sim.t);
            array_push(trail, [to_x(particle.x), to_y(particle.y)]);
        }
        if (sim.t >= sim.t_end) finish_run();
    } break;

    case "result": {
        if (accept || (mouse_clicked && hit(RESULT_ACTION_X1, RESULT_ACTION_Y1,
                                              RESULT_ACTION_X2, RESULT_ACTION_Y2))) {
            next_after_result();
        }
    } break;

    case "end": {
        if (keyboard_check_pressed(ord("R"))
            || (mouse_clicked && hit(195, 549, 594, 615))) {
            start_game();
        } else if (accept
            || (mouse_clicked && hit(690, 549, 1090, 615))) {
            go_to_menu();
        }
    } break;
}
