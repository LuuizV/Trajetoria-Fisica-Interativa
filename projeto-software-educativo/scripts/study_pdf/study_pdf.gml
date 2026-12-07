// PDF A4 com fontes padrão e WinAnsi. O conteúdo é ASCII para que o xref use offsets exatos.
function study_pdf_text(_value) {
    var result = "";
    for (var i = 1; i <= string_length(_value); i++) {
        var code = string_ord_at(_value, i);
        if (code == 40 || code == 41 || code == 92) result += chr(92) + chr(code);
        else if (code >= 32 && code <= 126) result += chr(code);
        else if (code >= 160 && code <= 255) {
            result += chr(92) + string(code div 64) + string((code div 8) mod 8) + string(code mod 8);
        } else result += "?";
    }
    return result;
}

function study_pdf_line(_label, _iy, _size, _bold = false, _ix = 42) {
    return "BT /" + (_bold ? "F2" : "F1") + " " + string(_size)
        + " Tf 1 0 0 1 " + string(_ix) + " " + string(_iy)
        + " Tm (" + study_pdf_text(_label) + ") Tj ET" + chr(10);
}

function study_pdf_group(_label, _stats) {
    return _label + " | " + string(_stats.won) + "/" + string(_stats.completed)
        + " acertos | " + study_rate(_stats.won, _stats.completed)
        + " | tentativas: " + study_average(_stats.completed_attempts, _stats.completed)
        + " | dicas: " + string(_stats.hints);
}

function study_pdf_wrap(_items, _line) {
    var rest = _line;
    while (string_length(rest) > 85) {
        var split_at = 85;
        while (split_at > 1 && string_char_at(rest, split_at) != " ") split_at--;
        if (split_at == 1) split_at = 85;
        array_push(_items, string_trim(string_copy(rest, 1, split_at)));
        rest = string_trim(string_delete(rest, 1, split_at));
    }
    array_push(_items, rest);
    return _items;
}

function study_pdf_trial(_trial) {
    var challenge = _trial.challenge;
    var unit = challenge.unit;
    return "Resposta " + string(_trial.answer) + unit + " | referência "
        + string(challenge.expected) + unit + " | resultado "
        + string_format(_trial.landing, 1, 2) + " m | diferença "
        + string_format(_trial.error, 1, 2) + " m";
}

function study_pdf_pages(_data, _student, _topics, _version) {
    var stats = study_summary(_data);
    var first = "0.09 0.20 0.25 rg" + chr(10)
        + study_pdf_line("TRAJETÓRIA - Física Interativa", 785, 25, true)
        + study_pdf_line("Relatório individual de aprendizagem", 757, 14)
        + study_pdf_line(_student, 717, 18, true)
        + study_pdf_line(date_datetime_string(_data.started) + " | Sessão " + _data.token + " | v" + _version, 690, 10)
        + study_pdf_line("Duração: " + study_duration(_data.elapsed) + "   Tempo ativo: " + study_duration(stats.seconds), 667, 11)
        + "0.92 0.95 0.96 rg 42 584 511 64 re f 0.09 0.20 0.25 rg" + chr(10)
        + study_pdf_line(study_rate(stats.won, stats.completed), 618, 22, true, 53)
        + study_pdf_line("Taxa de sucesso", 598, 10, false, 53)
        + study_pdf_line(study_rate(stats.first, stats.completed), 618, 22, true, 225)
        + study_pdf_line("Acertos de primeira", 598, 10, false, 225)
        + study_pdf_line(study_average(stats.completed_attempts, stats.completed), 618, 22, true, 405)
        + study_pdf_line("Tentativas médias", 598, 10, false, 405)
        + study_pdf_line("Desempenho por modalidade", 555, 16, true);
    var pos_y = 531;
    for (var i = 0; i < array_length(_topics) - 1; i++) {
        var topic_stats = study_summary(_data, _topics[i]);
        first += study_pdf_line(study_pdf_group(_topics[i], topic_stats), pos_y, 10);
        pos_y -= 25;
    }
    first += study_pdf_line("Desempenho por dificuldade", 439, 16, true);
    for (var tier = 0; tier < 3; tier++) {
        var by_tier = study_summary(_data, "", tier);
        var row_y = 415 - 29 * tier;
        first += study_pdf_line(study_pdf_group(study_tier(tier), by_tier), row_y, 10);
        if (by_tier.completed > 0) {
            first += "0.87 0.91 0.92 rg 42 " + string(row_y - 9) + " 500 4 re f" + chr(10)
                + "0.19 0.36 0.43 rg 42 " + string(row_y - 9) + " "
                + string(round(500 * by_tier.won / by_tier.completed)) + " 4 re f" + chr(10);
        }
    }
    first += study_pdf_line("Indicadores complementares", 302, 16, true)
        + study_pdf_line("Iniciados: " + string(stats.started) + "   Concluídos: " + string(stats.completed)
            + "   Acertos: " + string(stats.won) + "   Falhas: " + string(stats.lost)
            + "   Abandonados: " + string(stats.left), 278, 11)
        + study_pdf_line("Dicas: " + string(stats.hints) + "   Estrelas: " + string(stats.stars)
            + "   Concluídos sem dicas: " + string(stats.unaided), 261, 11)
        + study_pdf_line("Tempo médio: " + (stats.completed ? study_duration(stats.completed_seconds / stats.completed) : "-")
            + "   Tentativas corretas: " + string(stats.correct) + "/" + string(stats.attempts)
            + " (" + study_rate(stats.correct, stats.attempts) + ")", 244, 11)
        + study_pdf_line("Sucesso e acerto de primeira usam exercícios concluídos como denominador.", 183, 10)
        + study_pdf_line("A média de tentativas e o tempo médio consideram só exercícios concluídos.", 167, 10)
        + study_pdf_line("A taxa de tentativas usa todas as tentativas avaliadas, inclusive em abandonos.", 151, 10)
        + study_pdf_line("Expedição é exibida por modalidade e no histórico, sem classe de dificuldade.", 135, 10)
        + study_pdf_line("Dados da sessão, gerados localmente. Não comprovam aprendizagem nem são invioláveis.", 103, 10);
    var pages = [first];
    var lines = [];
    for (var i = 0; i < array_length(_topics) - 1; i++) {
        var topic = _topics[i];
        var topic_stats = study_summary(_data, topic);
        lines = study_pdf_wrap(lines, study_pdf_group(topic, topic_stats)
            + " | tempo médio: " + (topic_stats.completed ? study_duration(topic_stats.completed_seconds / topic_stats.completed) : "-"));
        for (var tier = 0; tier < 3; tier++) {
            lines = study_pdf_wrap(lines, study_pdf_group("  " + study_tier(tier), study_summary(_data, topic, tier)));
        }
    }
    array_push(lines, "", "Exercícios e tentativas");
    for (var i = 0; i < array_length(_data.records); i++) {
        var item = _data.records[i];
        lines = study_pdf_wrap(lines, "#" + string(item.number) + " " + item.topic + " | Fase "
            + string(item.phase) + " | " + study_tier(item.tier) + " | " + study_status(item.status)
            + " | " + study_duration(item.elapsed) + " | " + string(item.stars) + " estrela(s)");
        array_push(lines, "  Início: " + date_datetime_string(item.started));
        lines = study_pdf_wrap(lines, "  " + item.challenge.facts[0] + " | " + item.challenge.facts[1] + " | " + item.challenge.facts[2]);
        lines = study_pdf_wrap(lines, "  " + item.challenge.rule);
        for (var j = 0; j < array_length(item.attempts); j++) {
            var trial = item.attempts[j];
            var facts = trial.challenge.facts;
            lines = study_pdf_wrap(lines, "  Tentativa " + string(j + 1) + ": " + (trial.correct ? "correta" : "incorreta")
                + " | " + study_pdf_trial(trial));
            lines = study_pdf_wrap(lines, "    " + facts[0] + " | " + facts[1] + " | " + facts[2]);
            lines = study_pdf_wrap(lines, "    Alvo " + string(trial.challenge.target) + " m | margem "
                + string(trial.challenge.tolerance) + " m | tempo " + study_duration(trial.elapsed));
        }
        for (var j = 0; j < array_length(item.hints); j++) {
            var hint = item.hints[j];
            lines = study_pdf_wrap(lines, "  Dica: " + hint.category + " (antes da tentativa " + string(hint.trial) + ")");
        }
        array_push(lines, "");
    }
    for (var i = 0; i < array_length(lines); i += 46) {
        var page = "0.09 0.20 0.25 rg" + chr(10) + study_pdf_line("TRAJETÓRIA | Desempenho detalhado", 782, 19, true);
        for (var j = 0; j < 46 && i + j < array_length(lines); j++) {
            page += study_pdf_line(lines[i + j], 752 - 15 * j, 10);
        }
        array_push(pages, page);
    }
    return pages;
}

