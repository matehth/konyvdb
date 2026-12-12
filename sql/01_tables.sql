CREATE TABLE szerzo (
  szerzo_id    NUMBER        CONSTRAINT pk_szerzo PRIMARY KEY,
  nev          VARCHAR2(150) NOT NULL,
  szuletesi_ev NUMBER(4),
  CONSTRAINT uq_szerzo_nev UNIQUE (nev)
) TABLESPACE users;

CREATE TABLE mu (
  mu_id          NUMBER        CONSTRAINT pk_mu PRIMARY KEY,
  szerzo_id      NUMBER        NOT NULL,
  eredeti_cim    VARCHAR2(250) NOT NULL,
  megjelenes_eve NUMBER(4),
  CONSTRAINT fk_mu_szerzo FOREIGN KEY (szerzo_id) REFERENCES szerzo (szerzo_id),
  CONSTRAINT uq_mu_szerzo_cim UNIQUE (szerzo_id, eredeti_cim)
) TABLESPACE users;

CREATE TABLE kiadas (
  kiadas_id   NUMBER         CONSTRAINT pk_kiadas PRIMARY KEY,
  mu_id       NUMBER         NOT NULL,
  kiado       VARCHAR2(150)  NOT NULL,
  kiadas_cime VARCHAR2(250)  NOT NULL,
  kiadas_eve  NUMBER(4)      NOT NULL,
  isbn        VARCHAR2(20)   NOT NULL,
  formatum    VARCHAR2(20)   NOT NULL,
  CONSTRAINT fk_kiadas_mu FOREIGN KEY (mu_id) REFERENCES mu (mu_id),
  CONSTRAINT uq_kiadas_isbn UNIQUE (isbn),
  CONSTRAINT chk_kiadas_formatum CHECK (
    formatum IN ('KEMENYTABLAS', 'PUHATABLAS', 'EBOOK', 'HANGOSKONYV')
  )
) TABLESPACE users;

CREATE TABLE peldany (
  peldany_id NUMBER        CONSTRAINT pk_peldany PRIMARY KEY,
  kiadas_id  NUMBER        NOT NULL,
  megjegyzes VARCHAR2(500),
  CONSTRAINT fk_peldany_kiadas FOREIGN KEY (kiadas_id) REFERENCES kiadas (kiadas_id)
) TABLESPACE users;

CREATE TABLE audit_naplo (
  audit_naplo_id NUMBER         CONSTRAINT pk_audit_naplo PRIMARY KEY,
  idopont        TIMESTAMP      DEFAULT SYSTIMESTAMP NOT NULL,
  esemeny_tipus  VARCHAR2(1)    NOT NULL,
  erintett_tabla VARCHAR2(50)   NOT NULL,
  rekord_id      NUMBER         NOT NULL,
  felhasznalo    VARCHAR2(300),
  CONSTRAINT chk_audit_naplo_tipus CHECK (
    esemeny_tipus IN ('I', 'U', 'D')
  )
) TABLESPACE users;

CREATE TABLE hiba_naplo (
  hiba_naplo_id  NUMBER         CONSTRAINT pk_hiba_naplo PRIMARY KEY,
  idopont        TIMESTAMP      DEFAULT SYSTIMESTAMP NOT NULL,
  uzenet         VARCHAR2(4000) NOT NULL,
  parameterek    VARCHAR2(4000),
  api            VARCHAR2(100)
) TABLESPACE users;

CREATE INDEX idx_kiadas_mu_id ON kiadas (mu_id) TABLESPACE users;
CREATE INDEX idx_peldany_kiadas_id ON peldany (kiadas_id) TABLESPACE users;
