// A sessão de aprendizagem reúne os registros usados para recuperar as estrelas da sessão.
function study_new() {
    var started = date_current_datetime();
    return {schema: 1, token: string(floor(started * 86400)) + "-" + string(irandom(999999999)),
        started: started, elapsed: 0, revision: 0, saved_revision: -1, sequence: 0, records: []};
}

// Converte a submissão pendente em exatamente um registro, inclusive após interrupção.
function study_commit_pending(_item) {
    var pending = _item[$ "pending"];
    if (_item.status != "open" || !is_struct(pending)) return false;
    var count = array_length(_item.attempts);
    if (count >= 3) return false;
    var before = count > 0 ? _item.attempts[count - 1].total_seconds : 0;
    var selected_hints = [];
    for (var i = 0; i < array_length(_item.hints); i++) {
        var hint = _item.hints[i];
        if (hint.trial == count + 1) array_push(selected_hints, hint.category);
    }
    array_push(_item.attempts, {challenge: pending.challenge, answer: pending.answer,
        landing: pending.landing, error: pending.error, correct: pending.correct,
        total_seconds: _item.elapsed, elapsed: max(0, _item.elapsed - before), hints: selected_hints});
    _item.pending = false;
    count++;
    _item.needs_retry = !pending.correct && count < 3;
    if (pending.correct || count >= 3) {
        _item.status = pending.correct ? "won" : "lost";
        _item.stars = pending.correct ? 4 - count : 0;
    }
    return true;
}

function study_level_valid(_item) {
    if (!is_struct(_item) || !is_real(_item[$ "type"]) || _item.type < 0 || _item.type > 2
        || floor(_item.type) != _item.type || !is_bool(_item[$ "easy"])) return false;
    var numeric = ["tol", "ppm", "dist", "pstart", "pmin", "pmax", "coarse", "fine", "dec"];
    for (var i = 0; i < array_length(numeric); i++) {
        if (!is_real(_item[$ numeric[i]])) return false;
    }
    if (_item.ppm <= 0 || _item.tol < 0 || _item.pmin > _item.pmax
        || _item.pstart < _item.pmin || _item.pstart > _item.pmax || _item.dist <= 0) return false;
    if (_item.type < 2 && (!is_real(_item[$ "H"]) || _item.H <= 0 || !is_real(_item[$ "wind"]))) return false;
    if (_item.type != 1 && (!is_real(_item[$ "v0"]) || _item.v0 <= 0)) return false;
    if (_item.type == 0 && (!is_real(_item[$ "solution"]) || !is_real(_item[$ "reach"]))) return false;
    var labels = ["title", "param_name", "unit", "objective", "data1", "data2", "data3"];
    for (var i = 0; i < array_length(labels); i++) {
        if (!is_string(_item[$ labels[i]])) return false;
    }
    return true;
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
        // Checkpoints da versão anterior continuam legíveis, sem inventar estados de exercício.
        if (!is_undefined(item[$ "resume_levels"])) {
            if (!is_array(item.resume_levels) || array_length(item.resume_levels) != (item.tier < 0 ? 6 : 1)
                || !is_real(item[$ "resume_index"]) || floor(item.resume_index) != item.resume_index
                || item.resume_index < 0 || item.resume_index >= array_length(item.resume_levels)
                || !is_real(item[$ "resume_points"]) || !is_bool(item[$ "needs_retry"])
                || array_length(item.attempts) > 3) return false;
            for (var n = 0; n < array_length(item.resume_levels); n++) {
                if (!study_level_valid(item.resume_levels[n])) return false;
            }
            var pending = item[$ "pending"];
            if (is_struct(pending)) {
                if (status != "open" || array_length(item.attempts) >= 3
                    || !is_struct(pending[$ "challenge"]) || !is_real(pending[$ "answer"])
                    || !is_real(pending[$ "landing"]) || !is_real(pending[$ "error"])
                    || !is_bool(pending[$ "correct"])) return false;
            } else if (!is_bool(pending) || pending) return false;
        }
        for (var j = 0; j < array_length(item.attempts); j++) {
            var trial = item.attempts[j];
            if (!is_struct(trial) || !is_bool(trial[$ "correct"]) || !is_struct(trial[$ "challenge"])
                || !is_real(trial[$ "answer"]) || !is_real(trial[$ "landing"])
                || !is_real(trial[$ "error"]) || !is_real(trial[$ "elapsed"]) || !is_real(trial[$ "total_seconds"])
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
