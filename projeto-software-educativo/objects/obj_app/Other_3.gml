/// Preserva os dados se o sistema encerrar a janela diretamente.
if (!study_normal_exit && is_undefined(recovery_data)) {
    if (learning.revision == learning.saved_revision) study_clear();
    else study_checkpoint(learning);
}
