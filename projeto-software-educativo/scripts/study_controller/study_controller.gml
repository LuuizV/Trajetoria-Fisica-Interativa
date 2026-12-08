function study_change() {
    learning.revision++;
    study_save_error = !study_checkpoint(learning);
    study_checkpoint_seconds = 0;
}

function study_reference() {
    switch (lv.type) {
        case 0: return lv.easy ? lv.reach : lv.solution;
        case 1: return horizontal_required_speed(lv.dist, lv.H, lv.wind);
        default: return sqr(lv.v0) / (2 * lv.dist);
    }
}

function study_sync_resume() {
    study_exercise.resume_levels = json_parse(json_stringify(levels));
    study_exercise.resume_index = level;
    study_exercise.resume_points = pontos;
}

function study_matches(_item, _module, _phase) {
    if (_module < 0) return _item.tier < 0;
    return _item.tier >= 0 && _item.topic == module_titles[_module] && _item.phase == _phase + 1;
}

function study_latest_exercise(_module, _phase) {
    for (var i = array_length(learning.records) - 1; i >= 0; i--) {
        var item = learning.records[i];
        if (study_matches(item, _module, _phase)) return item;
    }
    return undefined;
}

function study_previous_distance(_module, _phase) {
    var item = study_latest_exercise(_module, _phase);
    if (is_undefined(item)) return -1000;
    if (is_array(item[$ "resume_levels"])) {
        var old_level = item.resume_levels[item.resume_index];
        return old_level.easy ? old_level.reach : old_level.dist;
    }
    var last_challenge = item.challenge;
    var count = array_length(item.attempts);
    if (count) last_challenge = item.attempts[count - 1].challenge;
    return _module == 0 && _phase < 2 ? last_challenge.expected : last_challenge.target;
}

function study_resume_exercise(_module, _phase) {
    var item = study_latest_exercise(_module, _phase);
    if (is_undefined(item) || item.status != "left" || !is_array(item[$ "resume_levels"])
        || array_length(item.attempts) >= MAX_TRIES) return false;
    study_exercise = item;
    study_exercise.status = "open";
    levels = json_parse(json_stringify(item.resume_levels));
    level = item.resume_index;
    lv = levels[level];
    pontos = item.resume_points;
    tries = array_length(item.attempts);
    prepare_retry(true);
    return true;
}

function study_abandon() {
    if (!is_undefined(study_exercise) && study_exercise.status == "open") {
        var committed = study_commit_pending(study_exercise);
        if (study_exercise.status == "open") study_exercise.status = "left";
        if (committed) progress = restore_session_progress(learning);
        study_change();
    }
}

function study_begin_exercise() {
    study_abandon();
    var number = array_length(learning.records) + 1;
    study_exercise = {number: number, topic: module_titles[lv.type],
        phase: current_module < 0 ? level + 1 : current_phase + 1,
        tier: current_module < 0 ? -1 : current_phase div 2,
        started: date_current_datetime(), elapsed: 0, status: "open", stars: 0,
        attempts: [], hints: [], challenge: study_challenge(lv, study_reference()),
        pending: false, needs_retry: false, resume_levels: [], resume_index: 0, resume_points: 0};
    study_sync_resume();
    array_push(learning.records, study_exercise);
    study_change();
}

function study_submit_attempt() {
    // O resultado é analítico e fica definido no momento da submissão.
    var landing = state_at(sim.t_end).x;
    var error = landing - lv.dist;
    study_exercise.pending = {challenge: study_challenge(lv, study_reference()),
        answer: sim.p, landing: landing, error: error, correct: abs(error) <= lv.tol};
    study_sync_resume();
    study_change();
}

function study_attempt() {
    if (is_undefined(study_exercise) || !study_commit_pending(study_exercise)) return;
    study_sync_resume();
    study_change();
}

