CREATE OR REPLACE PACKAGE pkg_naplo IS

  e_nem_talalhato EXCEPTION;
  gc_nem_talalhato CONSTANT NUMBER := -20001;
  PRAGMA EXCEPTION_INIT(e_nem_talalhato, -20001);

  e_torles_tiltva EXCEPTION;
  gc_torles_tiltva CONSTANT NUMBER := -20002;
  PRAGMA EXCEPTION_INIT(e_torles_tiltva, -20002);

  e_ervenytelen_ev EXCEPTION;
  gc_ervenytelen_ev CONSTANT NUMBER := -20003;
  PRAGMA EXCEPTION_INIT(e_ervenytelen_ev, -20003);

  PROCEDURE audit_naplozas(p_esemeny_tipus  VARCHAR2
                          ,p_erintett_tabla VARCHAR2
                          ,p_rekord_id      NUMBER
                          ,p_felhasznalo    VARCHAR2);

  PROCEDURE hiba_naplozas(p_uzenet      VARCHAR2
                         ,p_parameterek VARCHAR2
                         ,p_api         VARCHAR2);

  PROCEDURE hiba_naplo_tisztitas(p_napok NUMBER DEFAULT 30);

END pkg_naplo;
/

CREATE OR REPLACE PACKAGE BODY pkg_naplo IS

  gc_pkg_name CONSTANT VARCHAR2(30) := 'PKG_NAPLO';

  PROCEDURE audit_naplozas(p_esemeny_tipus  VARCHAR2
                          ,p_erintett_tabla VARCHAR2
                          ,p_rekord_id      NUMBER
                          ,p_felhasznalo    VARCHAR2) IS
  BEGIN
    INSERT INTO audit_naplo
      (esemeny_tipus
      ,erintett_tabla
      ,rekord_id
      ,felhasznalo)
    VALUES
      (p_esemeny_tipus
      ,p_erintett_tabla
      ,p_rekord_id
      ,p_felhasznalo);
  
  END audit_naplozas;

  PROCEDURE hiba_naplozas(p_uzenet      VARCHAR2
                         ,p_parameterek VARCHAR2
                         ,p_api         VARCHAR2) IS
    PRAGMA AUTONOMOUS_TRANSACTION;
  BEGIN
    INSERT INTO hiba_naplo
      (uzenet
      ,parameterek
      ,api)
    VALUES
      (p_uzenet
      ,p_parameterek
      ,p_api);
  
    COMMIT;
  END hiba_naplozas;

  PROCEDURE hiba_naplo_tisztitas(p_napok NUMBER DEFAULT 30) IS
    c_proc_name CONSTANT VARCHAR2(30) := 'HIBA_NAPLO_TISZTITAS';
  BEGIN
    IF p_napok IS NULL
       OR p_napok < 0
    THEN
      RETURN;
    END IF;

    DELETE FROM hiba_naplo
     WHERE idopont <
           CAST(SYSTIMESTAMP AS TIMESTAMP) - numtodsinterval(p_napok, 'DAY');

  EXCEPTION
    WHEN OTHERS THEN
      hiba_naplozas(p_uzenet      => SQLERRM,
                    p_parameterek => 'p_napok=' ||
                                     nvl(to_char(p_napok), 'NULL'),
                    p_api         => gc_pkg_name || '.' || c_proc_name);
      RAISE;
  END hiba_naplo_tisztitas;

END pkg_naplo;
/
