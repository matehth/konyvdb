CREATE OR REPLACE TRIGGER trg_szerzo_bi
  BEFORE INSERT ON szerzo
  FOR EACH ROW
BEGIN
  IF :new.szerzo_id IS NULL
  THEN
    :new.szerzo_id := seq_szerzo.nextval;
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_mu_bi
  BEFORE INSERT ON mu
  FOR EACH ROW
BEGIN
  IF :new.mu_id IS NULL
  THEN
    :new.mu_id := seq_mu.nextval;
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_kiadas_bi
  BEFORE INSERT ON kiadas
  FOR EACH ROW
BEGIN
  IF :new.kiadas_id IS NULL
  THEN
    :new.kiadas_id := seq_kiadas.nextval;
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_kiadas_biu
  BEFORE INSERT OR UPDATE OF isbn, formatum ON kiadas
  FOR EACH ROW
BEGIN
  IF :new.isbn IS NOT NULL
  THEN
    :new.isbn := upper(REPLACE(REPLACE(:new.isbn, '-', ''), ' ', ''));
  END IF;

  :new.formatum := upper(TRIM(:new.formatum));
END;
/

CREATE OR REPLACE TRIGGER trg_peldany_bi
  BEFORE INSERT ON peldany
  FOR EACH ROW
BEGIN
  IF :new.peldany_id IS NULL
  THEN
    :new.peldany_id := seq_peldany.nextval;
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_audit_naplo_bi
  BEFORE INSERT ON audit_naplo
  FOR EACH ROW
BEGIN
  IF :new.audit_naplo_id IS NULL
  THEN
    :new.audit_naplo_id := seq_audit_naplo.nextval;
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_hiba_naplo_bi
  BEFORE INSERT ON hiba_naplo
  FOR EACH ROW
BEGIN
  IF :new.hiba_naplo_id IS NULL
  THEN
    :new.hiba_naplo_id := seq_hiba_naplo.nextval;
  END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_szerzo_aiud
  AFTER INSERT OR UPDATE OR DELETE ON szerzo
  FOR EACH ROW
DECLARE
  v_felhasznalo   audit_naplo.felhasznalo%TYPE;
  v_rekord_id     audit_naplo.rekord_id%TYPE;
  v_esemeny_tipus audit_naplo.esemeny_tipus%TYPE;
BEGIN
  v_felhasznalo := sys_context('USERENV', 'OS_USER');
  v_rekord_id   := nvl(:new.szerzo_id, :old.szerzo_id);

  IF inserting
  THEN
    v_esemeny_tipus := 'I';
  ELSIF updating
  THEN
    v_esemeny_tipus := 'U';
  ELSIF deleting
  THEN
    v_esemeny_tipus := 'D';
  END IF;
  
  pkg_naplo.audit_naplozas(v_esemeny_tipus, 'SZERZO', v_rekord_id, v_felhasznalo);
END;
/

CREATE OR REPLACE TRIGGER trg_mu_aiud
  AFTER INSERT OR UPDATE OR DELETE ON mu
  FOR EACH ROW
DECLARE
  v_felhasznalo   audit_naplo.felhasznalo%TYPE;
  v_rekord_id     audit_naplo.rekord_id%TYPE;
  v_esemeny_tipus audit_naplo.esemeny_tipus%TYPE;
BEGIN
  v_felhasznalo := sys_context('USERENV', 'OS_USER');
  v_rekord_id   := nvl(:new.mu_id, :old.mu_id);

  IF inserting
  THEN
    v_esemeny_tipus := 'I';
  ELSIF updating
  THEN
    v_esemeny_tipus := 'U';
  ELSIF deleting
  THEN
    v_esemeny_tipus := 'D';
  END IF;

  pkg_naplo.audit_naplozas(v_esemeny_tipus, 'MU', v_rekord_id, v_felhasznalo);
END;
/

CREATE OR REPLACE TRIGGER trg_kiadas_aiud
  AFTER INSERT OR UPDATE OR DELETE ON kiadas
  FOR EACH ROW
DECLARE
  v_felhasznalo   audit_naplo.felhasznalo%TYPE;
  v_rekord_id     audit_naplo.rekord_id%TYPE;
  v_esemeny_tipus audit_naplo.esemeny_tipus%TYPE;
BEGIN
  v_felhasznalo := sys_context('USERENV', 'OS_USER');
  v_rekord_id   := nvl(:new.kiadas_id, :old.kiadas_id);

  IF inserting
  THEN
    v_esemeny_tipus := 'I';
  ELSIF updating
  THEN
    v_esemeny_tipus := 'U';
  ELSIF deleting
  THEN
    v_esemeny_tipus := 'D';
  END IF;

  pkg_naplo.audit_naplozas(v_esemeny_tipus, 'KIADAS', v_rekord_id, v_felhasznalo);
END;
/

CREATE OR REPLACE TRIGGER trg_peldany_aiud
  AFTER INSERT OR UPDATE OR DELETE ON peldany
  FOR EACH ROW
DECLARE
  v_felhasznalo   audit_naplo.felhasznalo%TYPE;
  v_rekord_id     audit_naplo.rekord_id%TYPE;
  v_esemeny_tipus audit_naplo.esemeny_tipus%TYPE;
BEGIN
  v_felhasznalo := sys_context('USERENV', 'OS_USER');
  v_rekord_id   := nvl(:new.peldany_id, :old.peldany_id);

  IF inserting
  THEN
    v_esemeny_tipus := 'I';
  ELSIF updating
  THEN
    v_esemeny_tipus := 'U';
  ELSIF deleting
  THEN
    v_esemeny_tipus := 'D';
  END IF;

  pkg_naplo.audit_naplozas(v_esemeny_tipus, 'PELDANY', v_rekord_id, v_felhasznalo);
END;
/
