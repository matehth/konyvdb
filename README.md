# Könyvgyűjtemény-kezelő adatbázis

Oracle SQL / PL/SQL adatbázis szkriptek könyvgyűjtemény kezeléséhez. A részletes specifikáció a [scope.md](scope.md) fájlban található.

## Futtatási sorrend

A szkripteket a fájlnév elején szereplő sorszám szerinti sorrendben kell futtatni.

### 1. Felhasználó létrehozása (`SYS` / `SYSDBA` jogosultsággal)

| # | Fájl | Leírás |
| --- | --- | --- |
| 0 | `00_sys.sql` | Létrehozza a `konyvgyujtemeny` felhasználót (`12345678` jelszóval) és megadja a szükséges jogosultságokat. |

### 2. Adatbázis-objektumok, tesztadatok és tesztek (`konyvgyujtemeny` felhasználóként)

Jelentkezz be a `konyvgyujtemeny` felhasználóval, majd futtasd az alábbi fájlokat sorrendben:

| # | Fájl | Leírás |
| --- | --- | --- |
| 1 | `01_tables.sql` | Táblák, megszorítások és indexek létrehozása. |
| 2 | `02_sequences.sql` | Szekvenciák létrehozása. |
| 3 | `03_types.sql` | Saját PL/SQL típusok létrehozása. |
| 4 | `04_pkg_naplo.sql` | `PKG_NAPLO` csomag (audit- és hibanaplózás, saját kivételek). |
| 5 | `05_triggers.sql` | Azonosító-generáló, adattisztító és audit triggerek. |
| 6 | `06_pkg_konyvgyujtemeny.sql` | `PKG_KONYVGYUJTEMENY` CRUD csomag. |
| 7 | `07_views.sql` | Riportnézetek létrehozása. |
| 8 | `08_scheduler.sql` | `JOB_NAPLO_TISZTITAS` ütemezett feladat létrehozása. |
| 9 | `09_test_data.sql` | Tesztadatok betöltése. Manuális commit. |
| 10 | `10_tests.sql` | Tesztek futtatása (14 teszt). |
