# Könyvgyűjtemény-kezelő adatbázis

## 1. Táblák és indexek

* **`SZERZO`:** Az írók törzsadatai (`szerzo_id`, `nev`, `szuletesi_ev`). Egyediségi megszorítás: `nev`.

* **`MU`:** Maga a szellemi alkotás (`mu_id`, `szerzo_id`, `eredeti_cim`, `megjelenes_eve`). Külső kulcs: `szerzo_id` -> `SZERZO`; egyediségi megszorítás: `(szerzo_id, eredeti_cim)`.

* **`KIADAS`:** Egy mű konkrét megjelenési formája (`kiadas_id`, `mu_id`, `kiado`, `kiadas_cime`, `kiadas_eve`, `isbn`, `formatum`). Külső kulcs: `mu_id` -> `MU`; egyediségi megszorítás: `isbn`; ellenőrző megszorítás: `formatum IN ('KEMENYTABLAS', 'PUHATABLAS', 'EBOOK', 'HANGOSKONYV')`.

* **`PELDANY`:** A ténylegesen birtokolt darabok (`peldany_id`, `kiadas_id`, `megjegyzes`). Külső kulcs: `kiadas_id` -> `KIADAS`.

* **`AUDIT_NAPLO`:** Adatmódosítási auditnapló (`audit_naplo_id`, `idopont`, `esemeny_tipus`, `erintett_tabla`, `rekord_id`, `felhasznalo`). Az `idopont` alapértelmezett értéke `SYSTIMESTAMP`; ellenőrző megszorítás: `esemeny_tipus IN ('I', 'U', 'D')`.

* **`HIBA_NAPLO`:** Központi hibanapló (`hiba_naplo_id`, `idopont`, `uzenet`, `parameterek`, `api`). Az `idopont` alapértelmezett értéke `SYSTIMESTAMP`.

* **Indexek:** `IDX_KIADAS_MU_ID` (`KIADAS.mu_id`), `IDX_PELDANY_KIADAS_ID` (`PELDANY.kiadas_id`).

## 2. Szekvenciák (`SEQUENCE`)

* **`SEQ_SZERZO`**: A `SZERZO.szerzo_id` generálásához (`START WITH 1`).
* **`SEQ_MU`**: A `MU.mu_id` generálásához (`START WITH 1`).
* **`SEQ_KIADAS`**: A `KIADAS.kiadas_id` generálásához (`START WITH 1`).
* **`SEQ_PELDANY`**: A `PELDANY.peldany_id` generálásához (`START WITH 1`).
* **`SEQ_AUDIT_NAPLO`**: Az `AUDIT_NAPLO.audit_naplo_id` generálásához (`START WITH 1`).
* **`SEQ_HIBA_NAPLO`**: A `HIBA_NAPLO.hiba_naplo_id` generálásához (`START WITH 1`).

## 3. Nézetek (`VIEW`)

* **`V_FORMATUM_MEGOSZLAS`:** Formátum szerinti megoszlás riportja (példányok és különböző művek száma formátumonként: `KEMENYTABLAS`, `PUHATABLAS`, `EBOOK`, `HANGOSKONYV`).

* **`V_SZERZO_STATISZTIKA`:** Szerzőnkénti statisztika a birtokolt művek és az összes példány darabszámáról.

* **`V_GYUJTEMENY_LELTAR`:** Tételes leltár a teljes gyűjteményről (minden birtokolt példány teljes adatlapja: szerző, mű, kiadás és példány adatai).

## 4. PL/SQL elemek

### Saját adattípusok (`TYPE`)

* **`T_KONYV_REKORD` (`OBJECT`)** és **`T_KONYV_L` (`TABLE OF T_KONYV_REKORD`)**: Összevont adatlap (`peldany_id`, `kiadas_id`, `mu_id`, `szerzo_nev`, `eredeti_cim`, `megjelenes_eve`, `kiado`, `kiadas_cime`, `kiadas_eve`, `isbn`, `formatum`, `megjegyzes`) és kollekciótípus a példányok és kiadások lekérdezéséhez.

