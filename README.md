# Gdańsk 1440

Edukacyjna gra RPG osadzona w średniowiecznym Gdańsku w latach ok. 1430–1450: u schyłku rządów zakonu krzyżackiego, gdy zabudowa miasta była już w miarę kompletna.

Autor koncepcji: Michał Ślubowski (Gedanarium).

## Stan

Etap koncepcji i pierwszych prób. Na gałęzi `godot-test` jest test w Godocie 4.3: nieruchomy widok nabrzeża przy Żurawiu z mapy (`godot/`, opis w `godot/README.md`). Dokumenty:

- [`docs/koncepcja.md`](docs/koncepcja.md): założenia gry i sprawy do decyzji;
- [`docs/chronologia.md`](docs/chronologia.md): czym Gdańsk ok. 1440 r. różni się od mapy z ok. 1500 r.;
- [`docs/zrodla.md`](docs/zrodla.md): źródła i opracowania.

## Związek z mapą „Średniowieczny Gdańsk”

Miasto w grze ma pochodzić z interaktywnej mapy 3D „Średniowieczny Gdańsk” (repozytorium [`gedanarium-maker/sredniowieczny-gdansk`](https://github.com/gedanarium-maker/sredniowieczny-gdansk)). Mapa jest źródłem prawdy o topografii i zabudowie.

Plan połączenia:

1. W repozytorium mapy powstaje eksport do glTF (teren, budynki, zabytki jako nazwane obiekty) oraz JSON z działkami i ulicami.
2. Eksport jest publikowany jako wydanie (Release) na GitHubie, z numerem wersji.
3. Gra pobiera wskazaną wersję eksportu i nakłada na nią zmiany dla lat ok. 1440 (zob. `docs/chronologia.md`).

Mapa pokazuje stan ok. 1500 r., więc część budowli trzeba w grze cofnąć, dodać lub usunąć.

## Pliki binarne

Modele, tekstury, dźwięki i inne duże pliki trzymamy w Git LFS (zob. `.gitattributes`). Przed pierwszym dodaniem takich plików: `git lfs install`.
