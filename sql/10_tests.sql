SET SERVEROUTPUT ON;

DECLARE
  v_sikeres    NUMBER := 0;
  v_sikertelen NUMBER := 0;

  PROCEDURE eredmeny(p_teszt_nev VARCHAR2, p_siker BOOLEAN) IS
  BEGIN
    IF p_siker THEN
      v_sikeres := v_sikeres + 1;
      DBMS_OUTPUT.PUT_LINE(p_teszt_nev || ': SIKERES');
    ELSE
      v_sikertelen := v_sikertelen + 1;
      DBMS_OUTPUT.PUT_LINE(p_teszt_nev || ': SIKERTELEN');
    END IF;
  END eredmeny;

BEGIN
  -- 1. Megszorítás #1: UQ_KIADAS_ISBN
  DECLARE
    v_szerzo_id szerzo.szerzo_id%TYPE;
    v_mu_id     mu.mu_id%TYPE;
    v_ok        BOOLEAN := FALSE;
  BEGIN
    INSERT INTO szerzo (nev, szuletesi_ev)
    VALUES ('TESZT_UQ_SZERZO', 1970)
    RETURNING szerzo_id INTO v_szerzo_id;

    INSERT INTO mu (szerzo_id, eredeti_cim, megjelenes_eve)
    VALUES (v_szerzo_id, 'TESZT_UQ_MU', 2000)
    RETURNING mu_id INTO v_mu_id;

    INSERT INTO kiadas (mu_id, kiado, kiadas_cime, kiadas_eve, isbn, formatum)
    VALUES (v_mu_id, 'Teszt Kiadó', 'Kiadás 1', 2001, '978-999-00-0001-1', 'PUHATABLAS');

    BEGIN
      INSERT INTO kiadas (mu_id, kiado, kiadas_cime, kiadas_eve, isbn, formatum)
      VALUES (v_mu_id, 'Teszt Kiadó', 'Kiadás 2', 2002, '9789990000011', 'EBOOK');
    EXCEPTION
      WHEN DUP_VAL_ON_INDEX THEN
        v_ok := TRUE;
    END;

    ROLLBACK;
    eredmeny('1. Megszorítás (UQ_KIADAS_ISBN)', v_ok);
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      eredmeny('1. Megszorítás (UQ_KIADAS_ISBN)', FALSE);
  END;

  -- 2. Megszorítás #2: CHK_KIADAS_FORMATUM
  DECLARE
    v_szerzo_id szerzo.szerzo_id%TYPE;
    v_mu_id     mu.mu_id%TYPE;
    v_ok        BOOLEAN := FALSE;
  BEGIN
    INSERT INTO szerzo (nev, szuletesi_ev)
    VALUES ('TESZT_CHK_SZERZO', 1970)
    RETURNING szerzo_id INTO v_szerzo_id;

    INSERT INTO mu (szerzo_id, eredeti_cim, megjelenes_eve)
    VALUES (v_szerzo_id, 'TESZT_CHK_MU', 2000)
    RETURNING mu_id INTO v_mu_id;

    BEGIN
      INSERT INTO kiadas (mu_id, kiado, kiadas_cime, kiadas_eve, isbn, formatum)
      VALUES (v_mu_id, 'Teszt Kiadó', 'Hibás formátum', 2001, '9789990000028', 'KAZETTA');
    EXCEPTION
      WHEN OTHERS THEN
        v_ok := (SQLCODE = -2290);
    END;

    ROLLBACK;
    eredmeny('2. Megszorítás (CHK_KIADAS_FORMATUM)', v_ok);
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      eredmeny('2. Megszorítás (CHK_KIADAS_FORMATUM)', FALSE);
  END;

  -- 3. Audit naplózás (TRG_SZERZO_AIUD)
  DECLARE
    v_szerzo_id szerzo.szerzo_id%TYPE;
    v_i_db      NUMBER;
    v_u_db      NUMBER;
    v_d_db      NUMBER;
  BEGIN
    INSERT INTO szerzo (nev, szuletesi_ev)
    VALUES ('TESZT_AUDIT_SZERZO', 1975)
    RETURNING szerzo_id INTO v_szerzo_id;

    UPDATE szerzo
       SET szuletesi_ev = 1976
     WHERE szerzo_id = v_szerzo_id;

    DELETE FROM szerzo
     WHERE szerzo_id = v_szerzo_id;

    SELECT COUNT(CASE WHEN esemeny_tipus = 'I' THEN 1 END),
           COUNT(CASE WHEN esemeny_tipus = 'U' THEN 1 END),
           COUNT(CASE WHEN esemeny_tipus = 'D' THEN 1 END)
      INTO v_i_db, v_u_db, v_d_db
      FROM audit_naplo
     WHERE erintett_tabla = 'SZERZO'
       AND rekord_id = v_szerzo_id;

    ROLLBACK;
    eredmeny('3. Audit naplózás (TRG_SZERZO_AIUD)',
             v_i_db = 1 AND v_u_db = 1 AND v_d_db = 1);
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      eredmeny('3. Audit naplózás (TRG_SZERZO_AIUD)', FALSE);
  END;

  -- 4. Hibanaplózás (PKG_NAPLO.hiba_naplozas)
  DECLARE
    v_mu_id       mu.mu_id%TYPE;
    v_kiadas_id   kiadas.kiadas_id%TYPE;
    v_hiba_elotte NUMBER;
    v_hiba_utana  NUMBER;
  BEGIN
    SELECT COUNT(*)
      INTO v_hiba_elotte
      FROM hiba_naplo
     WHERE api = 'PKG_KONYVGYUJTEMENY.UJ_KIADAS_HOZZAADASA';

    pkg_konyvgyujtemeny.uj_konyv_felvetele(
      p_szerzo_nev     => 'TESZT_HIBA_SZERZO',
      p_szuletesi_ev   => 1970,
      p_eredeti_cim    => 'TESZT_HIBA_MU',
      p_megjelenes_eve => 2000,
      p_mu_id          => v_mu_id
    );

    BEGIN
      pkg_konyvgyujtemeny.uj_kiadas_hozzaadasa(
        p_mu_id       => v_mu_id,
        p_kiado       => 'Teszt Kiadó',
        p_kiadas_cime => 'Hibás formátumú kiadás',
        p_kiadas_eve  => 2005,
        p_isbn        => '978-999-00-0004-2',
        p_formatum    => 'KAZETTA',
        p_kiadas_id   => v_kiadas_id
      );
    EXCEPTION
      WHEN OTHERS THEN
        NULL;
    END;

    ROLLBACK;

    SELECT COUNT(*)
      INTO v_hiba_utana
      FROM hiba_naplo
     WHERE api = 'PKG_KONYVGYUJTEMENY.UJ_KIADAS_HOZZAADASA';

    eredmeny('4. Hibanaplózás (HIBA_NAPLO)', v_hiba_utana = v_hiba_elotte + 1);
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      eredmeny('4. Hibanaplózás (HIBA_NAPLO)', FALSE);
  END;

  -- 5. ISBN és formátum tisztítás (TRG_KIADAS_BIU)
  DECLARE
    v_mu_id     mu.mu_id%TYPE;
    v_kiadas_id kiadas.kiadas_id%TYPE;
    v_isbn_ins  kiadas.isbn%TYPE;
    v_fmt_ins   kiadas.formatum%TYPE;
    v_isbn_upd  kiadas.isbn%TYPE;
    v_fmt_upd   kiadas.formatum%TYPE;
  BEGIN
    pkg_konyvgyujtemeny.uj_konyv_felvetele(
      p_szerzo_nev     => 'TESZT_TISZTITAS_SZERZO',
      p_szuletesi_ev   => 1970,
      p_eredeti_cim    => 'TESZT_TISZTITAS_MU',
      p_megjelenes_eve => 2000,
      p_mu_id          => v_mu_id
    );

    pkg_konyvgyujtemeny.uj_kiadas_hozzaadasa(
      p_mu_id       => v_mu_id,
      p_kiado       => 'Teszt Kiadó',
      p_kiadas_cime => 'Tisztítás teszt',
      p_kiadas_eve  => 2010,
      p_isbn        => ' 978-999-00-0005-x ',
      p_formatum    => '  puhatablas ',
      p_kiadas_id   => v_kiadas_id
    );

    SELECT isbn, formatum
      INTO v_isbn_ins, v_fmt_ins
      FROM kiadas
     WHERE kiadas_id = v_kiadas_id;

    pkg_konyvgyujtemeny.kiadas_modositasa(
      p_kiadas_id => v_kiadas_id,
      p_isbn      => ' 978-999-00-0006-7 ',
      p_formatum  => '  ebook '
    );

    SELECT isbn, formatum
      INTO v_isbn_upd, v_fmt_upd
      FROM kiadas
     WHERE kiadas_id = v_kiadas_id;

    ROLLBACK;
    eredmeny('5. ISBN és formátum tisztítás (TRG_KIADAS_BIU)',
             v_isbn_ins = '978999000005X' AND v_fmt_ins = 'PUHATABLAS' AND
             v_isbn_upd = '9789990000067' AND v_fmt_upd = 'EBOOK');
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      eredmeny('5. ISBN és formátum tisztítás (TRG_KIADAS_BIU)', FALSE);
  END;

  -- 6. Exception #1: e_nem_talalhato (-20001)
  DECLARE
    v_adatlap t_konyv_rekord;
    v_ok      BOOLEAN := FALSE;
  BEGIN
    BEGIN
      v_adatlap := pkg_konyvgyujtemeny.get_peldany_adatlap(-999);
    EXCEPTION
      WHEN pkg_naplo.e_nem_talalhato THEN
        v_ok := TRUE;
    END;

    ROLLBACK;
    eredmeny('6. Exception (e_nem_talalhato)', v_ok);
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      eredmeny('6. Exception (e_nem_talalhato)', FALSE);
  END;

  -- 7. Exception #2: e_torles_tiltva (-20002)
  DECLARE
    v_szerzo_id szerzo.szerzo_id%TYPE;
    v_mu_id     mu.mu_id%TYPE;
    v_ok        BOOLEAN := FALSE;
  BEGIN
    pkg_konyvgyujtemeny.uj_konyv_felvetele(
      p_szerzo_nev     => 'TESZT_EXC_TORLES_SZERZO',
      p_szuletesi_ev   => 1970,
      p_eredeti_cim    => 'TESZT_EXC_TORLES_MU',
      p_megjelenes_eve => 2000,
      p_mu_id          => v_mu_id
    );

    SELECT szerzo_id
      INTO v_szerzo_id
      FROM mu
     WHERE mu_id = v_mu_id;

    BEGIN
      pkg_konyvgyujtemeny.szerzo_torlese(
        p_szerzo_id  => v_szerzo_id,
        p_kaszkadolt => 0
      );
    EXCEPTION
      WHEN pkg_naplo.e_torles_tiltva THEN
        v_ok := TRUE;
    END;

    ROLLBACK;
    eredmeny('7. Exception (e_torles_tiltva)', v_ok);
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      eredmeny('7. Exception (e_torles_tiltva)', FALSE);
  END;

  -- 8. Exception #3: e_ervenytelen_ev (-20003)
  DECLARE
    v_mu_id mu.mu_id%TYPE;
    v_ok    BOOLEAN := FALSE;
  BEGIN
    BEGIN
      pkg_konyvgyujtemeny.uj_konyv_felvetele(
        p_szerzo_nev     => 'TESZT_EXC_EV_SZERZO',
        p_szuletesi_ev   => 1980,
        p_eredeti_cim    => 'TESZT_EXC_EV_MU',
        p_megjelenes_eve => 1970,
        p_mu_id          => v_mu_id
      );
    EXCEPTION
      WHEN pkg_naplo.e_ervenytelen_ev THEN
        v_ok := TRUE;
    END;

    ROLLBACK;
    eredmeny('8. Exception (e_ervenytelen_ev)', v_ok);
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      eredmeny('8. Exception (e_ervenytelen_ev)', FALSE);
  END;

  -- 9. CRUD #1: CREATE
  DECLARE
    v_mu_id     mu.mu_id%TYPE;
    v_kiadas_id kiadas.kiadas_id%TYPE;
    v_db        NUMBER;
  BEGIN
    pkg_konyvgyujtemeny.uj_konyv_felvetele(
      p_szerzo_nev     => 'TESZT_CRUD_CREATE_SZERZO',
      p_szuletesi_ev   => 1980,
      p_eredeti_cim    => 'Teszt Create Mű',
      p_megjelenes_eve => 2010,
      p_mu_id          => v_mu_id
    );

    pkg_konyvgyujtemeny.uj_kiadas_hozzaadasa(
      p_mu_id       => v_mu_id,
      p_kiado       => 'Teszt Kiadó',
      p_kiadas_cime => 'Teszt Create Kiadás',
      p_kiadas_eve  => 2015,
      p_isbn        => '978-999-00-0009-8',
      p_formatum    => 'KEMENYTABLAS',
      p_kiadas_id   => v_kiadas_id
    );

    pkg_konyvgyujtemeny.uj_peldany_hozzaadasa(
      p_kiadas_id  => v_kiadas_id,
      p_megjegyzes => 'Create teszt példány'
    );

    SELECT COUNT(*)
      INTO v_db
      FROM peldany
     WHERE kiadas_id = v_kiadas_id
       AND megjegyzes = 'Create teszt példány';

    ROLLBACK;
    eredmeny('9. CRUD (CREATE)',
             v_mu_id IS NOT NULL AND v_kiadas_id IS NOT NULL AND v_db = 1);
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      eredmeny('9. CRUD (CREATE)', FALSE);
  END;

  -- 10. CRUD #2: READ
  DECLARE
    v_mu_id      mu.mu_id%TYPE;
    v_kiadas_id  kiadas.kiadas_id%TYPE;
    v_peldany_id peldany.peldany_id%TYPE;
    v_adatlap    t_konyv_rekord;
    v_kiadasok   t_konyv_l;
    v_db         NUMBER;
  BEGIN
    pkg_konyvgyujtemeny.uj_konyv_felvetele(
      p_szerzo_nev     => 'TESZT_CRUD_READ_SZERZO',
      p_szuletesi_ev   => 1978,
      p_eredeti_cim    => 'Teszt Read Mű',
      p_megjelenes_eve => 2011,
      p_mu_id          => v_mu_id
    );

    pkg_konyvgyujtemeny.uj_kiadas_hozzaadasa(
      p_mu_id       => v_mu_id,
      p_kiado       => 'Teszt Kiadó',
      p_kiadas_cime => 'Teszt Read Kiadás',
      p_kiadas_eve  => 2016,
      p_isbn        => '978-999-00-0010-4',
      p_formatum    => 'EBOOK',
      p_kiadas_id   => v_kiadas_id
    );

    pkg_konyvgyujtemeny.uj_peldany_hozzaadasa(
      p_kiadas_id  => v_kiadas_id,
      p_megjegyzes => 'Read teszt példány'
    );

    SELECT peldany_id
      INTO v_peldany_id
      FROM peldany
     WHERE kiadas_id = v_kiadas_id;

    v_adatlap  := pkg_konyvgyujtemeny.get_peldany_adatlap(v_peldany_id);
    v_kiadasok := pkg_konyvgyujtemeny.get_mu_kiadasai(v_mu_id);
    v_db       := pkg_konyvgyujtemeny.get_hany_peldany(v_mu_id);

    ROLLBACK;
    eredmeny('10. CRUD (READ)',
             v_adatlap.szerzo_nev = 'TESZT_CRUD_READ_SZERZO' AND
             v_adatlap.eredeti_cim = 'Teszt Read Mű' AND
             v_adatlap.formatum = 'EBOOK' AND
             v_adatlap.megjegyzes = 'Read teszt példány' AND
             v_kiadasok.COUNT = 1 AND
             v_db = 1);
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      eredmeny('10. CRUD (READ)', FALSE);
  END;

  -- 11. CRUD #3: UPDATE
  DECLARE
    v_mu_id          mu.mu_id%TYPE;
    v_kiadas_id      kiadas.kiadas_id%TYPE;
    v_peldany_id     peldany.peldany_id%TYPE;
    v_eredeti_cim    mu.eredeti_cim%TYPE;
    v_megjelenes_eve mu.megjelenes_eve%TYPE;
    v_megjegyzes     peldany.megjegyzes%TYPE;
  BEGIN
    pkg_konyvgyujtemeny.uj_konyv_felvetele(
      p_szerzo_nev     => 'TESZT_CRUD_UPD_SZERZO',
      p_szuletesi_ev   => 1975,
      p_eredeti_cim    => 'Régi Cím',
      p_megjelenes_eve => 2010,
      p_mu_id          => v_mu_id
    );

    pkg_konyvgyujtemeny.uj_kiadas_hozzaadasa(
      p_mu_id       => v_mu_id,
      p_kiado       => 'Teszt Kiadó',
      p_kiadas_cime => 'Teszt Update Kiadás',
      p_kiadas_eve  => 2015,
      p_isbn        => '978-999-00-0011-1',
      p_formatum    => 'PUHATABLAS',
      p_kiadas_id   => v_kiadas_id
    );

    pkg_konyvgyujtemeny.uj_peldany_hozzaadasa(
      p_kiadas_id  => v_kiadas_id,
      p_megjegyzes => 'Régi megjegyzés'
    );

    SELECT peldany_id
      INTO v_peldany_id
      FROM peldany
     WHERE kiadas_id = v_kiadas_id;

    pkg_konyvgyujtemeny.mu_modositasa(
      p_mu_id          => v_mu_id,
      p_eredeti_cim    => 'Frissített Cím',
      p_megjelenes_eve => 2012
    );

    pkg_konyvgyujtemeny.peldany_modositasa(
      p_peldany_id => v_peldany_id,
      p_megjegyzes => 'Frissített megjegyzés'
    );

    SELECT eredeti_cim, megjelenes_eve
      INTO v_eredeti_cim, v_megjelenes_eve
      FROM mu
     WHERE mu_id = v_mu_id;

    SELECT megjegyzes
      INTO v_megjegyzes
      FROM peldany
     WHERE peldany_id = v_peldany_id;

    ROLLBACK;
    eredmeny('11. CRUD (UPDATE)',
             v_eredeti_cim = 'Frissített Cím' AND
             v_megjelenes_eve = 2012 AND
             v_megjegyzes = 'Frissített megjegyzés');
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      eredmeny('11. CRUD (UPDATE)', FALSE);
  END;

  -- 12. CRUD #4: DELETE
  DECLARE
    v_szerzo_id  szerzo.szerzo_id%TYPE;
    v_mu_id      mu.mu_id%TYPE;
    v_kiadas_id  kiadas.kiadas_id%TYPE;
    v_szerzo_db  NUMBER;
    v_mu_db      NUMBER;
    v_kiadas_db  NUMBER;
    v_peldany_db NUMBER;
  BEGIN
    pkg_konyvgyujtemeny.uj_konyv_felvetele(
      p_szerzo_nev     => 'TESZT_CRUD_DEL_SZERZO',
      p_szuletesi_ev   => 1975,
      p_eredeti_cim    => 'Törlendő Mű',
      p_megjelenes_eve => 2010,
      p_mu_id          => v_mu_id
    );

    SELECT szerzo_id
      INTO v_szerzo_id
      FROM mu
     WHERE mu_id = v_mu_id;

    pkg_konyvgyujtemeny.uj_kiadas_hozzaadasa(
      p_mu_id       => v_mu_id,
      p_kiado       => 'Teszt Kiadó',
      p_kiadas_cime => 'Törlendő Kiadás',
      p_kiadas_eve  => 2015,
      p_isbn        => '978-999-00-0012-8',
      p_formatum    => 'HANGOSKONYV',
      p_kiadas_id   => v_kiadas_id
    );

    pkg_konyvgyujtemeny.uj_peldany_hozzaadasa(
      p_kiadas_id  => v_kiadas_id,
      p_megjegyzes => 'Törlendő példány'
    );

    pkg_konyvgyujtemeny.szerzo_torlese(
      p_szerzo_id  => v_szerzo_id,
      p_kaszkadolt => 1
    );

    SELECT COUNT(*) INTO v_szerzo_db  FROM szerzo  WHERE szerzo_id = v_szerzo_id;
    SELECT COUNT(*) INTO v_mu_db      FROM mu      WHERE mu_id = v_mu_id;
    SELECT COUNT(*) INTO v_kiadas_db  FROM kiadas  WHERE kiadas_id = v_kiadas_id;
    SELECT COUNT(*) INTO v_peldany_db FROM peldany WHERE kiadas_id = v_kiadas_id;

    ROLLBACK;
    eredmeny('12. CRUD (DELETE)',
             v_szerzo_db = 0 AND v_mu_db = 0 AND v_kiadas_db = 0 AND v_peldany_db = 0);
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      eredmeny('12. CRUD (DELETE)', FALSE);
  END;

  -- 13. Nézet: V_SZERZO_STATISZTIKA
  DECLARE
    v_szerzo_id  szerzo.szerzo_id%TYPE;
    v_mu_id_1    mu.mu_id%TYPE;
    v_mu_id_2    mu.mu_id%TYPE;
    v_kiadas_id  kiadas.kiadas_id%TYPE;
    v_mu_db      NUMBER;
    v_peldany_db NUMBER;
  BEGIN
    pkg_konyvgyujtemeny.uj_konyv_felvetele(
      p_szerzo_nev     => 'TESZT_VIEW_SZERZO',
      p_szuletesi_ev   => 1960,
      p_eredeti_cim    => 'Nézet Teszt Mű 1',
      p_megjelenes_eve => 1990,
      p_mu_id          => v_mu_id_1
    );

    pkg_konyvgyujtemeny.uj_kiadas_hozzaadasa(
      p_mu_id       => v_mu_id_1,
      p_kiado       => 'Teszt Kiadó',
      p_kiadas_cime => 'Nézet Teszt Kiadás',
      p_kiadas_eve  => 2000,
      p_isbn        => '978-999-00-0013-5',
      p_formatum    => 'KEMENYTABLAS',
      p_kiadas_id   => v_kiadas_id
    );

    pkg_konyvgyujtemeny.uj_peldany_hozzaadasa(v_kiadas_id, '1. példány');
    pkg_konyvgyujtemeny.uj_peldany_hozzaadasa(v_kiadas_id, '2. példány');

    pkg_konyvgyujtemeny.uj_konyv_felvetele(
      p_szerzo_nev     => 'TESZT_VIEW_SZERZO',
      p_szuletesi_ev   => 1960,
      p_eredeti_cim    => 'Nézet Teszt Mű 2',
      p_megjelenes_eve => 1995,
      p_mu_id          => v_mu_id_2
    );

    SELECT szerzo_id
      INTO v_szerzo_id
      FROM mu
     WHERE mu_id = v_mu_id_1;

    SELECT birtokolt_mu_szam, osszes_peldany_szam
      INTO v_mu_db, v_peldany_db
      FROM v_szerzo_statisztika
     WHERE szerzo_id = v_szerzo_id;

    ROLLBACK;
    eredmeny('13. Nézet (V_SZERZO_STATISZTIKA)', v_mu_db = 1 AND v_peldany_db = 2);
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      eredmeny('13. Nézet (V_SZERZO_STATISZTIKA)', FALSE);
  END;

  -- 14. Job: JOB_NAPLO_TISZTITAS
  DECLARE
    v_regi_hiba_id hiba_naplo.hiba_naplo_id%TYPE;
    v_regi_maradt  NUMBER;
    v_friss_elotte NUMBER;
    v_friss_utana  NUMBER;
  BEGIN
    SELECT COUNT(*)
      INTO v_friss_elotte
      FROM hiba_naplo
     WHERE idopont >= CAST(SYSTIMESTAMP AS TIMESTAMP) - NUMTODSINTERVAL(1, 'DAY');

    INSERT INTO hiba_naplo (idopont, uzenet, parameterek, api)
    VALUES (
      CAST(SYSTIMESTAMP AS TIMESTAMP) - NUMTODSINTERVAL(40, 'DAY'),
      'TESZT: 30 napnál régebbi hibanapló bejegyzés',
      'teszt=1',
      'TEST.JOB_NAPLO_TISZTITAS'
    )
    RETURNING hiba_naplo_id INTO v_regi_hiba_id;
    COMMIT;

    DBMS_SCHEDULER.RUN_JOB(
      job_name            => 'JOB_NAPLO_TISZTITAS',
      use_current_session => TRUE
    );

    SELECT COUNT(*)
      INTO v_regi_maradt
      FROM hiba_naplo
     WHERE hiba_naplo_id = v_regi_hiba_id;

    SELECT COUNT(*)
      INTO v_friss_utana
      FROM hiba_naplo
     WHERE idopont >= CAST(SYSTIMESTAMP AS TIMESTAMP) - NUMTODSINTERVAL(1, 'DAY');

    ROLLBACK;
    eredmeny('14. Job (JOB_NAPLO_TISZTITAS)',
             v_regi_maradt = 0 AND v_friss_utana = v_friss_elotte);
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      eredmeny('14. Job (JOB_NAPLO_TISZTITAS)', FALSE);
  END;

  DBMS_OUTPUT.PUT_LINE('Sikeres: ' || v_sikeres || ', Sikertelen: ' || v_sikertelen);
END;
/
