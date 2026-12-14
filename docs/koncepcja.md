# Koncepcja gry

Stan na 14 grudnia 2026.

## Ustalone (decyzje Michała, listopad 2026)

- Prosta, edukacyjna gra RPG.
- Czas akcji: lata ok. 1430–1450 – zmierzch rządów zakonu krzyżackiego, zabudowa miasta w miarę kompletna.
- Podstawą ma być wiernie odtworzony Gdańsk: współczesna geometria (np. długości i przebieg ulic) jako szkielet, budynki stylizowane na średniowieczne.
- Gracz ma móc sprawdzić, co jest dziś w danym miejscu.

## Widok i obszar gry (decyzja Michała, 14 XII 2026)

- **Stały widok izometryczny, jak w dioramie mapy** „Średniowieczny Gdańsk” (kamera ortograficzna, styl ilustracyjny z mapy). Zastępuje wcześniejsze pomysły (pixel-art, widok pierwszoosobowy).
- **Obszar: tylko fragment nabrzeża Motławy wokół Żurawia** – pierzeja Długiego Pobrzeża z bramami wodnymi, nabrzeże z pomostami, kawałek rzeki i Wyspy Spichrzów, kwartały w głąb miasta. Wzór: zrzut ekranu od Michała z 14 XII 2026.
- **Kamera na razie całkiem nieruchoma** (decyzja Michała, 14 XII 2026). Kadr jak na zrzucie: azymut 22,5° (widok od płd.-płd.-wsch.), połowa wysokości kadru 60 m.

## Do decyzji

## Rok akcji (decyzja Michała, 14 XII 2026)

- **Akcja po 1444 r.** – Żuraw już odbudowany po pożarze z 1442 r. (daty wg opisu Żurawia w mapie: wzniesiony 1442–1444, po pożarze drewnianego żurawia wzm. 1367). Uwaga z mapy: pierwotna budowla z 1444 r. była ok. jedną kondygnację niższa niż dzisiejsza (zob. `docs/chronologia.md`).

### Silnik
Przy stałym widoku izometrycznym i małym fragmencie miasta najbliżej jest do three.js (diorama już tak działa) albo Godota 4 z kamerą ortograficzną; Unreal traci przewagę (propozycja Claude'a, 14 XII 2026).

**Test Godota (14 XII 2026, na prośbę Michała):** gałąź `godot-test`, folder `godot/` – fragment przy Żurawiu wyeksportowany z mapy i wyświetlony w Godocie 4.3 (renderer Compatibility, działa też w przeglądarce). Obraz bardzo bliski mapie (`docs/wzory/porownanie-mapa-godot-2026-12-14.jpg`). Ostateczny wybór silnika – do decyzji Michała.

Propozycje (szczegóły w rozmowie z 13 XII 2026):

| Silnik | Plusy | Minusy |
|---|---|---|
| Godot 4 | darmowy, otwarty, eksport na WWW | na WWW prostszy renderer, bez C# (do sprawdzenia) |
| Unreal Engine 5 | najlepsza grafika, Lumen, Nanite | brak eksportu na WWW, wymaga mocnego PC, Claude nie uruchomi go w chmurze |
| three.js (jak mapa) | wspólny kod z mapą, przeglądarka | gra „od zera”, mniej gotowych narzędzi |
| Unity | eksport na WWW i telefony | ciężkie paczki, słabo w przeglądarkach mobilnych |

### Rozgrywka
Otwarte pytania:
- Kim jest gracz (np. czeladnik, kupiec, przybysz, posłaniec)?
- Główna oś fabuły – np. napięcia przed wybuchem wojny trzynastoletniej (1454)?
- Typ zadań: dostarczanie, śledztwo, handel, rozmowy z postaciami historycznymi?
- Jak działa „co tu jest dziś” – przełącznik widoku, zdjęcie współczesne, karta z opisem?
- Docelowi odbiorcy i długość rozgrywki (lekcja szkolna? wizyta w muzeum? gra domowa?).

### Współpraca
- Możliwa konsultacja metodyczna: dr Wacław Kulczykowski (UG) – wcześniejsza współpraca przy grach historycznych. Do ustalenia, czy w ogóle.