### `PKG_NAPLO` (Naplózás és hibakezelés)

* **Központi saját kivételek (`EXCEPTION`) és hibakód-konstansok (`PRAGMA EXCEPTION_INIT`):**
  * `e_nem_talalhato` / `gc_nem_talalhato` (`-20001`)
  * `e_torles_tiltva` / `gc_torles_tiltva` (`-20002`)
  * `e_ervenytelen_ev` / `gc_ervenytelen_ev` (`-20003`)

* **Publikus eljárások (`PROCEDURE`):**

  * `audit_naplozas(p_esemeny_tipus VARCHAR2, p_erintett_tabla VARCHAR2, p_rekord_id NUMBER, p_felhasznalo VARCHAR2)`: Adatmódosítási események (`'I'`, `'U'`, `'D'`) rögzítése az `AUDIT_NAPLO` táblába (a hívó tranzakció részeként).

  * `hiba_naplozas(p_uzenet VARCHAR2, p_parameterek VARCHAR2, p_api VARCHAR2)`: `PRAGMA AUTONOMOUS_TRANSACTION` direktívával ellátott eljárás, amely a hibaüzenetet, a paramétereket és a hívó API nevét önálló tranzakcióban (`COMMIT`) rögzíti a `HIBA_NAPLO` táblába.

  * `hiba_naplo_tisztitas(p_napok NUMBER DEFAULT 30)`: Törli a `HIBA_NAPLO` táblából a megadott napszámnál régebbi bejegyzéseket.

### `PKG_KONYVGYUJTEMENY` (CRUD műveletek)

* **Create (Létrehozás – `PROCEDURE`):**

  * `uj_konyv_felvetele(p_szerzo_nev VARCHAR2, p_szuletesi_ev NUMBER DEFAULT NULL, p_eredeti_cim VARCHAR2, p_megjelenes_eve NUMBER DEFAULT NULL, p_mu_id OUT NUMBER)`: Szerző rögzítése (ha még nem létezik a neve alapján) és új mű felvétele évszám-validációval, az új `mu_id` visszaadásával.

  * `uj_kiadas_hozzaadasa(p_mu_id NUMBER, p_kiado VARCHAR2, p_kiadas_cime VARCHAR2, p_kiadas_eve NUMBER, p_isbn VARCHAR2, p_formatum VARCHAR2 DEFAULT 'PUHATABLAS', p_kiadas_id OUT NUMBER)`: Új kiadás rögzítése egy már meglévő műhöz évszám-validációval, az új `kiadas_id` visszaadásával.

  * `uj_peldany_hozzaadasa(p_kiadas_id NUMBER, p_megjegyzes VARCHAR2 DEFAULT NULL)`: Új fizikai vagy digitális példány rögzítése egy már meglévő kiadáshoz.

* **Read (Lekérdezés – `FUNCTION`):**

  * `get_peldany_adatlap(p_peldany_id NUMBER) RETURN T_KONYV_REKORD`: Egy adott példány teljes adatlapjának lekérése.

  * `get_mu_kiadasai(p_mu_id NUMBER) RETURN T_KONYV_L`: Egy műhöz tartozó összes kiadás és saját példány lekérdezése.

  * `get_hany_peldany(p_mu_id NUMBER) RETURN NUMBER`: Megadja, hány példány van a gyűjteményben a megadott azonosítójú műből.

* **Update (Módosítás – `PROCEDURE`):**

  * `szerzo_modositasa(p_szerzo_id NUMBER, p_nev VARCHAR2 DEFAULT NULL, p_szuletesi_ev NUMBER DEFAULT NULL)`: Szerző nevének vagy születési évének javítása (évszám-validációval).

  * `mu_modositasa(p_mu_id NUMBER, p_eredeti_cim VARCHAR2 DEFAULT NULL, p_megjelenes_eve NUMBER DEFAULT NULL)`: Mű adatainak (eredeti cím, első megjelenés éve) frissítése (évszám-validációval).

  * `kiadas_modositasa(p_kiadas_id NUMBER, p_kiado VARCHAR2 DEFAULT NULL, p_kiadas_cime VARCHAR2 DEFAULT NULL, p_kiadas_eve NUMBER DEFAULT NULL, p_isbn VARCHAR2 DEFAULT NULL, p_formatum VARCHAR2 DEFAULT NULL)`: Kiadás adatainak frissítése (évszám-validációval).

  * `peldany_modositasa(p_peldany_id NUMBER, p_megjegyzes VARCHAR2)`: Saját példány megjegyzésének módosítása (vagy törlése `NULL` értékkel).

