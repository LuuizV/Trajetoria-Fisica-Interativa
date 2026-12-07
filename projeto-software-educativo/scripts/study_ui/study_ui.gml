// Métodos ligados a obj_app; a tela usa a geometria lógica e os componentes do jogo.
function study_modal_actions(_actions, _top) {
    for (var i = 0; i < array_length(_actions); i++) {
        var yy = _top + i * 55;
        ui_button(315, yy, 965, yy + 47, _actions[i], study_focus == i, i == 0);
    }
}

function study_modal_pick(_count, _top, _accept, _prev, _next) {
    if (_prev) study_focus = (study_focus + _count - 1) mod _count;
    if (_next) study_focus = (study_focus + 1) mod _count;
    if (_accept) return study_focus;
    for (var i = 0; i < _count; i++) {
        var yy = _top + i * 55;
        if (mouse_clicked && hit(315, yy, 965, yy + 47)) return i;
    }
    return -1;
}

function study_topics() {
    var choices = [""];
    for (var i = 0; i < array_length(module_titles) - 1; i++) array_push(choices, module_titles[i]);
    return choices;
}

function study_records_filtered() {
    var list = [];
    var choices = study_topics();
    for (var i = array_length(learning.records) - 1; i >= 0; i--) {
        var item = learning.records[i];
        if ((study_topic == 0 || item.topic == choices[study_topic])
            && (study_difficulty == -2 || item.tier == study_difficulty)) array_push(list, item);
    }
    return list;
}

function study_nav_box(_idx) {
    if (_idx == 0) return [42, 29, 215, 78];
    if (_idx == 1) return [890, 644, 1238, 697];
    if (_idx <= 5) return [42 + (_idx - 2) * 192, 112, 224 + (_idx - 2) * 192, 160];
    if (_idx == 6) return [42, 180, 461, 231];
    if (_idx == 7) return [473, 180, 880, 231];
    if (_idx == 8) return [42, 644, 227, 697];
    if (_idx == 9) return [239, 644, 424, 697];
    var yy = 248 + (_idx - 10) * 93;
    return [42, yy, 1238, yy + 84];
}

function study_nav_button(_idx, _label, _primary = false) {
    var bounds = study_nav_box(_idx);
    ui_button(bounds[0], bounds[1], bounds[2], bounds[3], _label, study_focus == _idx, _primary);
}

function study_handle_dashboard(_accept, _back, _prev, _next) {
    var rows = study_records_filtered();
    var count = study_tab == 3 ? 10 + min(4, max(0, array_length(rows) - study_page * 4))
        : (study_tab >= 1 ? 8 : 6);
    study_focus = clamp(study_focus, 0, count - 1);
    if (_prev) study_focus = (study_focus + count - 1) mod count;
    if (_next) study_focus = (study_focus + 1) mod count;
    var chosen = _accept ? study_focus : -1;
    for (var i = 0; i < count && mouse_clicked; i++) {
        var bounds = study_nav_box(i);
        if (hit(bounds[0], bounds[1], bounds[2], bounds[3])) chosen = i;
    }
    if (_back || chosen == 0) {
        menu_view = "home";
        menu_focus = session_active ? 2 : 1;
    } else if (chosen == 1) study_open_export(false);
    else if (chosen >= 2 && chosen <= 5) {
        study_tab = chosen - 2;
        study_focus = chosen;
    } else if (chosen == 6) {
        study_topic = (study_topic + 1) mod array_length(study_topics());
        study_page = 0;
    } else if (chosen == 7) {
        study_difficulty++;
        if (study_difficulty > 2) study_difficulty = -2;
        study_page = 0;
    } else if (chosen == 8) study_page = max(0, study_page - 1);
    else if (chosen == 9) study_page = min(max(0, ceil(array_length(rows) / 4) - 1), study_page + 1);
    else if (chosen >= 10) {
        study_detail = rows[study_page * 4 + chosen - 10];
        study_detail_page = 0;
        study_overlay = "detail";
        study_focus = 0;
    }
}

