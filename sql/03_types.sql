CREATE OR REPLACE TYPE t_konyv_rekord AS OBJECT
(
  peldany_id     NUMBER,
  kiadas_id      NUMBER,
  mu_id          NUMBER,
  szerzo_nev     VARCHAR2(150),
  eredeti_cim    VARCHAR2(250),
  megjelenes_eve NUMBER(4),
  kiado          VARCHAR2(150),
  kiadas_cime    VARCHAR2(250),
  kiadas_eve     NUMBER(4),
  isbn           VARCHAR2(20),
  formatum       VARCHAR2(20),
  megjegyzes     VARCHAR2(500)
);
/

CREATE OR REPLACE TYPE t_konyv_l AS TABLE OF t_konyv_rekord;
/
