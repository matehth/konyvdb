DECLARE
  CURSOR cur IS
    SELECT 'ALTER SYSTEM KILL SESSION ''' || sid || ',' || serial# ||
           ''' IMMEDIATE' AS command
      FROM v$session
     WHERE username = 'konyvgyujtemeny';
BEGIN
  FOR c IN cur
  LOOP
    EXECUTE IMMEDIATE c.command;
  END LOOP;
END;
/

DECLARE
  v_count NUMBER;
BEGIN
  SELECT COUNT(*)
    INTO v_count
    FROM dba_users t
   WHERE t.username = 'konyvgyujtemeny';

  IF v_count = 1
  THEN
    EXECUTE IMMEDIATE 'DROP USER konyvgyujtemeny CASCADE';
  END IF;
END;
/

CREATE USER konyvgyujtemeny
  IDENTIFIED BY "12345678"
  DEFAULT TABLESPACE users
  QUOTA UNLIMITED ON users;

GRANT CREATE SESSION TO konyvgyujtemeny;
GRANT CREATE TABLE TO konyvgyujtemeny;
GRANT CREATE VIEW TO konyvgyujtemeny;
GRANT CREATE SEQUENCE TO konyvgyujtemeny;
GRANT CREATE PROCEDURE TO konyvgyujtemeny;
GRANT CREATE TYPE TO konyvgyujtemeny;
GRANT CREATE TRIGGER TO konyvgyujtemeny;
GRANT CREATE JOB TO konyvgyujtemeny;
GRANT EXECUTE ON dbms_scheduler TO konyvgyujtemeny;
