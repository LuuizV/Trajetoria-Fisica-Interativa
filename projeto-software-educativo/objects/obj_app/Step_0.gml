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
// Oculta a instância histórica enquanto o recurso permanece no projeto.
with (obj_canhao) visible = false;
with (obj_solo) visible = false;
with (obj_bandeira) visible = false;
with (obj_dica) visible = false;
with (obj_carro) visible = false;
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

study_tick();
if (study_overlay != "") {
    study_handle_overlay(accept, back, nav_prev, nav_next);
    exit;
}
if (keyboard_check(vk_alt) && keyboard_check_pressed(vk_f4)) {
    study_request_exit();
    exit;
}
if (state == "menu" && menu_view == "study") {
    study_handle_dashboard(accept, back, nav_prev, nav_next);
    exit;
}

// Menu principal: opções e confirmações preservam a partida em memória.
if (state == "menu") {
    if (menu_view == "modules" || menu_view == "phases") {
        catalog_input(accept, back, nav_prev, nav_next);
        exit;
    }
    if (back) {
        if (menu_view == "confirm") {
            cancel_menu_confirmation();
        } else if (menu_view != "home") {
            menu_view = "home";
            menu_focus = 0;
        } else if (session_active) {
            resume_game();
        } else {
            study_request_exit();
        }
        exit;
    }

    if (menu_view == "home") {
        if (nav_prev) menu_focus = (menu_focus + 4) mod 5;
        if (nav_next) menu_focus = (menu_focus + 1) mod 5;
        for (var i = 0; i < 5; i++) {
            var y1 = 353 + i * 59;
            if (hit(72, y1, 493, y1 + 51) && (mouse_moved || mouse_clicked)) {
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
            cancel_menu_confirmation();
            exit;
        }
        if (accept) {
            if (menu_focus == 0) confirm_menu_action();
            else cancel_menu_confirmation();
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
            restart_session();
            exit;
        }
        if (mouse_clicked && hit(650, 456, 900, 516)) {
            pause_confirm = false;
            pause_focus = 0;
            exit;
        }
        if (accept) {
            if (pause_focus == 0) restart_session();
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

if (!paused && (state == "aim" || state == "run")) {
    if (hint_open) {
        guide_input(accept, back, nav_prev, nav_next);
        exit;
    }
    if (keyboard_check_pressed(ord("H"))
        || (mouse_clicked && hit(CTRL_GUIDE_X1, CTRL_ACTION_Y1, CTRL_GUIDE_X2, CTRL_ACTION_Y2))) {
        hint_open = true;
        hint_focus = hint_tab;
        study_hint(hint_tab);
        dragging_target = false;
        exit;
    }
}

if (back || (state != "end" && mouse_clicked && hit(PAUSE_X1, PAUSE_Y1, PAUSE_X2, PAUSE_Y2))) {
    if (state == "end") go_to_menu();
    else {
        dragging_target = false;
        paused = true;
        pause_focus = 0;
    }
    exit;
}

switch (state) {
    case "aim": {
        if (lv.easy) {
            var goal = to_x(lv.dist);
            if (mouse_clicked && hit(goal - target_visual_half_width(), GROUND_Y - 36,
                                    goal + target_visual_half_width(), GROUND_Y + 18)) {
                dragging_target = true;
            }
            if (!mouse_check_button(mb_left)) dragging_target = false;
            if (dragging_target) {
                param = clamp(round((mouse_gui_x - ORIGIN_X) / lv.ppm), lv.pmin, lv.pmax);
                lv.dist = param;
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
            if (lv.easy) lv.dist = param;
        }

        if (accept || (mouse_clicked && hit(CTRL_ACTION_X1, CTRL_ACTION_Y1,
                                              CTRL_ACTION_X2, CTRL_ACTION_Y2))) {
            launch();
        }
    } break;

    case "run": {
        var simulation_speed = sim.rate * (keyboard_check(vk_shift) ? 3 : 1);
        var dt = clamp(delta_time / 1000000, 0, 0.05);
        if (lv.type == 0 && sim.release_left > 0) {
            sim.release_left = max(0, sim.release_left - dt);
            break;
        }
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
            restart_session();
        } else if (accept
            || (mouse_clicked && hit(690, 549, 1090, 615))) {
            go_to_menu();
        }
    } break;
}
