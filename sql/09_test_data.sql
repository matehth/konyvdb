DECLARE
  v_mu_id     mu.mu_id%TYPE;
  v_kiadas_id kiadas.kiadas_id%TYPE;
BEGIN
  -- --------------------------------------------------------------------------
  -- 1. J. R. R. Tolkien (2 mű, 4 kiadás, 5 példány)
  -- --------------------------------------------------------------------------
  pkg_konyvgyujtemeny.uj_konyv_felvetele(
    p_szerzo_nev     => 'J. R. R. Tolkien',
    p_szuletesi_ev   => 1892,
    p_eredeti_cim    => 'The Hobbit',
    p_megjelenes_eve => 1937,
    p_mu_id          => v_mu_id
  );

  pkg_konyvgyujtemeny.uj_kiadas_hozzaadasa(
    p_mu_id       => v_mu_id,
    p_kiado       => 'Európa Könyvkiadó',
    p_kiadas_cime => 'A hobbit',
    p_kiadas_eve  => 2012,
    p_isbn        => '978-963-07-9498-5',
    p_formatum    => 'KEMENYTABLAS',
    p_kiadas_id   => v_kiadas_id
  );
  pkg_konyvgyujtemeny.uj_peldany_hozzaadasa(
    p_kiadas_id  => v_kiadas_id,
    p_megjegyzes => 'Illusztrált díszkiadás, megkímélt állapot.'
  );
  pkg_konyvgyujtemeny.uj_peldany_hozzaadasa(
    p_kiadas_id  => v_kiadas_id,
    p_megjegyzes => 'Kölcsönadható olvasópéldány.'
  );

  pkg_konyvgyujtemeny.uj_kiadas_hozzaadasa(
    p_mu_id       => v_mu_id,
    p_kiado       => 'Európa Könyvkiadó',
    p_kiadas_cime => 'A hobbit (e-könyv)',
    p_kiadas_eve  => 2015,
    p_isbn        => '978-963-07-9912-6',
    p_formatum    => 'ebook',
    p_kiadas_id   => v_kiadas_id
  );
  pkg_konyvgyujtemeny.uj_peldany_hozzaadasa(
    p_kiadas_id  => v_kiadas_id,
    p_megjegyzes => 'Kindle könyvtárban.'
  );

  pkg_konyvgyujtemeny.uj_konyv_felvetele(
    p_szerzo_nev     => 'J. R. R. Tolkien',
    p_szuletesi_ev   => 1892,
    p_eredeti_cim    => 'The Lord of the Rings',
    p_megjelenes_eve => 1954,
    p_mu_id          => v_mu_id
  );

  pkg_konyvgyujtemeny.uj_kiadas_hozzaadasa(
    p_mu_id       => v_mu_id,
    p_kiado       => 'Európa Könyvkiadó',
    p_kiadas_cime => 'A Gyűrűk Ura - Egykötetes kiadás',
    p_kiadas_eve  => 2018,
    p_isbn        => '978-963-40-5910-3',
    p_formatum    => 'KEMENYTABLAS',
    p_kiadas_id   => v_kiadas_id
  );
  pkg_konyvgyujtemeny.uj_peldany_hozzaadasa(
    p_kiadas_id  => v_kiadas_id,
    p_megjegyzes => 'Nappali felső polc.'
  );

  pkg_konyvgyujtemeny.uj_kiadas_hozzaadasa(
    p_mu_id       => v_mu_id,
    p_kiado       => 'Titis Hangoskönyv',
    p_kiadas_cime => 'A Gyűrűk Ura',
    p_kiadas_eve  => 2020,
    p_isbn        => '978-963-40-5988-2',
    p_formatum    => 'HANGOSKONYV',
    p_kiadas_id   => v_kiadas_id
  );
  pkg_konyvgyujtemeny.uj_peldany_hozzaadasa(
    p_kiadas_id  => v_kiadas_id,
    p_megjegyzes => 'Utazáshoz letöltve telefonra.'
  );

  -- --------------------------------------------------------------------------
  -- 2. Frank Herbert (2 mű, 4 kiadás, 4 példány)
  -- --------------------------------------------------------------------------
  pkg_konyvgyujtemeny.uj_konyv_felvetele(
    p_szerzo_nev     => 'Frank Herbert',
    p_szuletesi_ev   => 1920,
    p_eredeti_cim    => 'Dune',
    p_megjelenes_eve => 1965,
    p_mu_id          => v_mu_id
  );

  pkg_konyvgyujtemeny.uj_kiadas_hozzaadasa(
    p_mu_id       => v_mu_id,
    p_kiado       => 'Gabo Kiadó',
    p_kiadas_cime => 'Dűne',
    p_kiadas_eve  => 2019,
    p_isbn        => '978-963-40-6831-0',
    p_formatum    => 'PUHATABLAS',
    p_kiadas_id   => v_kiadas_id
  );
  pkg_konyvgyujtemeny.uj_peldany_hozzaadasa(
    p_kiadas_id  => v_kiadas_id,
    p_megjegyzes => 'Első olvasásból származó jegyzetekkel.'
  );

  pkg_konyvgyujtemeny.uj_kiadas_hozzaadasa(
    p_mu_id       => v_mu_id,
    p_kiado       => 'Gabo Kiadó',
    p_kiadas_cime => 'Dűne - Díszkiadás',
    p_kiadas_eve  => 2021,
    p_isbn        => '978-963-56-6102-2',
    p_formatum    => 'KEMENYTABLAS',
    p_kiadas_id   => v_kiadas_id
  );
  pkg_konyvgyujtemeny.uj_peldany_hozzaadasa(
    p_kiadas_id  => v_kiadas_id,
    p_megjegyzes => 'Ajándékba kapott éldekorált példány.'
  );

  pkg_konyvgyujtemeny.uj_kiadas_hozzaadasa(
    p_mu_id       => v_mu_id,
    p_kiado       => 'Gabo Kiadó',
    p_kiadas_cime => 'Dűne (e-könyv)',
    p_kiadas_eve  => 2020,
    p_isbn        => '978-963-56-6103-9',
    p_formatum    => 'EBOOK',
    p_kiadas_id   => v_kiadas_id
  );
  pkg_konyvgyujtemeny.uj_peldany_hozzaadasa(
    p_kiadas_id  => v_kiadas_id,
    p_megjegyzes => 'EPUB formátum, felhőben tárolva.'
  );

  pkg_konyvgyujtemeny.uj_konyv_felvetele(
    p_szerzo_nev     => 'Frank Herbert',
    p_szuletesi_ev   => 1920,
    p_eredeti_cim    => 'Dune Messiah',
    p_megjelenes_eve => 1969,
    p_mu_id          => v_mu_id
  );

  pkg_konyvgyujtemeny.uj_kiadas_hozzaadasa(
    p_mu_id       => v_mu_id,
    p_kiado       => 'Gabo Kiadó',
    p_kiadas_cime => 'A Dűne messiása',
    p_kiadas_eve  => 2020,
    p_isbn        => '978-963-40-6904-1',
    p_formatum    => 'PUHATABLAS',
    p_kiadas_id   => v_kiadas_id
  );
  pkg_konyvgyujtemeny.uj_peldany_hozzaadasa(
    p_kiadas_id  => v_kiadas_id,
    p_megjegyzes => NULL
  );

  -- --------------------------------------------------------------------------
  -- 3. Szabó Magda (2 mű, 3 kiadás, 4 példány)
  -- --------------------------------------------------------------------------
  pkg_konyvgyujtemeny.uj_konyv_felvetele(
    p_szerzo_nev     => 'Szabó Magda',
    p_szuletesi_ev   => 1917,
    p_eredeti_cim    => 'Az ajtó',
    p_megjelenes_eve => 1987,
    p_mu_id          => v_mu_id
  );

  pkg_konyvgyujtemeny.uj_kiadas_hozzaadasa(
    p_mu_id       => v_mu_id,
    p_kiado       => 'Jelenkor Kiadó',
    p_kiadas_cime => 'Az ajtó',
    p_kiadas_eve  => 2016,
    p_isbn        => '978-963-67-6612-2',
    p_formatum    => 'KEMENYTABLAS',
    p_kiadas_id   => v_kiadas_id
  );
  pkg_konyvgyujtemeny.uj_peldany_hozzaadasa(
    p_kiadas_id  => v_kiadas_id,
    p_megjegyzes => 'Életműsorozat kötete.'
  );

  pkg_konyvgyujtemeny.uj_kiadas_hozzaadasa(
    p_mu_id       => v_mu_id,
    p_kiado       => 'Jelenkor Kiadó',
    p_kiadas_cime => 'Az ajtó (hangoskönyv)',
    p_kiadas_eve  => 2021,
    p_isbn        => '978-963-67-6845-4',
    p_formatum    => 'HANGOSKONYV',
    p_kiadas_id   => v_kiadas_id
  );
  pkg_konyvgyujtemeny.uj_peldany_hozzaadasa(
    p_kiadas_id  => v_kiadas_id,
    p_megjegyzes => 'Kováts Adél előadásában.'
  );

  pkg_konyvgyujtemeny.uj_konyv_felvetele(
    p_szerzo_nev     => 'Szabó Magda',
    p_szuletesi_ev   => 1917,
    p_eredeti_cim    => 'Abigél',
    p_megjelenes_eve => 1970,
    p_mu_id          => v_mu_id
  );

  pkg_konyvgyujtemeny.uj_kiadas_hozzaadasa(
    p_mu_id       => v_mu_id,
    p_kiado       => 'Jelenkor Kiadó',
    p_kiadas_cime => 'Abigél',
    p_kiadas_eve  => 2017,
    p_isbn        => '978-963-67-6699-3',
    p_kiadas_id   => v_kiadas_id
  );
  pkg_konyvgyujtemeny.uj_peldany_hozzaadasa(
    p_kiadas_id  => v_kiadas_id,
    p_megjegyzes => 'Saját példány, 2. polc.'
  );
  pkg_konyvgyujtemeny.uj_peldany_hozzaadasa(
    p_kiadas_id  => v_kiadas_id
  );

  -- --------------------------------------------------------------------------
  -- 4. George Orwell (2 mű, 3 kiadás, 2 példány; 1 kiadás példány nélkül)
  -- --------------------------------------------------------------------------
  pkg_konyvgyujtemeny.uj_konyv_felvetele(
    p_szerzo_nev     => 'George Orwell',
    p_szuletesi_ev   => 1903,
    p_eredeti_cim    => 'Nineteen Eighty-Four',
    p_megjelenes_eve => 1949,
    p_mu_id          => v_mu_id
  );

  pkg_konyvgyujtemeny.uj_kiadas_hozzaadasa(
    p_mu_id       => v_mu_id,
    p_kiado       => 'Európa Könyvkiadó',
    p_kiadas_cime => '1984',
    p_kiadas_eve  => 2014,
    p_isbn        => '978-963-07-9654-5',
    p_formatum    => 'PUHATABLAS',
    p_kiadas_id   => v_kiadas_id
  );
  pkg_konyvgyujtemeny.uj_peldany_hozzaadasa(
    p_kiadas_id  => v_kiadas_id,
    p_megjegyzes => 'Aláhúzott idézetekkel.'
  );

  -- Kiadás, amelyhez még nincs birtokolt példány (katalógus-bejegyzés / kívánságlista)
  pkg_konyvgyujtemeny.uj_kiadas_hozzaadasa(
    p_mu_id       => v_mu_id,
    p_kiado       => 'Penguin Classics',
    p_kiadas_cime => 'Nineteen Eighty-Four',
    p_kiadas_eve  => 2011,
    p_isbn        => '978-0-14-103614-4',
    p_formatum    => 'EBOOK',
    p_kiadas_id   => v_kiadas_id
  );

  pkg_konyvgyujtemeny.uj_konyv_felvetele(
    p_szerzo_nev     => 'George Orwell',
    p_szuletesi_ev   => 1903,
    p_eredeti_cim    => 'Animal Farm',
    p_megjelenes_eve => 1945,
    p_mu_id          => v_mu_id
  );

  pkg_konyvgyujtemeny.uj_kiadas_hozzaadasa(
    p_mu_id       => v_mu_id,
    p_kiado       => 'Európa Könyvkiadó',
    p_kiadas_cime => 'Állatfarm',
    p_kiadas_eve  => 2016,
    p_isbn        => '978-963-40-5501-3',
    p_formatum    => 'PUHATABLAS',
    p_kiadas_id   => v_kiadas_id
  );
  pkg_konyvgyujtemeny.uj_peldany_hozzaadasa(
    p_kiadas_id  => v_kiadas_id,
    p_megjegyzes => 'Zsebkönyv méret.'
  );

  -- --------------------------------------------------------------------------
  -- 5. Rejtő Jenő (2 mű, 2 kiadás, 2 példány)
  -- --------------------------------------------------------------------------
  pkg_konyvgyujtemeny.uj_konyv_felvetele(
    p_szerzo_nev     => 'Rejtő Jenő',
    p_szuletesi_ev   => 1905,
    p_eredeti_cim    => 'A tizennégy karátos autó',
    p_megjelenes_eve => 1940,
    p_mu_id          => v_mu_id
  );

  pkg_konyvgyujtemeny.uj_kiadas_hozzaadasa(
    p_mu_id       => v_mu_id,
    p_kiado       => 'Magvető Kiadó',
    p_kiadas_cime => 'A tizennégy karátos autó',
    p_kiadas_eve  => 1984,
    p_isbn        => '978-963-11-3421-6',
    p_formatum    => 'PUHATABLAS',
    p_kiadas_id   => v_kiadas_id
  );
  pkg_konyvgyujtemeny.uj_peldany_hozzaadasa(
    p_kiadas_id  => v_kiadas_id,
    p_megjegyzes => 'Antikváriumból vásárolva.'
  );

  pkg_konyvgyujtemeny.uj_konyv_felvetele(
    p_szerzo_nev     => 'Rejtő Jenő',
    p_szuletesi_ev   => 1905,
    p_eredeti_cim    => 'Piszkos Fred, a kapitány',
    p_megjelenes_eve => 1940,
    p_mu_id          => v_mu_id
  );

  pkg_konyvgyujtemeny.uj_kiadas_hozzaadasa(
    p_mu_id       => v_mu_id,
    p_kiado       => 'Kossuth Kiadó',
    p_kiadas_cime => 'Piszkos Fred, a kapitány',
    p_kiadas_eve  => 2013,
    p_isbn        => '978-963-09-7412-7',
    p_formatum    => 'HANGOSKONYV',
    p_kiadas_id   => v_kiadas_id
  );
  pkg_konyvgyujtemeny.uj_peldany_hozzaadasa(
    p_kiadas_id  => v_kiadas_id,
    p_megjegyzes => 'Reviczky Gábor előadásában.'
  );

  -- --------------------------------------------------------------------------
  -- 6. Andy Weir (2 mű, 2 kiadás, 2 példány)
  -- --------------------------------------------------------------------------
  pkg_konyvgyujtemeny.uj_konyv_felvetele(
    p_szerzo_nev     => 'Andy Weir',
    p_szuletesi_ev   => 1972,
    p_eredeti_cim    => 'The Martian',
    p_megjelenes_eve => 2011,
    p_mu_id          => v_mu_id
  );

  pkg_konyvgyujtemeny.uj_kiadas_hozzaadasa(
    p_mu_id       => v_mu_id,
    p_kiado       => 'Fumax Kiadó',
    p_kiadas_cime => 'A marsi',
    p_kiadas_eve  => 2015,
    p_isbn        => '978-963-98-6198-5',
    p_formatum    => 'EBOOK',
    p_kiadas_id   => v_kiadas_id
  );
  pkg_konyvgyujtemeny.uj_peldany_hozzaadasa(
    p_kiadas_id  => v_kiadas_id,
    p_megjegyzes => 'DRM-mentes EPUB.'
  );

  pkg_konyvgyujtemeny.uj_konyv_felvetele(
    p_szerzo_nev     => 'Andy Weir',
    p_szuletesi_ev   => 1972,
    p_eredeti_cim    => 'Project Hail Mary',
    p_megjelenes_eve => 2021,
    p_mu_id          => v_mu_id
  );

  pkg_konyvgyujtemeny.uj_kiadas_hozzaadasa(
    p_mu_id       => v_mu_id,
    p_kiado       => 'Fumax Kiadó',
    p_kiadas_cime => 'A Hail Mary-küldetés',
    p_kiadas_eve  => 2022,
    p_isbn        => '978-963-47-0215-3',
    p_formatum    => 'KEMENYTABLAS',
    p_kiadas_id   => v_kiadas_id
  );
  pkg_konyvgyujtemeny.uj_peldany_hozzaadasa(
    p_kiadas_id  => v_kiadas_id,
    p_megjegyzes => 'Védőborítós első magyar kiadás.'
  );

  -- --------------------------------------------------------------------------
  -- 7. Gárdonyi Géza (1 mű, 0 kiadás, 0 példány - statisztikai szélsőeset)
  -- --------------------------------------------------------------------------
  pkg_konyvgyujtemeny.uj_konyv_felvetele(
    p_szerzo_nev     => 'Gárdonyi Géza',
    p_szuletesi_ev   => 1863,
    p_eredeti_cim    => 'Egri csillagok',
    p_megjelenes_eve => 1901,
    p_mu_id          => v_mu_id
  );

END;
/
