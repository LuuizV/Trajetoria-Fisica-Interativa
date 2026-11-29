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
    // Fundo e palco físico reaproveitados do Simulador_Claude.
    draw_rectangle_colour(0, 0, SW, GROUND_Y,
        make_colour_rgb(14, 23, 49), make_colour_rgb(14, 23, 49),
        make_colour_rgb(66, 105, 151), make_colour_rgb(66, 105, 151), false);

    for (var si = 0; si < array_length(stars); si++) {
        var star = stars[si];
        if (star.y < GROUND_Y) {
            draw_set_alpha(0.3);
            draw_set_colour(c_white);
            draw_circle(star.x, star.y, star.r, false);
        }
    }
    draw_set_alpha(1);
    // Sprite nativo visível e editável na sala. A altura vem de obj_solo.y.
    if (instance_exists(obj_solo)) {
        var solo_visual = instance_find(obj_solo, 0);
        draw_sprite_ext(solo_visual.sprite_index, 0,
            solo_visual.x, solo_visual.y,
            solo_visual.image_xscale, solo_visual.image_yscale,
            solo_visual.image_angle, c_white, 1);
    } else {
        // Fallback seguro se a instância for removida durante uma edição.
        draw_set_colour(COL_GROUND);
        draw_rectangle(0, GROUND_Y, SW, SH, false);
        draw_set_colour(COL_GRASS);
        draw_rectangle(0, GROUND_Y, SW, GROUND_Y + 10, false);
    }

    // Régua física para análise de distâncias.
    var tick = 0;
    while (to_x(tick) < SW - 30) {
        var tx = to_x(tick);
        draw_set_colour(COL_MUTED);
        draw_line(tx, GROUND_Y, tx, GROUND_Y + 13);
        ui_text(tx, GROUND_Y + 15, string(tick) + " m", 0.83, COL_MUTED, fa_center);
        tick += 10;
    }

    // Alvo; a margem de acerto continua sendo 2 metros.
    var goal = to_x(lv.dist);
    var goal_width = lv.tol * lv.ppm;
    draw_set_colour((state == "result" && solved) ? COL_OK : COL_ACCENT);
    draw_rectangle(goal - goal_width, GROUND_Y - 7, goal + goal_width, GROUND_Y, false);
    if (instance_exists(obj_bandeira)) {
        // O desenho e a escala são editados no Sprite/Room Editor.
        // O alvo acompanha a distância calculada; mover a instância ajusta seu offset.
        var bandeira_visual = instance_find(obj_bandeira, 0);
        draw_sprite_ext(bandeira_visual.sprite_index, 0,
            goal + (bandeira_visual.x - 600),
            GROUND_Y + (bandeira_visual.y - 550),
            bandeira_visual.image_xscale, bandeira_visual.image_yscale,
            bandeira_visual.image_angle,
            (state == "result" && solved) ? COL_OK : c_white, 1);
    } else {
        draw_line_width(goal, GROUND_Y - 10, goal, GROUND_Y - 65, 3);
        draw_triangle(goal, GROUND_Y - 64, goal + 29, GROUND_Y - 54,
                      goal, GROUND_Y - 43, false);
    }
    ui_text(goal, GROUND_Y - 110, "ALVO " + string(lv.dist) + " m",
            1.04, COL_TEXT, fa_center);

    if (lv.type == 0) {
        // Lançamento oblíquo: canhão e posição do projétil.
        var cx = to_x(0);
        var cy = GROUND_Y - BALL_R;
        if (instance_exists(obj_canhao)) {
            var canhao_visual = instance_find(obj_canhao, 0);
            var cy_visual = cy + (canhao_visual.y - 542);
            // Ilustracao gerada para o jogo, separada em cano e suporte.
            // O suporte fica apoiado no chao; o cano gira em torno do eixo.
            // A arte original foi desenhada cerca de 20 graus acima da horizontal.
            var cannon_ground = cy_visual + BALL_R;
            var pivot_offset_y = sprite_get_yoffset(spr_cano) - sprite_get_yoffset(spr_roda);
            draw_sprite_ext(spr_cano, 0, cx, cannon_ground + pivot_offset_y,
                            canhao_visual.image_xscale, canhao_visual.image_yscale,
                            param - 20, c_white, 1);
            draw_sprite_ext(canhao_visual.sprite_index, 0, cx, cannon_ground,
                            canhao_visual.image_xscale, canhao_visual.image_yscale,
                            canhao_visual.image_angle, c_white, 1);
        } else {
            draw_set_colour(COL_STROKE);
            draw_line_width(cx, cy, cx + lengthdir_x(47, param),
                            cy + lengthdir_y(47, param), 13);
            draw_set_colour(COL_SURFACE);
            draw_circle(cx, cy, 19, false);
        }

    } else if (lv.type == 1) {
        // Lançamento horizontal: plataforma com altura H.
        var edge_y = GROUND_Y - lv.H * lv.ppm;
        draw_set_colour(make_colour_rgb(98, 83, 79));
        draw_rectangle(0, edge_y, ORIGIN_X, GROUND_Y, false);
        draw_set_colour(COL_GRASS);
        draw_rectangle(0, edge_y, ORIGIN_X, edge_y + 6, false);
        ui_text(ORIGIN_X / 2, edge_y + 40, "H = " + string(lv.H) + " m",
                0.96, COL_TEXT, fa_center);
    }

    if (lv.type == 2) {
        // Frenagem MRUV: carro representado diretamente pela solução analítica.
        var cs = state_at(sim.t);
        var front = to_x(cs.x);
        if (instance_exists(obj_carro)) {
            var carro_visual = instance_find(obj_carro, 0);
            draw_sprite_ext(carro_visual.sprite_index, 0,
                front + (carro_visual.x - 100),
                GROUND_Y + (carro_visual.y - 550),
                carro_visual.image_xscale, carro_visual.image_yscale,
                carro_visual.image_angle, c_white, 1);
        } else {
            draw_set_colour(COL_BAD);
            draw_roundrect(front - 48, GROUND_Y - 33, front, GROUND_Y, false);
        }
        ui_text(to_x(0), GROUND_Y - 74,
                "v0 = " + string(lv.v0) + " m/s", 0.97, COL_TEXT, fa_center);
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
        draw_set_alpha(0.8);
        for (var q = 0; q < array_length(trail); q += 2) {
            draw_circle(trail[q][0], trail[q][1], 2, false);
        }
        draw_set_alpha(1);
        if (state != "aim" || lv.type != 0) {
            var body = state_at(sim.t);
            draw_set_colour(COL_ACCENT);
            draw_circle(to_x(body.x), to_y(body.y), BALL_R, false);
            draw_set_colour(c_white);
            draw_circle(to_x(body.x) - 2, to_y(body.y) - 2, 2, false);
        }
    }

    // Informações separadas em título, objetivo e dados do experimento.
    draw_mission_header();

    // Dica opcional em sprite nativo movível pelo Room Editor.
    if (state == "aim" && instance_exists(obj_dica)) {
        var hint_visual = instance_find(obj_dica, 0);
        draw_sprite_ext(hint_visual.sprite_index, 0,
            hint_visual.x, hint_visual.y,
            hint_visual.image_xscale, hint_visual.image_yscale,
            hint_visual.image_angle, c_white, 1);

        if (hint_open) {
            var panel_x = clamp(hint_visual.x - 390, 22, SW - 530);
            var panel_y = clamp(hint_visual.y + 50, 180, 400);
            ui_card(panel_x, panel_y, panel_x + 510, panel_y + 110,
                    COL_SURFACE, true);
            ui_text(panel_x + 18, panel_y + 13, "PISTA PARA INVESTIGAR",
                    1.00, COL_CYAN, fa_left);
            ui_wrap(panel_x + 18, panel_y + 45, dica_contextual(),
                    1.01, COL_TEXT, 466);
        }
    }

    // Painel inferior: rótulo | controle contínuo | ação.
    // O número acompanha a bolinha, evitando duplicar a informação à esquerda.
    draw_set_alpha(0.97);
    ui_card(15, 629, 1265, 711, COL_SURFACE, true);
    draw_set_alpha(1);

    ui_text(31, 643, lv.param_name, 1.00, COL_MUTED, fa_left);

    if (state == "aim") {
        ui_text(31, 674, "Arraste ou use as setas", 0.86, COL_MUTED, fa_left);
        ui_text(CTRL_SLIDER_X1, CTRL_SLIDER_LIMITS_Y,
                fmt(lv.pmin, lv.dec) + lv.unit, 0.86, COL_MUTED, fa_left);
        ui_text(CTRL_SLIDER_X2, CTRL_SLIDER_LIMITS_Y,
                fmt(lv.pmax, lv.dec) + lv.unit, 0.86, COL_MUTED, fa_right);

        var ratio = clamp((param - lv.pmin) / (lv.pmax - lv.pmin), 0, 1);
        var marker_x = CTRL_SLIDER_X1 + (CTRL_SLIDER_X2 - CTRL_SLIDER_X1) * ratio;
        draw_set_colour(COL_STROKE);
        draw_roundrect(CTRL_SLIDER_X1, CTRL_SLIDER_Y - 6,
                       CTRL_SLIDER_X2, CTRL_SLIDER_Y + 6, false);
        draw_set_colour(COL_CYAN);
        draw_roundrect(CTRL_SLIDER_X1, CTRL_SLIDER_Y - 6,
                       marker_x, CTRL_SLIDER_Y + 6, false);
        draw_circle(marker_x, CTRL_SLIDER_Y, 10, false);

        // Posição sempre ligada à bolinha: funciona para grau, m/s e m/s².
        ui_text(marker_x, CTRL_SLIDER_VALUE_Y, fmt(param, lv.dec) + lv.unit,
                1.02, COL_ACCENT, fa_center);

        ui_button(CTRL_ACTION_X1, CTRL_ACTION_Y1,
                  CTRL_ACTION_X2, CTRL_ACTION_Y2, "TESTAR", false, true);
    } else if (state == "run") {
        ui_text(31, 674, fmt(sim.p, lv.dec) + lv.unit, 1.37, COL_ACCENT, fa_left);
        ui_text(355, 662, "SIMULAÇÃO EM ANDAMENTO", 1.10, COL_CYAN, fa_left);
        ui_text(941, 663, "SHIFT: ACELERAR", 0.96, COL_MUTED, fa_right);
    } else {
        ui_text(31, 674, fmt(sim.p, lv.dec) + lv.unit, 1.37, COL_ACCENT, fa_left);
        ui_text(355, 663, "ENTER: CONTINUAR   ·   ESC: PAUSAR", 0.96, COL_MUTED, fa_left);
    }

    // Resultado legível: comparação direta e orientação para a próxima ação.
    if (state == "result") {
        draw_set_alpha(0.66);
        draw_set_colour(COL_BG);
        draw_rectangle(0, 175, SW, 625, false);
        draw_set_alpha(1);

        ui_card(148, 175, 1132, 532, COL_SURFACE, true);
        var status = solved ? "ALVO ATINGIDO" :
                    (resolved ? "TENTATIVAS ENCERRADAS" : "AJUSTE E TENTE NOVAMENTE");
        ui_text(190, 194, status, 1.82, solved ? COL_OK : COL_ACCENT, fa_left);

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
            ui_wrap(192, 382, sim.explain, 1.02, COL_TEXT, 888);
        } else {
            ui_text(192, 352, "PARA A PRÓXIMA TENTATIVA", 1.08, COL_CYAN, fa_left);
            ui_wrap(192, 384, dica_contextual(), 1.08, COL_TEXT, 860);
        }
        var next_label = !resolved ? "TENTAR NOVAMENTE" :
                        (level + 1 >= TOTAL_LEVELS ? "VER RESULTADO FINAL" : "PRÓXIMA FASE");
        ui_button(RESULT_ACTION_X1, RESULT_ACTION_Y1,
                  RESULT_ACTION_X2, RESULT_ACTION_Y2,
                  next_label, false, true);
    }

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
                "A expedição atual será reiniciada, com nova pontuação e novos desafios.",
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

// Não deixar alinhamento/alpha/color contaminarem outros objetos.
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_alpha(1);
draw_set_colour(c_white);
draw_set_font(-1);
