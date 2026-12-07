// A sessão de aprendizagem reúne os registros usados para recuperar as estrelas da sessão.
function study_new() {
    var started = date_current_datetime();
    return {schema: 1, token: string(floor(started * 86400)) + "-" + string(irandom(999999999)),
        started: started, elapsed: 0, revision: 0, saved_revision: -1, sequence: 0, records: []};
}

function study_valid(_data) {
    if (!is_struct(_data) || _data[$ "schema"] != 1) return false;
    if (!is_string(_data[$ "token"]) || !is_real(_data[$ "started"])
        || !is_real(_data[$ "elapsed"]) || !is_real(_data[$ "revision"])
        || !is_real(_data[$ "saved_revision"]) || !is_real(_data[$ "sequence"])
        || !is_array(_data[$ "records"])) return false;
    for (var i = 0; i < array_length(_data.records); i++) {
        var item = _data.records[i];
        if (!is_struct(item) || item[$ "number"] != i + 1
            || !is_string(item[$ "topic"]) || !is_real(item[$ "tier"])
            || !is_real(item[$ "phase"]) || !is_real(item[$ "elapsed"])
            || !is_real(item[$ "stars"]) || !is_struct(item[$ "challenge"])
            || !is_array(item[$ "hints"]) || !is_array(item[$ "attempts"])) return false;
        var status = item[$ "status"];
        if (status != "open" && status != "won" && status != "lost" && status != "left") return false;
        for (var j = 0; j < array_length(item.attempts); j++) {
            var trial = item.attempts[j];
            if (!is_struct(trial) || !is_bool(trial[$ "correct"]) || !is_struct(trial[$ "challenge"])
                || !is_real(trial[$ "answer"]) || !is_real(trial[$ "landing"])
                || !is_real(trial[$ "error"]) || !is_real(trial[$ "elapsed"])
                || !is_array(trial[$ "hints"])) return false;
        }
    }
    return true;
}

function study_slot(_slot) {
    return "trajectory-session-" + string(_slot) + ".json";
}

function study_recover() {
    var best = undefined;
    for (var slot = 0; slot < 2; slot++) {
        var file = study_slot(slot);
        if (!file_exists(file)) continue;
        var data_buffer = buffer_load(file);
        if (data_buffer < 0) continue;
        try {
            var data = json_parse(buffer_read(data_buffer, buffer_string));
            if (study_valid(data) && (is_undefined(best) || data.sequence > best.sequence)) best = data;
        } catch (_error) {
            // O outro checkpoint continua disponível.
        }
        buffer_delete(data_buffer);
    }
    return best;
}

function study_checkpoint(_data) {
    if (!array_length(_data.records)) return false;
    var staged = _data.sequence + 1;
    // A sequência só avança se o conteúdo persistido puder ser relido.
    _data.sequence = staged;
    var payload = json_stringify(_data);
    var file = study_slot(staged mod 2);
    var data_buffer = buffer_create(string_byte_length(payload) + 1, buffer_fixed, 1);
    buffer_write(data_buffer, buffer_string, payload);
    var success = false;
    try {
        buffer_save(data_buffer, file);
        var check_buffer = buffer_load(file);
        if (check_buffer >= 0) {
            success = buffer_read(check_buffer, buffer_string) == payload;
            buffer_delete(check_buffer);
        }
    } catch (_error) {}
    buffer_delete(data_buffer);
    if (!success) _data.sequence -= 1;
    return success;
}

function study_clear() {
    for (var slot = 0; slot < 2; slot++) {
        if (file_exists(study_slot(slot))) file_delete(study_slot(slot));
    }
}

function study_summary(_data, _topic = "", _tier = -2) {
    var stats = {started: 0, completed: 0, won: 0, lost: 0, left: 0, first: 0,
        attempts: 0, correct: 0, wrong: 0, completed_attempts: 0, hints: 0,
        unaided: 0, seconds: 0, completed_seconds: 0, stars: 0};
    for (var i = 0; i < array_length(_data.records); i++) {
        var item = _data.records[i];
        if ((_topic != "" && item.topic != _topic) || (_tier != -2 && item.tier != _tier)) continue;
        var count = array_length(item.attempts);
        var hints = array_length(item.hints);
        stats.started++;
        stats.attempts += count;
        stats.hints += hints;
        stats.seconds += item.elapsed;
        stats.stars += item.stars;
        for (var j = 0; j < count; j++) {
            if (item.attempts[j].correct) stats.correct++;
            else stats.wrong++;
        }
        if (item.status == "left") stats.left++;
        if (item.status != "won" && item.status != "lost") continue;
        stats.completed++;
        stats.completed_attempts += count;
        stats.completed_seconds += item.elapsed;
        if (!hints) stats.unaided++;
        if (item.status == "won") {
            stats.won++;
            if (count == 1) stats.first++;
        } else stats.lost++;
    }
    return stats;
}

function study_rate(_numerator, _denominator) {
    return _denominator > 0 ? string(round(100 * _numerator / _denominator)) + "%" : "-";
}

function study_average(_numerator, _denominator) {
    return _denominator > 0 ? string_replace(string_format(_numerator / _denominator, 1, 1), ".", ",") : "-";
}

function study_duration(_seconds) {
    var secs = floor(max(0, _seconds));
    return string(secs div 60) + " min " + string(secs mod 60) + " s";
}

function study_status(_status) {
    switch (_status) {
        case "won": return "Acertou";
        case "lost": return "Sem sucesso";
        case "left": return "Abandonado";
        default: return "Em andamento";
    }
}

function study_tier(_tier) {
    var labels = ["Fácil", "Intermediária", "Difícil"];
    return _tier < 0 ? "Expedição" : labels[_tier];
}

function study_challenge(_level, _reference) {
    var labels = [_level.data1, _level.data2, _level.data3];
    return {facts: labels, label: _level.param_name, unit: _level.unit,
        expected: _reference, target: _level.dist, tolerance: _level.tol,
        rule: _level.easy ? "Distância dentro da margem do alcance previsto."
                         : "Qualquer resposta com impacto ou parada dentro da margem é válida."};
}