function study_hint(_category) {
    if (is_undefined(study_exercise) || study_exercise.status != "open") return;
    // Durante a simulação, a consulta pertence à tentativa em curso.
    var trial_no = state == "run" ? tries : tries + 1;
    array_push(study_exercise.hints, {trial: trial_no, category: guide_titles[_category]});
    study_change();
}

function study_hint_category(_category) {
    if (is_undefined(study_exercise) || study_exercise.status != "open") return;
    var index = array_length(study_exercise.hints) - 1;
    if (index < 0) return;
    var hint = study_exercise.hints[index];
    var label = guide_titles[_category];
    if (string_pos(label, hint.category) == 0) {
        hint.category += " / " + label;
        study_change();
    }
}

function study_tick() {
    if (study_overlay == "recover" || study_overlay == "discard") return;
    var frame_seconds = max(0, delta_time / 1000000);
    learning.elapsed += frame_seconds;
    var active_study = !is_undefined(study_exercise) && study_exercise.status == "open"
        && study_overlay == "" && match_menu == "" && window_has_focus() && frame_seconds <= 0.5
        && (state == "aim" || (state == "run" && hint_open));
    if (active_study) {
        study_exercise.elapsed += frame_seconds;
        if (learning.revision == learning.saved_revision) learning.revision++;
    }
    study_checkpoint_seconds += frame_seconds;
    if (study_checkpoint_seconds >= 10 && array_length(learning.records)) {
        study_checkpoint_seconds = 0;
        study_save_error = !study_checkpoint(learning);
    }
}

function study_open_export(_exit_after) {
    study_export_exit = _exit_after;
    study_overlay = "export";
    study_focus = 0;
    study_message = "";
    keyboard_string = "";
}

function study_export() {
    var student = string_trim(keyboard_string);
    if (string_length(student) < 3 || string_pos(" ", student) == 0) {
        study_message = "Informe seu nome completo.";
        return;
    }
    var filename = "";
    for (var i = 1; i <= string_length(student); i++) {
        var character = string_char_at(student, i);
        if (ord(character) >= 32 && string_pos(character, "<>:" + chr(34) + "/" + chr(92) + "|?*") == 0) filename += character;
    }
    var session_date = learning.started;
    var suggested = "Trajetoria-" + string_trim(filename) + "-" + string(date_get_year(session_date))
        + "-" + string(date_get_month(session_date)) + "-" + string(date_get_day(session_date)) + ".pdf";
    var chosen_file = get_save_filename("Relatório PDF|*.pdf", suggested);
    if (chosen_file == "") {
        study_message = "Salvamento cancelado.";
        return;
    }
    if (string_lower(string_copy(chosen_file, max(1, string_length(chosen_file) - 3), 4)) != ".pdf") {
        study_message = "Selecione um nome de arquivo terminado em .pdf.";
        return;
    }
    var report_data = learning;
    if (!is_undefined(study_exercise) && study_exercise.status == "open"
        && (study_export_exit || is_struct(study_exercise[$ "pending"]))) {
        // Preparar uma cópia: falhas de gravação não alteram a sessão ativa.
        report_data = json_parse(json_stringify(learning));
        var report_item = report_data.records[study_exercise.number - 1];
        study_commit_pending(report_item);
        if (study_export_exit && report_item.status == "open") report_item.status = "left";
    }
    var contents = study_pdf_build(study_pdf_pages(report_data, student, module_titles, "0.4.8"));
    if (!study_pdf_save(chosen_file, contents)) {
        study_message = "Não foi possível confirmar o PDF. Escolha outro destino.";
        return;
    }
    learning.saved_revision = learning.revision;
    keyboard_string = "";
    if (study_export_exit) study_close_game();
    else {
        study_save_error = !study_checkpoint(learning);
        study_overlay = "saved";
        study_focus = 0;
        study_message = "Relatório PDF salvo.";
    }
}

