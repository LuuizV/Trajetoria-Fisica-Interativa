/// TRAJETORIA - Cena e interface em 1280x720 logicos, ajustados a janela
draw_set_font(fonte_corpo);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_alpha(1);

// Menu: composição editorial, hierarquia visual e controles de acesso direto.
if (state == "menu") {
    draw_menu();
} else if (state == "end") {
    draw_menu_background();
    ui_card(164, 148, 1117, 637, COL_SURFACE, true);
    ui_text(205, 191, "EXPEDIÇÃO CONCLUÍDA", 2.45, COL_ACCENT, fa_left);
    ui_text(208, 271, "PONTUAÇÃO DA EXPEDIÇÃO", 1.12, COL_MUTED, fa_left);
    ui_text(206, 310, string(pontos) + " / " + string(TOTAL_LEVELS * 100),
            3.25, COL_TEXT, fa_left);

    var fraction = pontos / (TOTAL_LEVELS * 100);
    var rank = "Cada tentativa ajuda a entender os movimentos. Continue praticando!";
    if (fraction >= 0.9) rank = "Excelente! Você demonstrou grande precisão.";
    else if (fraction >= 0.6) rank = "Muito bem! Continue investigando os movimentos.";
    else if (fraction >= 0.3) rank = "Bom começo! Revise as fórmulas e experimente.";
    ui_wrap(208, 417, rank, 1.35, COL_CYAN, 815);
    ui_text(208, 480, "Você pode iniciar uma nova expedição com outros valores.", 1.2, COL_MUTED, fa_left);

    ui_button(195, 549, 594, 615, "NOVA EXPEDIÇÃO", false, true);
    ui_button(690, 549, 1090, 615, "MENU PRINCIPAL", false, false);

} else {
    draw_stage_terrain();

    // Régua em coordenadas físicas.
    var tick = 0;
    while (to_x(tick) < SW - 30) {
        var tx = to_x(tick);
        draw_set_colour(COL_TEXT);
        draw_line(tx, GROUND_Y + 37, tx, GROUND_Y + 45);
        ui_text(tx, GROUND_Y + 49, string(tick) + " m", 0.83, COL_MUTED, fa_center);
        tick += 10;
    }

    // Alvo; a margem de acerto continua sendo 2 metros.
    var goal = to_x(lv.dist);
    var goal_width = lv.tol * lv.ppm;
    draw_set_colour((state == "result" && solved) ? COL_OK : COL_ACCENT);
    if (lv.type == 2) draw_rectangle(goal - goal_width, GROUND_Y - 7, goal + goal_width, GROUND_Y, false);
    if (lv.type != 2) {
        var visual_half = target_visual_half_width();
        // O sprite é centrado no ponto de impacto; sombra e marcas assentam no gramado.
        draw_contact_shadow(goal, GROUND_Y + 3, visual_half + 3, 9);
        var target_scale = visual_half / 40;
        draw_sprite_ext(spr_alvo_chao, 0, goal, GROUND_Y,
            target_scale, target_scale, 0, c_white, 1);
        // Marcas de tolerância na superfície, integradas ao alvo (sem barra flutuante).
        draw_set_colour(COL_TEXT);
        draw_line_width(goal - goal_width, GROUND_Y + 9, goal - goal_width, GROUND_Y + 14, 2);
        draw_line_width(goal + goal_width, GROUND_Y + 9, goal + goal_width, GROUND_Y + 14, 2);
        if (lv.easy && state == "aim"
            && (dragging_target || hit(goal - visual_half, GROUND_Y - 36, goal + visual_half, GROUND_Y + 18))) {
            draw_set_colour(COL_TEXT);
            draw_ellipse(goal - visual_half - 4, GROUND_Y - 10,
                         goal + visual_half + 4, GROUND_Y + 10, true);
        }
        if (state == "result" && !solved) {
            draw_set_colour(COL_BAD);
            draw_circle(to_x(sim.x_end), GROUND_Y - BALL_R, BALL_R + 5, true);
        }
        if (state == "result" && solved) {
            var pulse = clamp((current_time - impact_at) / 500, 0, 1);
            if (pulse < 1) {
                draw_set_alpha(1 - pulse);
                draw_set_colour(COL_OK);
                draw_ellipse(goal - visual_half - 15 * pulse, GROUND_Y - 9 - 7 * pulse,
                             goal + visual_half + 15 * pulse, GROUND_Y + 9 + 7 * pulse, true);
                draw_set_alpha(1);
            }
        }
    } else if (instance_exists(obj_bandeira)) {
        // O desenho e a escala são editados no Sprite/Room Editor.
        // O alvo acompanha a distância calculada; mover a instância ajusta seu offset.
        var bandeira_visual = instance_find(obj_bandeira, 0);
        draw_contact_shadow(goal, GROUND_Y + 2, 8, 3);
        draw_sprite_ext(bandeira_visual.sprite_index, 0,
            goal + (bandeira_visual.x - 600),
            GROUND_Y + (bandeira_visual.y - 550),
            bandeira_visual.image_xscale, bandeira_visual.image_yscale,
            bandeira_visual.image_angle,
            c_white, 1);
    } else {
        draw_line_width(goal, GROUND_Y - 10, goal, GROUND_Y - 65, 3);
        draw_triangle(goal, GROUND_Y - 64, goal + 29, GROUND_Y - 54,
                      goal, GROUND_Y - 43, false);
    }
    var goal_label_height = lv.type == 2 ? 125 : (lv.type == 0 && goal < ORIGIN_X + 110 ? 98 : 40);
    draw_distance_label(goal, GROUND_Y - goal_label_height, string(lv.dist) + " m");

    if (lv.type == 0) {
        draw_slingshot(selected_angle());
        if (lv.wind != 0) draw_wind();
    } else if (lv.type == 1) {
        // Plataforma em camadas de rocha; a borda coincide com a altura física.
        var edge_y = GROUND_Y - lv.H * lv.ppm;
        draw_set_colour(make_colour_rgb(151, 89, 59));
        draw_rectangle(0, edge_y, ORIGIN_X, GROUND_Y, false);
        draw_set_colour(make_colour_rgb(178, 105, 65));
        draw_triangle(0, edge_y + 9, ORIGIN_X - 18, edge_y + 9, 0, GROUND_Y, false);
        draw_set_colour(make_colour_rgb(212, 151, 86));
        draw_rectangle(0, edge_y, ORIGIN_X, edge_y + 7, false);
        draw_set_colour(make_colour_rgb(122, 77, 58));
        draw_line_width(ORIGIN_X - 2, edge_y + 8, ORIGIN_X - 2, GROUND_Y, 3);
        draw_distance_label(ORIGIN_X / 2, edge_y + 24, "H " + string(lv.H) + " m");
    }

    if (lv.type == 2) {
        // Frenagem MRUV: carro representado diretamente pela solução analítica.
        var cs = state_at(sim.t);
        var front = to_x(cs.x);
        if (instance_exists(obj_carro)) {
            var carro_visual = instance_find(obj_carro, 0);
            draw_contact_shadow(front - 45, GROUND_Y + 3, 46, 5);
            draw_sprite_ext(carro_visual.sprite_index, 0,
                front + (carro_visual.x - 100),
                GROUND_Y + (carro_visual.y - 550),
                carro_visual.image_xscale * 1.10, carro_visual.image_yscale * 1.10,
                carro_visual.image_angle, c_white, 1);
        } else {
            draw_set_colour(COL_BAD);
            draw_roundrect(front - 48, GROUND_Y - 33, front, GROUND_Y, false);
        }
        draw_distance_label(to_x(0), GROUND_Y - 80, "v0 " + string(lv.v0) + " m/s");
    } else {
        // Trilhas anteriores e trajetória atual, permitindo comparação.
        draw_set_colour(c_white);
        for (var old = 0; old < array_length(old_trails); old++) {
            var past = old_trails[old];
            draw_set_alpha(0.18);
            for (var p = 0; p < array_length(past); p += 3) {
                draw_circle(past[p][0], past[p][1], 2, false);
            }
        }
        draw_set_alpha(0.72);
        for (var q = 0; q < array_length(trail); q += 2) {
            draw_set_colour(COL_BG);
            draw_circle(trail[q][0], trail[q][1], 3, false);
            draw_set_colour(COL_TEXT);
            draw_circle(trail[q][0], trail[q][1], 1.8, false);
        }
        draw_set_alpha(1);
        if (lv.type != 0 || (state != "aim" && !(state == "run" && sim.release_left > 0))) {
            var body = state_at(sim.t);
            var body_x = to_x(body.x);
            var body_y = to_y(body.y);
            draw_projectile(body_x, body_y);
        }
    }

    // Informações separadas em título, objetivo e dados do experimento.
    draw_mission_header();

    // Rodapé: cada ação tem área exclusiva. Os botões são desenhados por último.
    ui_card(15, HUD_FOOT_TOP, 824, 712, COL_SURFACE, false);
    ui_text(32, 641, lv.param_name, 1.08, COL_TEXT, fa_left);
    if (state == "aim") {
        ui_text(32, 678, lv.easy ? "Arraste o alvo ou use as setas" : "Arraste ou use as setas", 0.88, COL_MUTED, fa_left);
        ui_text(CTRL_SLIDER_X1, CTRL_SLIDER_LIMITS_Y,
            fmt(lv.pmin, lv.dec) + lv.unit, 0.88, COL_MUTED, fa_left);
        ui_text(CTRL_SLIDER_X2, CTRL_SLIDER_LIMITS_Y,
            fmt(lv.pmax, lv.dec) + lv.unit, 0.88, COL_MUTED, fa_right);
        var ratio = clamp((param - lv.pmin) / (lv.pmax - lv.pmin), 0, 1);
        var marker_x = CTRL_SLIDER_X1 + (CTRL_SLIDER_X2 - CTRL_SLIDER_X1) * ratio;
        draw_set_colour(COL_STROKE);
        draw_roundrect(CTRL_SLIDER_X1, CTRL_SLIDER_Y - 4, CTRL_SLIDER_X2, CTRL_SLIDER_Y + 4, false);
        draw_set_colour(COL_OK);
        draw_line_width(CTRL_SLIDER_X1, CTRL_SLIDER_Y, marker_x, CTRL_SLIDER_Y, 7);
        draw_set_colour(COL_TEXT);
        draw_circle(marker_x, CTRL_SLIDER_Y, 10, false);
        ui_text(marker_x, CTRL_SLIDER_VALUE_Y, fmt(param, lv.dec) + lv.unit, 1.02, COL_ACCENT, fa_center);
    } else {
        ui_text(32, 674, fmt(sim.p, lv.dec) + lv.unit, 1.37, COL_ACCENT, fa_left);
        ui_text(345, 651, state == "run" ? "Simulação em andamento" : "Movimento concluído", 1.15, COL_TEXT, fa_left);
        if (state == "run") {
            draw_set_colour(COL_STROKE);
            draw_roundrect(345, 685, 792, 691, false);
            draw_set_colour(COL_OK);
            draw_line_width(345, 688, 345 + 447 * clamp(sim.t / max(0.01, sim.t_end), 0, 1), 688, 6);
        }
    }
    if (state == "aim" || state == "run") {
        ui_button(CTRL_GUIDE_X1, CTRL_ACTION_Y1, CTRL_GUIDE_X2, CTRL_ACTION_Y2, "", false, false);
        draw_sprite_ext(spr_dica, 0, CTRL_GUIDE_X1 + 29, (CTRL_ACTION_Y1 + CTRL_ACTION_Y2) / 2, 0.52, 0.52, 0, c_white, 1);
        ui_text(CTRL_GUIDE_X1 + 55, CTRL_ACTION_Y1 + 10, "Dicas", 1.23, COL_TEXT, fa_left);
        ui_text(CTRL_GUIDE_X1 + 55, CTRL_ACTION_Y1 + 36, "H", 0.85, COL_MUTED, fa_left);
        if (state == "aim") {
            ui_button(CTRL_ACTION_X1, CTRL_ACTION_Y1, CTRL_ACTION_X2, CTRL_ACTION_Y2, "", false, true);
            draw_set_colour(COL_BG);
            var play_x = CTRL_ACTION_X1 + 38;
            var play_y = (CTRL_ACTION_Y1 + CTRL_ACTION_Y2) / 2;
            draw_triangle(play_x - 6, play_y - 11, play_x - 6, play_y + 11, play_x + 12, play_y, false);
            ui_text(CTRL_ACTION_X1 + 77, CTRL_ACTION_Y1 + 18, "TESTAR", 1.40, COL_BG, fa_left);
        } else {
            ui_card(CTRL_ACTION_X1, CTRL_ACTION_Y1, CTRL_ACTION_X2, CTRL_ACTION_Y2, COL_SURFACE, false);
            ui_text((CTRL_ACTION_X1 + CTRL_ACTION_X2) / 2, CTRL_ACTION_Y1 + 18, "Em movimento", 1.0, COL_MUTED, fa_center);
        }
    }

    // Resultado legível: comparação direta e orientação para a próxima ação.
    if (state == "result") {
        draw_set_alpha(0.66);
        draw_set_colour(COL_BG);
        draw_rectangle(0, HUD_TOP_BOTTOM, SW, HUD_FOOT_TOP, false);
        draw_set_alpha(1);

        ui_card(148, 167, 1132, 578, COL_SURFACE, true);
        var status = solved ? "ALVO ATINGIDO" :
                    (resolved ? "TENTATIVAS ENCERRADAS" : "AJUSTE E TENTE NOVAMENTE");
        ui_text(190, 184, status, 1.82, solved ? COL_OK : COL_ACCENT, fa_left);

        ui_card(185, 243, 480, 324, COL_SURFACE_2, false);
        ui_card(493, 243, 768, 324, COL_SURFACE_2, false);
        ui_card(780, 243, 1099, 324, COL_SURFACE_2, false);
        ui_text(192, 256, "DISTÂNCIA ALCANÇADA", 0.94, COL_MUTED, fa_left);
        ui_text(192, 285, fmt(sim.x_end, 1) + " m", 1.70, COL_TEXT, fa_left);

        ui_text(500, 256, "ALVO", 0.94, COL_MUTED, fa_left);
        ui_text(500, 285, fmt(lv.dist, 0) + " m", 1.70, COL_TEXT, fa_left);

        var diff_title = solved ? "DENTRO DA MARGEM" :
                        (sim.miss < 0 ? "FALTOU" : "ULTRAPASSOU");
        ui_text(787, 256, diff_title, 0.94, COL_MUTED, fa_left);
        ui_text(787, 285, fmt(abs(sim.miss), 1) + " m", 1.70,
                solved ? COL_OK : COL_ACCENT, fa_left);

        draw_set_colour(COL_STROKE);
        draw_line(191, 335, 1099, 335);

        if (resolved) {
            ui_text(192, 352, "ENTENDA O RESULTADO", 1.08, COL_CYAN, fa_left);
            ui_wrap(192, 379, sim.explain, 0.99, COL_TEXT, 888);
            if (current_module >= 0) {
                var earned = solved ? MAX_TRIES + 1 - tries : 0;
                for (var badge = 0; badge < 3; badge++) {
                    draw_rating_star(1020 + badge * 26, 218, badge < earned ? COL_ACCENT : COL_STROKE);
                }
            }
        } else {
            ui_text(192, 352, "PARA A PRÓXIMA TENTATIVA", 1.08, COL_CYAN, fa_left);
            ui_wrap(192, 379, attempt_feedback(), 1.08, COL_TEXT, 860);
        }
        var next_label = !resolved ? "TENTAR NOVAMENTE" :
                        (current_module >= 0 ? "VOLTAR ÀS FASES" : (level + 1 >= TOTAL_LEVELS ? "VER RESULTADO FINAL" : "PRÓXIMA FASE"));
        ui_button(RESULT_ACTION_X1, RESULT_ACTION_Y1,
                  RESULT_ACTION_X2, RESULT_ACTION_Y2,
                  next_label, false, true);
    }

    if (hint_open) draw_guide();

    // Pausa e confirmação protegem contra perda acidental da rodada.
    if (paused) {
        draw_set_alpha(0.79);
        draw_set_colour(COL_BG);
        draw_rectangle(0, 0, SW, SH, false);
        draw_set_alpha(1);

        if (pause_confirm) {
            ui_card(340, 155, 940, 554, COL_SURFACE, true);
            ui_text(375, 214, "REINICIAR PARTIDA?", 1.95, COL_TEXT, fa_left);
            ui_wrap(375, 282,
                "A partida atual será reiniciada com novos valores.",
                1.2, COL_MUTED, 530);
            ui_button(372, 456, 627, 516, "REINICIAR", pause_focus == 0, false);
            ui_button(650, 456, 900, 516, "CANCELAR", pause_focus == 1, true);
        } else {
            ui_card(340, 147, 941, 571, COL_SURFACE, true);
            ui_text(385, 188, "JOGO PAUSADO", 2.15, COL_TEXT, fa_left);
            ui_text(386, 231, "Sua rodada está pausada. Continue de onde parou.",
                    1.08, COL_MUTED, fa_left);
            ui_button(410, 258, 865, 320, "RETOMAR", pause_focus == 0, true);
            ui_button(410, 336, 865, 398, "MENU PRINCIPAL", pause_focus == 1, false);
            ui_button(410, 414, 865, 476, "REINICIAR", pause_focus == 2, false);
            ui_text(639, 524, "ESC para voltar ao jogo", 1.08, COL_MUTED, fa_center);
        }
    }
}

if (study_save_error && study_overlay == "") {
    ui_card(410, 143, 870, 173, COL_BG, true);
    ui_text(640, 148, "O checkpoint local não pôde ser salvo.", 1.02, COL_ACCENT, fa_center);
}
if (study_overlay != "") study_draw_overlay();

// Não deixar alinhamento/alpha/color contaminarem outros objetos.
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_alpha(1);
draw_set_colour(c_white);
draw_set_font(-1);