* **Delete (Törlés – `PROCEDURE`):**

  * `szerzo_torlese(p_szerzo_id NUMBER, p_kaszkadolt NUMBER DEFAULT 0)`: Szerző törlése (alapértelmezetten csak akkor, ha nincs hozzá tartozó mű; `p_kaszkadolt = 1` esetén a hozzá tartozó művekkel, kiadásokkal és példányokkal együtt).

  * `mu_torlese(p_mu_id NUMBER, p_kaszkadolt NUMBER DEFAULT 0)`: Mű törlése (alapértelmezetten csak akkor, ha nincs hozzá tartozó kiadás; `p_kaszkadolt = 1` esetén a hozzá tartozó kiadásokkal és példányokkal együtt).

  * `kiadas_torlese(p_kiadas_id NUMBER, p_kaszkadolt NUMBER DEFAULT 0)`: Kiadás törlése (alapértelmezetten csak akkor, ha nincs hozzá tartozó példány; `p_kaszkadolt = 1` esetén a hozzá tartozó példányokkal együtt).

  * `peldany_torlese(p_peldany_id NUMBER)`: Példány törlése.

* **Üzleti validáció (privát segédeljárások):**

  * Az írási és módosítási eljárások ellenőrzik, hogy az évszámok ne legyenek jövőbeliek, illetve tartsák be a `szuletesi_ev <= megjelenes_eve <= kiadas_eve` időrendet (`PKG_NAPLO.e_ervenytelen_ev` / `-20003`).

### Triggerek (`TRIGGER`)

* **Azonosító-generáló és adattisztító trigger (`BEFORE INSERT OR UPDATE`):**
  * **`TRG_KIADAS_BIU`** (`BEFORE INSERT OR UPDATE OF isbn, formatum ON KIADAS`): `SEQ_KIADAS.NEXTVAL` betöltése `kiadas_id` mezőbe (`NULL` esetén), az `isbn` kötőjeleinek és szóközeinek eltávolítása és nagybetűsítése, valamint a `formatum` trimmelése és nagybetűsítése.
* **Azonosító-generáló triggerek (`BEFORE INSERT`):**
  * **`TRG_SZERZO_BI`**, **`TRG_MU_BI`**, **`TRG_PELDANY_BI`**, **`TRG_AUDIT_NAPLO_BI`**, **`TRG_HIBA_NAPLO_BI`**: A megfelelő `SEQ_*.NEXTVAL` értéket töltik be az elsődleges kulcsba, ha az `NULL`.
* **Audit triggerek (`AFTER INSERT OR UPDATE OR DELETE`):**
  * **`TRG_SZERZO_AIUD`**, **`TRG_MU_AIUD`**, **`TRG_KIADAS_AIUD`**, **`TRG_PELDANY_AIUD`**: Automatikus naplózás beszúráskor (`'I'`), módosításkor (`'U'`) és törléskor (`'D'`) a `PKG_NAPLO.audit_naplozas` eljárással, az operációs rendszer felhasználónevével (`SYS_CONTEXT('USERENV', 'OS_USER')`).

### Ütemezett feladat (`DBMS_SCHEDULER`)

* **`JOB_NAPLO_TISZTITAS`**: Hetente (minden vasárnap 03:00-kor) automatikusan lefutó job, amely meghívja a `PKG_NAPLO.hiba_naplo_tisztitas(30)` eljárást a 30 napnál régebbi `HIBA_NAPLO` bejegyzések törlésére.