function study_request_exit() {
    if (!array_length(learning.records) || learning.revision == learning.saved_revision) study_close_game();
    else {
        study_overlay = "exit";
        study_focus = 0;
    }
}

function study_close_game() {
    study_normal_exit = true;
    study_clear();
    liberar_fontes_ui();
    game_end();
}

function study_handle_overlay(_accept, _back, _prev, _next) {
    switch (study_overlay) {
        case "recover": {
            var pick = study_modal_pick(2, 427, _accept, _prev, _next);
            if (pick == 0) {
                learning = recovery_data;
                recovery_data = undefined;
                for (var i = 0; i < array_length(learning.records); i++) {
                    var item = learning.records[i];
                    if (item.status == "open") {
                        study_commit_pending(item);
                        if (item.status == "open") item.status = "left";
                        learning.revision++;
                    }
                }
                progress = restore_session_progress(learning);
                study_save_error = !study_checkpoint(learning);
                study_overlay = "";
            } else if (pick == 1) {
                study_overlay = "discard";
                study_focus = 1;
            }
        } break;
        case "discard": {
            var pick = study_modal_pick(2, 427, _accept, _prev, _next);
            if (pick == 0) {
                study_clear();
                learning = study_new();
                progress = array_create(18, 0);
                recovery_data = undefined;
                study_overlay = "";
            } else if (pick == 1 || _back) {
                study_overlay = "recover";
                study_focus = 0;
            }
        } break;
        case "exit": {
            var pick = study_modal_pick(3, 400, _accept, _prev, _next);
            if (_back || pick == 2) study_overlay = "";
            else if (pick == 0) study_open_export(true);
            else if (pick == 1) study_close_game();
        } break;
        case "export": {
            keyboard_string = string_copy(keyboard_string, 1, 70);
            if (_back || (mouse_clicked && hit(315, 497, 965, 544))) {
                keyboard_string = "";
                study_overlay = study_export_exit ? "exit" : "";
                study_focus = 0;
            } else if (keyboard_check_pressed(vk_enter) || (mouse_clicked && hit(315, 442, 965, 489))) {
                study_export();
            }
        } break;
        case "saved": {
            if (_back || study_modal_pick(1, 427, _accept, _prev, _next) == 0) study_overlay = "";
        } break;
        case "detail": {
            var pick = study_modal_pick(3, 428, _accept, _prev, _next);
            var limit = max(0, array_length(study_detail.attempts) - 1);
            if (_back || pick == 2) study_overlay = "";
            else if (pick == 0) study_detail_page = min(limit, study_detail_page + 1);
            else if (pick == 1) study_detail_page = max(0, study_detail_page - 1);
        } break;
    }
}

