CREATE OR REPLACE PACKAGE pkg_konyvgyujtemeny IS

  PROCEDURE uj_konyv_felvetele(p_szerzo_nev     VARCHAR2
                              ,p_szuletesi_ev   NUMBER DEFAULT NULL
                              ,p_eredeti_cim    VARCHAR2
                              ,p_megjelenes_eve NUMBER DEFAULT NULL
                              ,p_mu_id          OUT NUMBER);

  PROCEDURE uj_kiadas_hozzaadasa(p_mu_id       NUMBER
                                ,p_kiado       VARCHAR2
                                ,p_kiadas_cime VARCHAR2
                                ,p_kiadas_eve  NUMBER
                                ,p_isbn        VARCHAR2
                                ,p_formatum    VARCHAR2 DEFAULT 'PUHATABLAS'
                                ,p_kiadas_id   OUT NUMBER);

  PROCEDURE uj_peldany_hozzaadasa(p_kiadas_id  NUMBER
                                 ,p_megjegyzes VARCHAR2 DEFAULT NULL);

  FUNCTION get_peldany_adatlap(p_peldany_id NUMBER) RETURN t_konyv_rekord;

  FUNCTION get_mu_kiadasai(p_mu_id NUMBER) RETURN t_konyv_l;

  FUNCTION get_hany_peldany(p_mu_id NUMBER) RETURN NUMBER;

  PROCEDURE szerzo_modositasa(p_szerzo_id    NUMBER
                             ,p_nev          VARCHAR2 DEFAULT NULL
                             ,p_szuletesi_ev NUMBER DEFAULT NULL);

  PROCEDURE mu_modositasa(p_mu_id          NUMBER
                         ,p_eredeti_cim    VARCHAR2 DEFAULT NULL
                         ,p_megjelenes_eve NUMBER DEFAULT NULL);

  PROCEDURE kiadas_modositasa(p_kiadas_id   NUMBER
                             ,p_kiado       VARCHAR2 DEFAULT NULL
                             ,p_kiadas_cime VARCHAR2 DEFAULT NULL
                             ,p_kiadas_eve  NUMBER DEFAULT NULL
                             ,p_isbn        VARCHAR2 DEFAULT NULL
                             ,p_formatum    VARCHAR2 DEFAULT NULL);

  PROCEDURE peldany_modositasa(p_peldany_id NUMBER
                              ,p_megjegyzes VARCHAR2);

  PROCEDURE szerzo_torlese(p_szerzo_id  NUMBER
                          ,p_kaszkadolt NUMBER DEFAULT 0);

  PROCEDURE mu_torlese(p_mu_id      NUMBER
                      ,p_kaszkadolt NUMBER DEFAULT 0);

  PROCEDURE kiadas_torlese(p_kiadas_id  NUMBER
                          ,p_kaszkadolt NUMBER DEFAULT 0);

  PROCEDURE peldany_torlese(p_peldany_id NUMBER);

END pkg_konyvgyujtemeny;
/