function study_pdf_build(_pages) {
    var objects = ["<< /Type /Catalog /Pages 2 0 R >>", "",
        "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>",
        "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold /Encoding /WinAnsiEncoding >>"];
    var nl = chr(10);
    var kids = "";
    for (var i = 0; i < array_length(_pages); i++) {
        var ident = 5 + 2 * i;
        kids += string(ident) + " 0 R ";
        var payload = _pages[i] + study_pdf_line("Gerado pelo Trajetória", 40, 9)
            + study_pdf_line("Página " + string(i + 1) + " de " + string(array_length(_pages)), 40, 9, false, 475);
        array_push(objects,
            "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 3 0 R /F2 4 0 R >> >> /Contents "
                + string(ident + 1) + " 0 R >>",
            "<< /Length " + string(string_byte_length(payload)) + " >>" + nl + "stream" + nl + payload + "endstream");
    }
    var count = array_length(objects);
    objects[1] = "<< /Type /Pages /Kids [" + kids + "] /Count " + string(array_length(_pages)) + " >>";
    var result = "%PDF-1.4" + nl;
    var xref = "xref" + nl + "0 " + string(count + 1) + nl + "0000000000 65535 f " + nl;
    for (var i = 0; i < count; i++) {
        var offset = string(string_byte_length(result));
        xref += string_copy("0000000000", 1, 10 - string_length(offset)) + offset + " 00000 n " + nl;
        result += string(i + 1) + " 0 obj" + nl + objects[i] + nl + "endobj" + nl;
    }
    return result + xref + "trailer" + nl + "<< /Size " + string(count + 1) + " /Root 1 0 R >>" + nl
        + "startxref" + nl + string(string_byte_length(result)) + nl + "%%EOF" + nl;
}

function study_pdf_save(_file, _pdf) {
    var nbytes = string_byte_length(_pdf);
    var pdf_buffer = buffer_create(nbytes, buffer_fixed, 1);
    buffer_write(pdf_buffer, buffer_text, _pdf);
    var success = false;
    try {
        buffer_save(pdf_buffer, _file);
        var check_buffer = buffer_load(_file);
        if (check_buffer >= 0) {
            success = (buffer_get_size(check_buffer) == nbytes);
            for (var i = 0; success && i < nbytes; i++) {
                success = buffer_peek(check_buffer, i, buffer_u8) == buffer_peek(pdf_buffer, i, buffer_u8);
            }
            buffer_delete(check_buffer);
        }
    } catch (_error) {}
    buffer_delete(pdf_buffer);
    return success;
}