function study_draw_overlay() {
    draw_set_alpha(0.80);
    draw_set_colour(COL_BG);
    draw_rectangle(0, 0, SW, SH, false);
    draw_set_alpha(1);
    ui_card(283, 96, 997, 617, COL_SURFACE, true);
    draw_set_colour(COL_STROKE);
    draw_line(315, 199, 965, 199);
    switch (study_overlay) {
        case "recover": {
            var stats = study_summary(recovery_data);
            ui_text(640, 153, "Sessão encontrada", 2.35, COL_TEXT, fa_center);
            ui_wrap(320, 225, "A sessão anterior foi interrompida. Recupere o histórico para continuar acompanhando o desempenho.", 1.20, COL_MUTED, 630);
            ui_card(315, 307, 965, 386, COL_SURFACE_2, false);
            ui_text(334, 328, string(stats.started) + " exercícios iniciados", 1.22, COL_TEXT, fa_left);
            ui_text(948, 328, study_duration(stats.seconds) + " ativos", 1.22, COL_TEXT, fa_right);
            study_modal_actions(["RECUPERAR SESSÃO", "INICIAR NOVA SESSÃO"], 427);
        } break;
        case "discard":
            ui_text(640, 153, "Descartar sessão anterior?", 2.10, COL_TEXT, fa_center);
            ui_wrap(320, 225, "Os registros temporários da sessão anterior serão descartados.", 1.15, COL_MUTED, 625);
            study_modal_actions(["DESCARTAR E INICIAR", "VOLTAR"], 427);
            break;
        case "exit": {
            var stats = study_summary(learning);
            ui_text(640, 153, "Encerrar sessão?", 2.35, COL_TEXT, fa_center);
            ui_text(640, 215, "Há dados de aprendizagem ainda não exportados.", 1.14, COL_MUTED, fa_center);
            ui_card(315, 273, 965, 358, COL_SURFACE_2, false);
            ui_text(635, 296, string(stats.completed) + " concluídos   ·   " + study_rate(stats.won, stats.completed)
                + " de sucesso   ·   " + study_duration(stats.seconds) + " ativos", 1.22, COL_TEXT, fa_center);
            study_modal_actions(["EXPORTAR RELATÓRIO E SAIR", "SAIR SEM EXPORTAR", "CONTINUAR ESTUDANDO"], 400);
        } break;
        case "export":
            ui_text(640, 147, "Exportar relatório", 2.35, COL_TEXT, fa_center);
            ui_text(320, 226, "Nome completo do estudante", 1.14, COL_TEXT, fa_left);
            ui_card(315, 261, 965, 316, COL_SURFACE_2, true);
            ui_text(334, 277, keyboard_string == "" ? "Digite seu nome completo" : keyboard_string, 1.08,
                keyboard_string == "" ? COL_MUTED : COL_TEXT, fa_left);
            ui_wrap(320, 337, "PDF A4 com estatísticas e histórico de tentativas. Você escolhe onde salvar.", 1.12, COL_MUTED, 625);
            ui_text(320, 401, study_message, 1.02, COL_ACCENT, fa_left);
            study_modal_actions(["SALVAR RELATÓRIO PDF", "CANCELAR"], 442);
            break;
        case "saved":
            ui_text(640, 153, study_message, 2.20, COL_OK, fa_center);
            study_modal_actions(["VOLTAR AO DESEMPENHO"], 427);
            break;
        case "detail": {
            var item = study_detail;
            ui_text(315, 127, item.topic, 1.60, COL_TEXT, fa_left);
            ui_text(315, 170, "Fase " + string(item.phase) + " · " + study_tier(item.tier) + " · " + study_status(item.status), 1.13, COL_MUTED, fa_left);
            var count = array_length(item.attempts);
            if (count) {
                var trial = item.attempts[study_detail_page];
                var facts = trial.challenge.facts;
                ui_text(315, 212, "Tentativa " + string(study_detail_page + 1) + "/" + string(count) + " · "
                    + (trial.correct ? "Correta" : "Incorreta"), 1.30, trial.correct ? COL_OK : COL_ACCENT, fa_left);
                ui_wrap(315, 244, facts[0] + " | " + facts[1] + " | " + facts[2], 1.02, COL_TEXT, 645);
                ui_wrap(315, 292, study_pdf_trial(trial), 1.03, COL_TEXT, 645);
                ui_wrap(315, 342, "Margem " + string(trial.challenge.tolerance) + " m · Tempo "
                    + study_duration(trial.elapsed) + " · Dicas " + string(array_length(trial.hints)), 1.03, COL_MUTED, 645);
            } else ui_text(315, 231, "Nenhuma tentativa avaliada.", 1.18, COL_MUTED, fa_left);
            ui_text(315, 390, "Tempo ativo: " + study_duration(item.elapsed) + "   Dicas: "
                + string(array_length(item.hints)) + "   Estrelas: " + string(item.stars), 1.02, COL_MUTED, fa_left);
            study_modal_actions(["PRÓXIMA TENTATIVA", "TENTATIVA ANTERIOR", "VOLTAR AO HISTÓRICO"], 428);
        } break;
    }
}
