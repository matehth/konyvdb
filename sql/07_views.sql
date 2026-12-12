CREATE OR REPLACE VIEW v_formatum_megoszlas AS
SELECT f.formatum
      ,COUNT(kp.peldany_id) AS peldany_szam
      ,COUNT(DISTINCT kp.mu_id) AS kulonbozo_mu_szam
  FROM (SELECT CAST('KEMENYTABLAS' AS VARCHAR2(20)) AS formatum
          FROM dual
        UNION ALL
        SELECT CAST('PUHATABLAS' AS VARCHAR2(20)) AS formatum
          FROM dual
        UNION ALL
        SELECT CAST('EBOOK' AS VARCHAR2(20)) AS formatum
          FROM dual
        UNION ALL
        SELECT CAST('HANGOSKONYV' AS VARCHAR2(20)) AS formatum
          FROM dual) f
  LEFT JOIN (SELECT k.formatum
                   ,k.mu_id
                   ,p.peldany_id
               FROM kiadas k
               JOIN peldany p
                 ON p.kiadas_id = k.kiadas_id) kp
    ON kp.formatum = f.formatum
 GROUP BY f.formatum
 ORDER BY peldany_szam DESC
         ,f.formatum;

CREATE OR REPLACE VIEW v_szerzo_statisztika AS
SELECT sz.szerzo_id
      ,sz.nev AS szerzo_nev
      ,COUNT(DISTINCT CASE
               WHEN p.peldany_id IS NOT NULL THEN
                m.mu_id
             END) AS birtokolt_mu_szam
      ,COUNT(p.peldany_id) AS osszes_peldany_szam
  FROM szerzo sz
  LEFT JOIN mu m
    ON m.szerzo_id = sz.szerzo_id
  LEFT JOIN kiadas k
    ON k.mu_id = m.mu_id
  LEFT JOIN peldany p
    ON p.kiadas_id = k.kiadas_id
 GROUP BY sz.szerzo_id
         ,sz.nev
 ORDER BY osszes_peldany_szam DESC
         ,birtokolt_mu_szam DESC
         ,sz.nev;

CREATE OR REPLACE VIEW v_gyujtemeny_leltar AS
SELECT p.peldany_id
      ,k.kiadas_id
      ,m.mu_id
      ,sz.nev AS szerzo_nev
      ,m.eredeti_cim
      ,m.megjelenes_eve
      ,k.kiado
      ,k.kiadas_cime
      ,k.kiadas_eve
      ,k.isbn
      ,k.formatum
      ,p.megjegyzes
  FROM peldany p
  JOIN kiadas k
    ON k.kiadas_id = p.kiadas_id
  JOIN mu m
    ON m.mu_id = k.mu_id
  JOIN szerzo sz
    ON sz.szerzo_id = m.szerzo_id
 ORDER BY sz.nev
         ,m.eredeti_cim
         ,k.kiadas_eve
         ,p.peldany_id;
