/// @description Tela simples de validacao - sem helpers locais nem assets
draw_set_alpha(1);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

draw_set_color(make_color_rgb(13, 19, 38));
draw_rectangle(0, 0, 1280, 720, false);

draw_set_color(make_color_rgb(28, 39, 68));
draw_rectangle(180, 105, 1100, 645, false);

if (estado_tela == 0) {
    draw_set_color(make_color_rgb(255, 203, 86));
    draw_text_transformed(640, 218, "TRAJETORIA", 3, 3, 0);

    draw_set_color(c_white);
    draw_text_transformed(640, 296, "Laboratorio Interativo de Fisica", 1.7, 1.7, 0);

    draw_set_color(make_color_rgb(168, 187, 218));
    draw_text_transformed(640, 340, "Marco 0 - base tecnica do projeto", 1.15, 1.15, 0);

    draw_set_color(make_color_rgb(255, 203, 86));
    draw_rectangle(470, 390, 810, 468, false);
    draw_set_color(make_color_rgb(13, 19, 38));
    draw_text_transformed(640, 429, "INICIAR", 1.8, 1.8, 0);

    draw_set_color(make_color_rgb(168, 187, 218));
    draw_text(640, 556, "Clique em INICIAR ou pressione ENTER");
} else {
    draw_set_color(make_color_rgb(96, 220, 170));
    draw_text_transformed(640, 210, "ESTRUTURA PRONTA", 2.5, 2.5, 0);

    draw_set_color(c_white);
    draw_text_transformed(640, 291, "O controle de tela esta funcionando.", 1.45, 1.45, 0);

    draw_set_color(make_color_rgb(168, 187, 218));
    draw_text_transformed(640, 359, "Na v0.1.0 entra a primeira missao: Rota de colisao.", 1.15, 1.15, 0);
    draw_text(640, 404, "Ainda nao ha simulacao fisica nesta versao.");

    draw_set_color(make_color_rgb(96, 220, 170));
    draw_rectangle(470, 520, 810, 598, false);
    draw_set_color(make_color_rgb(13, 19, 38));
    draw_text_transformed(640, 559, "VOLTAR AO MENU", 1.5, 1.5, 0);

    draw_set_color(make_color_rgb(168, 187, 218));
    draw_text(640, 627, "Ou pressione ESC");
}

draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_alpha(1);
