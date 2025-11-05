glue.start_job_run(
    JobName="meu-job",
    Arguments={
        "--batch_id": batch_id,
        "--source": source,
        "--timestamp_execucao": timestamp_execucao,
        "--filter_contrato_numero": filter_contrato_numero,
        "--limit_registros": limit_registros,
        "--offset_registros": offset_registros,
        "--intervalo_data_inicio": intervalo_data_inicio,
        "--intervalo_data_fim": intervalo_data_fim,
        "--dry_run": dry_run,
        "--force_reprocess": force_reprocess,
        "--log_level": log_level,
        "--job_timeout_minutes": job_timeout_minutes
    }
)


