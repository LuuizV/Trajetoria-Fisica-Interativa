/// @description Navegacao minima entre menu e tela de confirmacao
var clique = mouse_check_button_pressed(mb_left);
var mx = device_mouse_x_to_gui(0);
var my = device_mouse_y_to_gui(0);

if (estado_tela == 0) {
    if (keyboard_check_pressed(vk_enter)
        || (clique && mx >= 470 && mx <= 810 && my >= 390 && my <= 468)) {
        estado_tela = 1;
    }
} else {
    if (keyboard_check_pressed(vk_escape)
        || (clique && mx >= 470 && mx <= 810 && my >= 520 && my <= 598)) {
        estado_tela = 0;
    }
}