function study_draw_dashboard() {
    draw_set_colour(COL_BG);
    draw_rectangle(0, 0, SW, SH, false);
    ui_card(26, 15, 1254, 91, COL_SURFACE, false);
    draw_set_colour(COL_STROKE);
    draw_line(42, 171, 1238, 171);
    study_nav_button(0, "VOLTAR");
    ui_text(245, 30, "Meu desempenho", 2.42, COL_TEXT, fa_left);
    var stats = study_summary(learning);
    ui_text(1238, 42, "Tempo ativo: " + study_duration(stats.seconds), 1.10, COL_MUTED, fa_right);
    var tabs = ["Visão geral", "Modalidades", "Dificuldades", "Histórico"];
    for (var i = 0; i < 4; i++) study_nav_button(i + 2, tabs[i], study_tab == i);
    study_nav_button(1, "EXPORTAR RELATÓRIO", true);
    if (study_tab == 0) {
        var labels = ["Exercícios concluídos", "Taxa de sucesso", "Acertos de primeira",
            "Tentativas médias", "Dicas consultadas", "Tempo médio"];
        var values = [string(stats.completed), study_rate(stats.won, stats.completed),
            study_rate(stats.first, stats.completed), study_average(stats.completed_attempts, stats.completed),
            string(stats.hints), stats.completed ? study_duration(stats.completed_seconds / stats.completed) : "-"];
        for (var i = 0; i < 6; i++) {
            var xx = 42 + (i mod 3) * 402;
            var yy = 186 + (i div 3) * 106;
            ui_card(xx, yy, xx + 390, yy + 94, COL_SURFACE, true);
            draw_set_colour(COL_OK);
            draw_roundrect(xx + 5, yy + 12, xx + 9, yy + 82, false);
            ui_text(xx + 19, yy + 9, values[i], 2.14, COL_ACCENT, fa_left);
            ui_text(xx + 19, yy + 58, labels[i], 1.08, COL_TEXT, fa_left);
        }
        ui_card(42, 401, 1238, 610, COL_SURFACE, true);
        ui_text(61, 417, "Desempenho por modalidade", 1.55, COL_TEXT, fa_left);
        for (var i = 0; i < array_length(module_titles) - 1; i++) {
            study_draw_bar(module_titles[i], study_summary(learning, module_titles[i]), 464 + 44 * i);
        }
        ui_text(45, 656, "Abandonados: " + string(stats.left) + "    Estrelas: " + string(stats.stars), 1.05, COL_MUTED, fa_left);
        return;
    }
    var topics = study_topics();
    study_nav_button(6, study_topic == 0 ? "Todas as modalidades" : topics[study_topic]);
    study_nav_button(7, study_difficulty == -2 ? "Todas as dificuldades" : study_tier(study_difficulty));
    if (study_tab == 1) {
        var yy = 257;
        for (var i = 1; i < array_length(topics); i++) {
            if (study_topic > 0 && study_topic != i) continue;
            var filtered = study_summary(learning, topics[i], study_difficulty);
            ui_card(42, yy-10, 1238, yy+81, COL_SURFACE, true);
            study_draw_bar(topics[i], filtered, yy);
            ui_text(61, yy + 43, "Tentativas médias " + study_average(filtered.completed_attempts, filtered.completed)
                + "   Dicas " + string(filtered.hints) + "   Estrelas " + string(filtered.stars), 1.02, COL_MUTED, fa_left);
            yy += 103;
        }
    } else if (study_tab == 2) {
        for (var tier = 0; tier < 3; tier++) {
            if (study_difficulty == -1 || (study_difficulty >= 0 && tier != study_difficulty)) continue;
            var yy = 258 + 102*tier;
            ui_card(42,yy-10,1238,yy+72,COL_SURFACE,true);
            study_draw_bar(study_tier(tier), study_summary(learning, topics[study_topic], tier), yy);
        }
        if (study_difficulty == -1) {
            ui_card(42,248,1238,330,COL_SURFACE,true);
            study_draw_bar("Expedição", study_summary(learning, topics[study_topic], -1), 258);
        }
    } else {
        var rows = study_records_filtered();
        var pages = max(1, ceil(array_length(rows) / 4));
        if (!array_length(rows)) {
            ui_card(42, 248, 1238, 532, COL_SURFACE, true);
            ui_text(640, 342, "Nenhum exercício com esses filtros", 1.55, COL_TEXT, fa_center);
            ui_text(640, 389, "Escolha outra modalidade ou dificuldade.", 1.12, COL_MUTED, fa_center);
        }
        study_nav_button(8, "ANTERIOR");
        study_nav_button(9, "PRÓXIMA");
        ui_text(452, 661, string(study_page + 1) + "/" + string(pages), 1.10, COL_MUTED, fa_left);
        for (var i = 0; i < 4 && study_page * 4 + i < array_length(rows); i++) {
            var bounds = study_nav_box(10 + i);
            var item = rows[study_page * 4 + i];
            ui_card(bounds[0], bounds[1], bounds[2], bounds[3], study_focus == 10 + i || hit(bounds[0], bounds[1], bounds[2], bounds[3])
                ? COL_SURFACE_2 : COL_SURFACE, true);
            ui_text(61, bounds[1] + 9, item.topic + "   Fase " + string(item.phase) + " · " + study_tier(item.tier), 1.25, COL_TEXT, fa_left);
            ui_text(61, bounds[1] + 43, string(array_length(item.attempts)) + " tentativa(s) · "
                + string(array_length(item.hints)) + " dica(s) · " + study_duration(item.elapsed) + " · "
                + string(item.stars) + " estrela(s)", 1.02, COL_MUTED, fa_left);
            ui_text(1215, bounds[1] + 13, study_status(item.status), 1.10,
                item.status == "won" ? COL_OK : (item.status == "lost" ? COL_BAD : COL_ACCENT), fa_right);
            ui_text(1215, bounds[1] + 47, "Detalhes >", 1.02, COL_CYAN, fa_right);
        }
    }
}

function study_draw_bar(_label, _stats, _yy) {
    ui_text(61, _yy, _label, 1.09, COL_TEXT, fa_left);
    ui_text(1210, _yy, string(_stats.won) + "/" + string(_stats.completed) + " · "
        + study_rate(_stats.won, _stats.completed), 1.08, COL_TEXT, fa_right);
    ui_card(61, _yy + 27, 1210, _yy + 34, COL_STROKE, false);
    if (_stats.completed && _stats.won)
        ui_card(61, _yy + 27, 61 + 1149 * _stats.won / _stats.completed, _yy + 34, COL_OK, false);
}
