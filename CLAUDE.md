# Instrukcje dla Claude'a – Gdańsk 1440

## Użytkownik i sposób odpowiadania
- Michał Ślubowski: historyk, przewodnik, specjalista od historii Gdańska.
- Odpowiadaj i pisz dokumenty po polsku.
- Zaznaczaj, czego nie jesteś pewien: daty do sprawdzenia, rekonstrukcje typologiczne, brak źródła.
- Błędy poprawiaj otwarcie.
- Odróżniaj decyzje Michała od propozycji Claude'a (w dokumentach: „Decyzja Michała” / „Propozycja”).

## Projekt
- Edukacyjna gra RPG, Gdańsk po 1444 r. (w ramach lat 1430–1450). Stały, nieruchomy widok izometryczny fragmentu nabrzeża przy Żurawiu. Test w Godocie 4.3 na gałęzi `godot-test` (folder `godot/`, opis w `godot/README.md`); ostateczny silnik do decyzji Michała.
- Eksport z mapy: `narzedzia/eksport/` (README tamże). Po zmianach w mapie eksport powtarza się tymi skryptami – nie poprawiaj ręcznie plików w `godot/dane/`.
- Zmiany wyglądu sprawdzaj zrzutem z Godota (`godot --path godot --rendering-driver opengl3 -- --zrzut=plik.png`, w chmurze przez `xvfb-run`) i porównuj z kadrem mapy.
- Miasto pochodzi z mapy „Średniowieczny Gdańsk” (repo `gedanarium-maker/sredniowieczny-gdansk`, stan ok. 1500 r.). Nie kopiuj kodu mapy do tego repozytorium – korzystaj z wersjonowanego eksportu glTF/JSON (zob. README).
- Różnice względem mapy prowadź w `docs/chronologia.md`, każdą z datą i źródłem albo oznaczeniem „do sprawdzenia”.

## Zasady repozytorium
- Gałąź `main`. Większe zmiany na osobnych gałęziach.
- Duże pliki binarne tylko przez Git LFS (`.gitattributes`). Uwaga: z chmury Claude'a wysyłka LFS się nie udaje (błąd autoryzacji, 14 XII 2026) – pliki LFS wysyła Michał ze swojego komputera; małe zrzuty i wzory w `docs/` idą zwykłym Gitem.
- Nie zmieniaj ustaleń z `docs/koncepcja.md` bez zgody Michała; nowe pomysły dopisuj jako propozycje.