CREATE OR REPLACE PACKAGE BODY pkg_konyvgyujtemeny IS

  gc_pkg_name CONSTANT VARCHAR2(30) := 'PKG_KONYVGYUJTEMENY';

  PROCEDURE validal_nem_jovobeli_ev(p_ev       NUMBER
                                   ,p_mezo_nev VARCHAR2) IS
  BEGIN
    IF p_ev IS NOT NULL
       AND p_ev > extract(YEAR FROM SYSDATE)
    THEN
      raise_application_error(pkg_naplo.gc_ervenytelen_ev,
                              p_mezo_nev || ' (' || p_ev ||
                              ') nem lehet jövőbeli.');
    END IF;
  END validal_nem_jovobeli_ev;

  PROCEDURE validal_szerzo_mu_ev(p_szuletesi_ev   NUMBER
                                ,p_megjelenes_eve NUMBER) IS
  BEGIN
    IF p_szuletesi_ev IS NOT NULL
       AND p_megjelenes_eve IS NOT NULL
       AND p_megjelenes_eve < p_szuletesi_ev
    THEN
      raise_application_error(pkg_naplo.gc_ervenytelen_ev,
                              'A mű megjelenési éve (' || p_megjelenes_eve ||
                              ') nem lehet korábbi a szerző születési événél (' ||
                              p_szuletesi_ev || ').');
    END IF;
  END validal_szerzo_mu_ev;

  PROCEDURE validal_szerzo_min_mu_ev(p_szerzo_id    NUMBER
                                    ,p_szuletesi_ev NUMBER) IS
    v_min_megjelenes_ev mu.megjelenes_eve%TYPE;
  BEGIN
    IF p_szuletesi_ev IS NULL
    THEN
      RETURN;
    END IF;
  
    SELECT MIN(m.megjelenes_eve)
      INTO v_min_megjelenes_ev
      FROM mu m
     WHERE m.szerzo_id = p_szerzo_id;
  
    IF v_min_megjelenes_ev IS NOT NULL
       AND p_szuletesi_ev > v_min_megjelenes_ev
    THEN
      raise_application_error(pkg_naplo.gc_ervenytelen_ev,
                              'A szerző születési éve (' || p_szuletesi_ev ||
                              ') nem lehet későbbi a legkorábbi műve megjelenési événél (' ||
                              v_min_megjelenes_ev || ').');
    END IF;
  END validal_szerzo_min_mu_ev;

  PROCEDURE validal_mu_kiadas_ev(p_megjelenes_eve NUMBER
                                ,p_kiadas_eve     NUMBER) IS
  BEGIN
    IF p_megjelenes_eve IS NOT NULL
       AND p_kiadas_eve IS NOT NULL
       AND p_kiadas_eve < p_megjelenes_eve
    THEN
      raise_application_error(pkg_naplo.gc_ervenytelen_ev,
                              'A kiadás éve (' || p_kiadas_eve ||
                              ') nem lehet korábbi a mű eredeti megjelenési événél (' ||
                              p_megjelenes_eve || ').');
    END IF;
  END validal_mu_kiadas_ev;

  PROCEDURE validal_mu_min_kiadas_ev(p_mu_id          NUMBER
                                    ,p_megjelenes_eve NUMBER) IS
    v_min_kiadas_eve kiadas.kiadas_eve%TYPE;
  BEGIN
    IF p_megjelenes_eve IS NULL
    THEN
      RETURN;
    END IF;
  
    SELECT MIN(k.kiadas_eve)
      INTO v_min_kiadas_eve
      FROM kiadas k
     WHERE k.mu_id = p_mu_id;
  
    IF v_min_kiadas_eve IS NOT NULL
       AND p_megjelenes_eve > v_min_kiadas_eve
    THEN
      raise_application_error(pkg_naplo.gc_ervenytelen_ev,
                              'A mű megjelenési éve (' || p_megjelenes_eve ||
                              ') nem lehet későbbi a legkorábbi kiadása événél (' ||
                              v_min_kiadas_eve || ').');
    END IF;
  END validal_mu_min_kiadas_ev;

  PROCEDURE uj_konyv_felvetele(p_szerzo_nev     VARCHAR2
                              ,p_szuletesi_ev   NUMBER DEFAULT NULL
                              ,p_eredeti_cim    VARCHAR2
                              ,p_megjelenes_eve NUMBER DEFAULT NULL
                              ,p_mu_id          OUT NUMBER) IS
    c_proc_name CONSTANT VARCHAR2(30) := 'UJ_KONYV_FELVETELE';
    v_szerzo_id           szerzo.szerzo_id%TYPE;
    v_szerzo_szuletesi_ev szerzo.szuletesi_ev%TYPE;
  BEGIN
    validal_nem_jovobeli_ev(p_megjelenes_eve, 'A mű megjelenési éve');
  
    BEGIN
      SELECT szerzo_id
            ,szuletesi_ev
        INTO v_szerzo_id
            ,v_szerzo_szuletesi_ev
        FROM szerzo
       WHERE lower(TRIM(nev)) = lower(TRIM(p_szerzo_nev))
         AND rownum = 1;
    EXCEPTION
      WHEN no_data_found THEN
        v_szerzo_id           := NULL;
        v_szerzo_szuletesi_ev := p_szuletesi_ev;
    END;
  
    IF v_szerzo_id IS NULL
    THEN
      validal_nem_jovobeli_ev(p_szuletesi_ev, 'A szerző születési éve');
    END IF;
  
    validal_szerzo_mu_ev(v_szerzo_szuletesi_ev, p_megjelenes_eve);
  
    IF v_szerzo_id IS NULL
    THEN
      INSERT INTO szerzo
        (nev
        ,szuletesi_ev)
      VALUES
        (p_szerzo_nev
        ,p_szuletesi_ev)
      RETURNING szerzo_id INTO v_szerzo_id;
    END IF;
  
    INSERT INTO mu
      (szerzo_id
      ,eredeti_cim
      ,megjelenes_eve)
    VALUES
      (v_szerzo_id
      ,p_eredeti_cim
      ,p_megjelenes_eve)
    RETURNING mu_id INTO p_mu_id;
  
  EXCEPTION
    WHEN pkg_naplo.e_ervenytelen_ev THEN
      RAISE;
    WHEN OTHERS THEN
      pkg_naplo.hiba_naplozas(p_uzenet      => SQLERRM,
                              p_parameterek => 'p_szerzo_nev=' ||
                                               nvl(p_szerzo_nev, 'NULL') ||
                                               ', p_szuletesi_ev=' ||
                                               nvl(to_char(p_szuletesi_ev),
                                                   'NULL') ||
                                               ', p_eredeti_cim=' ||
                                               nvl(p_eredeti_cim, 'NULL') ||
                                               ', p_megjelenes_eve=' ||
                                               nvl(to_char(p_megjelenes_eve),
                                                   'NULL'),
                              p_api         => gc_pkg_name || '.' ||
                                               c_proc_name);
      RAISE;
  END uj_konyv_felvetele;

  PROCEDURE uj_kiadas_hozzaadasa(p_mu_id       NUMBER
                                ,p_kiado       VARCHAR2
                                ,p_kiadas_cime VARCHAR2
                                ,p_kiadas_eve  NUMBER
                                ,p_isbn        VARCHAR2
                                ,p_formatum    VARCHAR2 DEFAULT 'PUHATABLAS'
                                ,p_kiadas_id   OUT NUMBER) IS
    c_proc_name CONSTANT VARCHAR2(30) := 'UJ_KIADAS_HOZZAADASA';
    v_mu_megjelenes_eve mu.megjelenes_eve%TYPE;
  BEGIN
    BEGIN
      SELECT m.megjelenes_eve
        INTO v_mu_megjelenes_eve
        FROM mu m
       WHERE m.mu_id = p_mu_id;
    EXCEPTION
      WHEN no_data_found THEN
        raise_application_error(pkg_naplo.gc_nem_talalhato,
                                'A megadott azonosítójú (' || p_mu_id ||
                                ') mű nem található.');
    END;
  
    validal_nem_jovobeli_ev(p_kiadas_eve, 'A kiadás éve');
    validal_mu_kiadas_ev(v_mu_megjelenes_eve, p_kiadas_eve);
  
    INSERT INTO kiadas
      (mu_id
      ,kiado
      ,kiadas_cime
      ,kiadas_eve
      ,isbn
      ,formatum)
    VALUES
      (p_mu_id
      ,p_kiado
      ,p_kiadas_cime
      ,p_kiadas_eve
      ,p_isbn
      ,p_formatum)
    RETURNING kiadas_id INTO p_kiadas_id;
  EXCEPTION
    WHEN pkg_naplo.e_nem_talalhato
         OR pkg_naplo.e_ervenytelen_ev THEN
      RAISE;
    WHEN OTHERS THEN
      pkg_naplo.hiba_naplozas(p_uzenet      => SQLERRM,
                              p_parameterek => 'p_mu_id=' ||
                                               nvl(to_char(p_mu_id), 'NULL') ||
                                               ', p_kiado=' ||
                                               nvl(p_kiado, 'NULL') ||
                                               ', p_kiadas_cime=' ||
                                               nvl(p_kiadas_cime, 'NULL') ||
                                               ', p_kiadas_eve=' ||
                                               nvl(to_char(p_kiadas_eve),
                                                   'NULL') || ', p_isbn=' ||
                                               nvl(p_isbn, 'NULL') ||
                                               ', p_formatum=' ||
                                               nvl(p_formatum, 'NULL'),
                              p_api         => gc_pkg_name || '.' ||
                                               c_proc_name);
      RAISE;
  END uj_kiadas_hozzaadasa;

  PROCEDURE uj_peldany_hozzaadasa(p_kiadas_id  NUMBER
                                 ,p_megjegyzes VARCHAR2 DEFAULT NULL) IS
    c_proc_name CONSTANT VARCHAR2(30) := 'UJ_PELDANY_HOZZAADASA';
    v_kiadas_id kiadas.kiadas_id%TYPE;
  BEGIN
    BEGIN
      SELECT k.kiadas_id
        INTO v_kiadas_id
        FROM kiadas k
       WHERE k.kiadas_id = p_kiadas_id;
    EXCEPTION
      WHEN no_data_found THEN
        raise_application_error(pkg_naplo.gc_nem_talalhato,
                                'A megadott azonosítójú (' || p_kiadas_id ||
                                ') kiadás nem található.');
    END;
  
    INSERT INTO peldany
      (kiadas_id
      ,megjegyzes)
    VALUES
      (p_kiadas_id
      ,p_megjegyzes);
  EXCEPTION
    WHEN pkg_naplo.e_nem_talalhato THEN
      RAISE;
    WHEN OTHERS THEN
      pkg_naplo.hiba_naplozas(p_uzenet      => SQLERRM,
                              p_parameterek => 'p_kiadas_id=' ||
                                               nvl(to_char(p_kiadas_id),
                                                   'NULL') ||
                                               ', p_megjegyzes=' ||
                                               nvl(p_megjegyzes, 'NULL'),
                              p_api         => gc_pkg_name || '.' ||
                                               c_proc_name);
      RAISE;
  END uj_peldany_hozzaadasa;

  FUNCTION get_peldany_adatlap(p_peldany_id NUMBER) RETURN t_konyv_rekord IS
    c_func_name CONSTANT VARCHAR2(30) := 'GET_PELDANY_ADATLAP';
    v_konyv_adatlap t_konyv_rekord;
  BEGIN
    SELECT t_konyv_rekord(p.peldany_id,
                          k.kiadas_id,
                          m.mu_id,
                          sz.nev,
                          m.eredeti_cim,
                          m.megjelenes_eve,
                          k.kiado,
                          k.kiadas_cime,
                          k.kiadas_eve,
                          k.isbn,
                          k.formatum,
                          p.megjegyzes)
      INTO v_konyv_adatlap
      FROM peldany p
      JOIN kiadas k
        ON p.kiadas_id = k.kiadas_id
      JOIN mu m
        ON k.mu_id = m.mu_id
      JOIN szerzo sz
        ON m.szerzo_id = sz.szerzo_id
     WHERE p.peldany_id = p_peldany_id;
  
    RETURN v_konyv_adatlap;
  EXCEPTION
    WHEN no_data_found THEN
      raise_application_error(pkg_naplo.gc_nem_talalhato,
                              'A megadott azonosítójú (' || p_peldany_id ||
                              ') példány nem található.');
    WHEN OTHERS THEN
      pkg_naplo.hiba_naplozas(p_uzenet      => SQLERRM,
                              p_parameterek => 'p_peldany_id=' ||
                                               nvl(to_char(p_peldany_id),
                                                   'NULL'),
                              p_api         => gc_pkg_name || '.' ||
                                               c_func_name);
      RAISE;
  END get_peldany_adatlap;

  FUNCTION get_mu_kiadasai(p_mu_id NUMBER) RETURN t_konyv_l IS
    c_func_name CONSTANT VARCHAR2(30) := 'GET_MU_KIADASAI';
    v_mu_id    mu.mu_id%TYPE;
    v_kiadasok t_konyv_l := t_konyv_l();
  BEGIN
    BEGIN
      SELECT m.mu_id INTO v_mu_id FROM mu m WHERE m.mu_id = p_mu_id;
    EXCEPTION
      WHEN no_data_found THEN
        raise_application_error(pkg_naplo.gc_nem_talalhato,
                                'A megadott azonosítójú (' || p_mu_id ||
                                ') mű nem található.');
    END;
  
    SELECT t_konyv_rekord(p.peldany_id,
                          k.kiadas_id,
                          m.mu_id,
                          sz.nev,
                          m.eredeti_cim,
                          m.megjelenes_eve,
                          k.kiado,
                          k.kiadas_cime,
                          k.kiadas_eve,
                          k.isbn,
                          k.formatum,
                          p.megjegyzes)
      BULK COLLECT
      INTO v_kiadasok
      FROM mu m
      JOIN szerzo sz
        ON sz.szerzo_id = m.szerzo_id
      JOIN kiadas k
        ON k.mu_id = m.mu_id
      LEFT JOIN peldany p
        ON p.kiadas_id = k.kiadas_id
     WHERE m.mu_id = p_mu_id
     ORDER BY k.kiadas_eve
             ,k.kiadas_id
             ,p.peldany_id;
  
    RETURN v_kiadasok;
  EXCEPTION
    WHEN pkg_naplo.e_nem_talalhato THEN
      RAISE;
    WHEN OTHERS THEN
      pkg_naplo.hiba_naplozas(p_uzenet      => SQLERRM,
                              p_parameterek => 'p_mu_id=' ||
                                               nvl(to_char(p_mu_id), 'NULL'),
                              p_api         => gc_pkg_name || '.' ||
                                               c_func_name);
      RAISE;
  END get_mu_kiadasai;

  FUNCTION get_hany_peldany(p_mu_id NUMBER) RETURN NUMBER IS
    c_func_name CONSTANT VARCHAR2(30) := 'GET_HANY_PELDANY';
    v_mu_id      mu.mu_id%TYPE;
    v_peldany_db NUMBER;
  BEGIN
    BEGIN
      SELECT m.mu_id INTO v_mu_id FROM mu m WHERE m.mu_id = p_mu_id;
    EXCEPTION
      WHEN no_data_found THEN
        raise_application_error(pkg_naplo.gc_nem_talalhato,
                                'A megadott azonosítójú (' || p_mu_id ||
                                ') mű nem található.');
    END;
  
    SELECT COUNT(*)
      INTO v_peldany_db
      FROM peldany p
      JOIN kiadas k
        ON k.kiadas_id = p.kiadas_id
     WHERE k.mu_id = p_mu_id;
  
    RETURN v_peldany_db;
  EXCEPTION
    WHEN pkg_naplo.e_nem_talalhato THEN
      RAISE;
    WHEN OTHERS THEN
      pkg_naplo.hiba_naplozas(p_uzenet      => SQLERRM,
                              p_parameterek => 'p_mu_id=' ||
                                               nvl(to_char(p_mu_id), 'NULL'),
                              p_api         => gc_pkg_name || '.' ||
                                               c_func_name);
      RAISE;
  END get_hany_peldany;

  PROCEDURE szerzo_modositasa(p_szerzo_id    NUMBER
                             ,p_nev          VARCHAR2 DEFAULT NULL
                             ,p_szuletesi_ev NUMBER DEFAULT NULL) IS
    c_proc_name CONSTANT VARCHAR2(30) := 'SZERZO_MODOSITASA';
    v_szerzo_id szerzo.szerzo_id%TYPE;
  BEGIN
    IF p_szuletesi_ev IS NOT NULL
    THEN
      BEGIN
        SELECT sz.szerzo_id
          INTO v_szerzo_id
          FROM szerzo sz
         WHERE sz.szerzo_id = p_szerzo_id;
      EXCEPTION
        WHEN no_data_found THEN
          raise_application_error(pkg_naplo.gc_nem_talalhato,
                                  'A megadott azonosítójú (' || p_szerzo_id ||
                                  ') szerző nem található.');
      END;
    
      validal_nem_jovobeli_ev(p_szuletesi_ev, 'A szerző születési éve');
      validal_szerzo_min_mu_ev(p_szerzo_id, p_szuletesi_ev);
    END IF;
  
    UPDATE szerzo
       SET nev          = nvl(p_nev, nev)
          ,szuletesi_ev = nvl(p_szuletesi_ev, szuletesi_ev)
     WHERE szerzo_id = p_szerzo_id;
  
    IF SQL%ROWCOUNT = 0
    THEN
      raise_application_error(pkg_naplo.gc_nem_talalhato,
                              'A megadott azonosítójú (' || p_szerzo_id ||
                              ') szerző nem található.');
    END IF;
  EXCEPTION
    WHEN pkg_naplo.e_nem_talalhato
         OR pkg_naplo.e_ervenytelen_ev THEN
      RAISE;
    WHEN OTHERS THEN
      pkg_naplo.hiba_naplozas(p_uzenet      => SQLERRM,
                              p_parameterek => 'p_szerzo_id=' ||
                                               nvl(to_char(p_szerzo_id),
                                                   'NULL') || ', p_nev=' ||
                                               nvl(p_nev, 'NULL') ||
                                               ', p_szuletesi_ev=' ||
                                               nvl(to_char(p_szuletesi_ev),
                                                   'NULL'),
                              p_api         => gc_pkg_name || '.' ||
                                               c_proc_name);
      RAISE;
  END szerzo_modositasa;

  PROCEDURE mu_modositasa(p_mu_id          NUMBER
                         ,p_eredeti_cim    VARCHAR2 DEFAULT NULL
                         ,p_megjelenes_eve NUMBER DEFAULT NULL) IS
    c_proc_name CONSTANT VARCHAR2(30) := 'MU_MODOSITASA';
    v_szerzo_szuletesi_ev szerzo.szuletesi_ev%TYPE;
  BEGIN
    IF p_megjelenes_eve IS NOT NULL
    THEN
      BEGIN
        SELECT sz.szuletesi_ev
          INTO v_szerzo_szuletesi_ev
          FROM mu m
          JOIN szerzo sz
            ON sz.szerzo_id = m.szerzo_id
         WHERE m.mu_id = p_mu_id;
      EXCEPTION
        WHEN no_data_found THEN
          raise_application_error(pkg_naplo.gc_nem_talalhato,
                                  'A megadott azonosítójú (' || p_mu_id ||
                                  ') mű nem található.');
      END;
    
      validal_nem_jovobeli_ev(p_megjelenes_eve, 'A mű megjelenési éve');
      validal_szerzo_mu_ev(v_szerzo_szuletesi_ev, p_megjelenes_eve);
      validal_mu_min_kiadas_ev(p_mu_id, p_megjelenes_eve);
    END IF;
  
    UPDATE mu
       SET eredeti_cim    = nvl(p_eredeti_cim, eredeti_cim)
          ,megjelenes_eve = nvl(p_megjelenes_eve, megjelenes_eve)
     WHERE mu_id = p_mu_id;
  
    IF SQL%ROWCOUNT = 0
    THEN
      raise_application_error(pkg_naplo.gc_nem_talalhato,
                              'A megadott azonosítójú (' || p_mu_id ||
                              ') mű nem található.');
    END IF;
  EXCEPTION
    WHEN pkg_naplo.e_nem_talalhato
         OR pkg_naplo.e_ervenytelen_ev THEN
      RAISE;
    WHEN OTHERS THEN
      pkg_naplo.hiba_naplozas(p_uzenet      => SQLERRM,
                              p_parameterek => 'p_mu_id=' ||
                                               nvl(to_char(p_mu_id), 'NULL') ||
                                               ', p_eredeti_cim=' ||
                                               nvl(p_eredeti_cim, 'NULL') ||
                                               ', p_megjelenes_eve=' ||
                                               nvl(to_char(p_megjelenes_eve),
                                                   'NULL'),
                              p_api         => gc_pkg_name || '.' ||
                                               c_proc_name);
      RAISE;
  END mu_modositasa;

  PROCEDURE kiadas_modositasa(p_kiadas_id   NUMBER
                             ,p_kiado       VARCHAR2 DEFAULT NULL
                             ,p_kiadas_cime VARCHAR2 DEFAULT NULL
                             ,p_kiadas_eve  NUMBER DEFAULT NULL
                             ,p_isbn        VARCHAR2 DEFAULT NULL
                             ,p_formatum    VARCHAR2 DEFAULT NULL) IS
    c_proc_name CONSTANT VARCHAR2(30) := 'KIADAS_MODOSITASA';
    v_mu_megjelenes_eve mu.megjelenes_eve%TYPE;
  BEGIN
    IF p_kiadas_eve IS NOT NULL
    THEN
      BEGIN
        SELECT m.megjelenes_eve
          INTO v_mu_megjelenes_eve
          FROM kiadas k
          JOIN mu m
            ON m.mu_id = k.mu_id
         WHERE k.kiadas_id = p_kiadas_id;
      EXCEPTION
        WHEN no_data_found THEN
          raise_application_error(pkg_naplo.gc_nem_talalhato,
                                  'A megadott azonosítójú (' || p_kiadas_id ||
                                  ') kiadás nem található.');
      END;
    
      validal_nem_jovobeli_ev(p_kiadas_eve, 'A kiadás éve');
      validal_mu_kiadas_ev(v_mu_megjelenes_eve, p_kiadas_eve);
    END IF;
  
    UPDATE kiadas
       SET kiado       = nvl(p_kiado, kiado)
          ,kiadas_cime = nvl(p_kiadas_cime, kiadas_cime)
          ,kiadas_eve  = nvl(p_kiadas_eve, kiadas_eve)
          ,isbn        = nvl(p_isbn, isbn)
          ,formatum    = nvl(p_formatum, formatum)
     WHERE kiadas_id = p_kiadas_id;
  
    IF SQL%ROWCOUNT = 0
    THEN
      raise_application_error(pkg_naplo.gc_nem_talalhato,
                              'A megadott azonosítójú (' || p_kiadas_id ||
                              ') kiadás nem található.');
    END IF;
  EXCEPTION
    WHEN pkg_naplo.e_nem_talalhato
         OR pkg_naplo.e_ervenytelen_ev THEN
      RAISE;
    WHEN OTHERS THEN
      pkg_naplo.hiba_naplozas(p_uzenet      => SQLERRM,
                              p_parameterek => 'p_kiadas_id=' ||
                                               nvl(to_char(p_kiadas_id),
                                                   'NULL') || ', p_kiado=' ||
                                               nvl(p_kiado, 'NULL') ||
                                               ', p_kiadas_cime=' ||
                                               nvl(p_kiadas_cime, 'NULL') ||
                                               ', p_kiadas_eve=' ||
                                               nvl(to_char(p_kiadas_eve),
                                                   'NULL') || ', p_isbn=' ||
                                               nvl(p_isbn, 'NULL') ||
                                               ', p_formatum=' ||
                                               nvl(p_formatum, 'NULL'),
                              p_api         => gc_pkg_name || '.' ||
                                               c_proc_name);
      RAISE;
  END kiadas_modositasa;

  PROCEDURE peldany_modositasa(p_peldany_id NUMBER
                              ,p_megjegyzes VARCHAR2) IS
    c_proc_name CONSTANT VARCHAR2(30) := 'PELDANY_MODOSITASA';
  BEGIN
    UPDATE peldany
       SET megjegyzes = p_megjegyzes
     WHERE peldany_id = p_peldany_id;
  
    IF SQL%ROWCOUNT = 0
    THEN
      raise_application_error(pkg_naplo.gc_nem_talalhato,
                              'A megadott azonosítójú (' || p_peldany_id ||
                              ') példány nem található.');
    END IF;
  EXCEPTION
    WHEN pkg_naplo.e_nem_talalhato THEN
      RAISE;
    WHEN OTHERS THEN
      pkg_naplo.hiba_naplozas(p_uzenet      => SQLERRM,
                              p_parameterek => 'p_peldany_id=' ||
                                               nvl(to_char(p_peldany_id),
                                                   'NULL') ||
                                               ', p_megjegyzes=' ||
                                               nvl(p_megjegyzes, 'NULL'),
                              p_api         => gc_pkg_name || '.' ||
                                               c_proc_name);
      RAISE;
  END peldany_modositasa;

  PROCEDURE szerzo_torlese(p_szerzo_id  NUMBER
                          ,p_kaszkadolt NUMBER DEFAULT 0) IS
    c_proc_name CONSTANT VARCHAR2(30) := 'SZERZO_TORLESE';
    v_szerzo_id szerzo.szerzo_id%TYPE;
    v_mu_db     NUMBER;
  BEGIN
    IF p_kaszkadolt = 1
    THEN
      DELETE FROM peldany p
       WHERE p.kiadas_id IN
             (SELECT k.kiadas_id
                FROM kiadas k
                JOIN mu m
                  ON m.mu_id = k.mu_id
               WHERE m.szerzo_id = p_szerzo_id);
    
      DELETE FROM kiadas k
       WHERE k.mu_id IN
             (SELECT m.mu_id FROM mu m WHERE m.szerzo_id = p_szerzo_id);
    
      DELETE FROM mu m WHERE m.szerzo_id = p_szerzo_id;
    ELSE
      BEGIN
        SELECT sz.szerzo_id
          INTO v_szerzo_id
          FROM szerzo sz
         WHERE sz.szerzo_id = p_szerzo_id;
      EXCEPTION
        WHEN no_data_found THEN
          raise_application_error(pkg_naplo.gc_nem_talalhato,
                                  'A megadott azonosítójú (' || p_szerzo_id ||
                                  ') szerző nem található.');
      END;
    
      SELECT COUNT(*)
        INTO v_mu_db
        FROM mu m
       WHERE m.szerzo_id = p_szerzo_id;
    
      IF v_mu_db > 0
      THEN
        raise_application_error(pkg_naplo.gc_torles_tiltva,
                                'A szerző nem törölhető, mert ' || v_mu_db ||
                                ' mű tartozik hozzá.');
      END IF;
    END IF;
  
    DELETE FROM szerzo WHERE szerzo_id = p_szerzo_id;
  
    IF SQL%ROWCOUNT = 0
    THEN
      raise_application_error(pkg_naplo.gc_nem_talalhato,
                              'A megadott azonosítójú (' || p_szerzo_id ||
                              ') szerző nem található.');
    END IF;
  EXCEPTION
    WHEN pkg_naplo.e_nem_talalhato
         OR pkg_naplo.e_torles_tiltva THEN
      RAISE;
    WHEN OTHERS THEN
      pkg_naplo.hiba_naplozas(p_uzenet      => SQLERRM,
                              p_parameterek => 'p_szerzo_id=' ||
                                               nvl(to_char(p_szerzo_id),
                                                   'NULL') ||
                                               ', p_kaszkadolt=' ||
                                               nvl(to_char(p_kaszkadolt),
                                                   'NULL'),
                              p_api         => gc_pkg_name || '.' ||
                                               c_proc_name);
      RAISE;
  END szerzo_torlese;

  PROCEDURE mu_torlese(p_mu_id      NUMBER
                      ,p_kaszkadolt NUMBER DEFAULT 0) IS
    c_proc_name CONSTANT VARCHAR2(30) := 'MU_TORLESE';
    v_mu_id     mu.mu_id%TYPE;
    v_kiadas_db NUMBER;
  BEGIN
    IF p_kaszkadolt = 1
    THEN
      DELETE FROM peldany p
       WHERE p.kiadas_id IN
             (SELECT k.kiadas_id FROM kiadas k WHERE k.mu_id = p_mu_id);
    
      DELETE FROM kiadas k WHERE k.mu_id = p_mu_id;
    ELSE
      BEGIN
        SELECT m.mu_id INTO v_mu_id FROM mu m WHERE m.mu_id = p_mu_id;
      EXCEPTION
        WHEN no_data_found THEN
          raise_application_error(pkg_naplo.gc_nem_talalhato,
                                  'A megadott azonosítójú (' || p_mu_id ||
                                  ') mű nem található.');
      END;
    
      SELECT COUNT(*)
        INTO v_kiadas_db
        FROM kiadas k
       WHERE k.mu_id = p_mu_id;
    
      IF v_kiadas_db > 0
      THEN
        raise_application_error(pkg_naplo.gc_torles_tiltva,
                                'A mű nem törölhető, mert ' || v_kiadas_db ||
                                ' kiadás tartozik hozzá.');
      END IF;
    END IF;
  
    DELETE FROM mu WHERE mu_id = p_mu_id;
  
    IF SQL%ROWCOUNT = 0
    THEN
      raise_application_error(pkg_naplo.gc_nem_talalhato,
                              'A megadott azonosítójú (' || p_mu_id ||
                              ') mű nem található.');
    END IF;
  EXCEPTION
    WHEN pkg_naplo.e_nem_talalhato
         OR pkg_naplo.e_torles_tiltva THEN
      RAISE;
    WHEN OTHERS THEN
      pkg_naplo.hiba_naplozas(p_uzenet      => SQLERRM,
                              p_parameterek => 'p_mu_id=' ||
                                               nvl(to_char(p_mu_id), 'NULL') ||
                                               ', p_kaszkadolt=' ||
                                               nvl(to_char(p_kaszkadolt),
                                                   'NULL'),
                              p_api         => gc_pkg_name || '.' ||
                                               c_proc_name);
      RAISE;
  END mu_torlese;

  PROCEDURE kiadas_torlese(p_kiadas_id  NUMBER
                          ,p_kaszkadolt NUMBER DEFAULT 0) IS
    c_proc_name CONSTANT VARCHAR2(30) := 'KIADAS_TORLESE';
    v_kiadas_id  kiadas.kiadas_id%TYPE;
    v_peldany_db NUMBER;
  BEGIN
    IF p_kaszkadolt = 1
    THEN
      DELETE FROM peldany p WHERE p.kiadas_id = p_kiadas_id;
    ELSE
      BEGIN
        SELECT k.kiadas_id
          INTO v_kiadas_id
          FROM kiadas k
         WHERE k.kiadas_id = p_kiadas_id;
      EXCEPTION
        WHEN no_data_found THEN
          raise_application_error(pkg_naplo.gc_nem_talalhato,
                                  'A megadott azonosítójú (' || p_kiadas_id ||
                                  ') kiadás nem található.');
      END;
    
      SELECT COUNT(*)
        INTO v_peldany_db
        FROM peldany p
       WHERE p.kiadas_id = p_kiadas_id;
    
      IF v_peldany_db > 0
      THEN
        raise_application_error(pkg_naplo.gc_torles_tiltva,
                                'A kiadás nem törölhető, mert ' ||
                                v_peldany_db || ' példány tartozik hozzá.');
      END IF;
    END IF;
  
    DELETE FROM kiadas WHERE kiadas_id = p_kiadas_id;
  
    IF SQL%ROWCOUNT = 0
    THEN
      raise_application_error(pkg_naplo.gc_nem_talalhato,
                              'A megadott azonosítójú (' || p_kiadas_id ||
                              ') kiadás nem található.');
    END IF;
  EXCEPTION
    WHEN pkg_naplo.e_nem_talalhato
         OR pkg_naplo.e_torles_tiltva THEN
      RAISE;
    WHEN OTHERS THEN
      pkg_naplo.hiba_naplozas(p_uzenet      => SQLERRM,
                              p_parameterek => 'p_kiadas_id=' ||
                                               nvl(to_char(p_kiadas_id),
                                                   'NULL') ||
                                               ', p_kaszkadolt=' ||
                                               nvl(to_char(p_kaszkadolt),
                                                   'NULL'),
                              p_api         => gc_pkg_name || '.' ||
                                               c_proc_name);
      RAISE;
  END kiadas_torlese;

  PROCEDURE peldany_torlese(p_peldany_id NUMBER) IS
    c_proc_name CONSTANT VARCHAR2(30) := 'PELDANY_TORLESE';
  BEGIN
    DELETE FROM peldany WHERE peldany_id = p_peldany_id;
  
    IF SQL%ROWCOUNT = 0
    THEN
      raise_application_error(pkg_naplo.gc_nem_talalhato,
                              'A megadott azonosítójú (' || p_peldany_id ||
                              ') példány nem található.');
    END IF;
  EXCEPTION
    WHEN pkg_naplo.e_nem_talalhato THEN
      RAISE;
    WHEN OTHERS THEN
      pkg_naplo.hiba_naplozas(p_uzenet      => SQLERRM,
                              p_parameterek => 'p_peldany_id=' ||
                                               nvl(to_char(p_peldany_id),
                                                   'NULL'),
                              p_api         => gc_pkg_name || '.' ||
                                               c_proc_name);
      RAISE;
  END peldany_torlese;

END pkg_konyvgyujtemeny;
/
