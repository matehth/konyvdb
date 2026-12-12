DECLARE
  v_count NUMBER;
BEGIN
  SELECT COUNT(*)
    INTO v_count
    FROM user_scheduler_jobs
   WHERE job_name = 'JOB_NAPLO_TISZTITAS';

  IF v_count = 1
  THEN
    DBMS_SCHEDULER.DROP_JOB(job_name => 'JOB_NAPLO_TISZTITAS',
                            force    => TRUE);
  END IF;
END;
/

BEGIN
  DBMS_SCHEDULER.CREATE_JOB(
    job_name        => 'JOB_NAPLO_TISZTITAS',
    job_type        => 'PLSQL_BLOCK',
    job_action      => 'BEGIN pkg_naplo.hiba_naplo_tisztitas(30); END;',
    start_date      => SYSTIMESTAMP,
    repeat_interval => 'FREQ=WEEKLY; BYDAY=SUN; BYHOUR=3; BYMINUTE=0; BYSECOND=0',
    enabled         => TRUE,
    comments        => 'Hetente törli a 30 napnál régebbi bejegyzéseket a HIBA_NAPLO táblából.'
  );
END;
/
