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
- Do ustalenia: dokładne granice fragmentu (w układzie modelu mapy), czy kamera ma się przesuwać w obrębie fragmentu, czy obraz jest całkiem nieruchomy, oraz czy dopuszczamy obrót co 90°.

## Do decyzji

### Rok akcji a Żuraw
Żuraw jest w środku obszaru gry, a spłonął w 1442 r. (odbudowa 1442–1444 – [do sprawdzenia]). Możliwości:
- akcja po 1444 r. – Żuraw jak na mapie;
- akcja przed 1442 r. – trzeba zrekonstruować starszy dźwig;
- pożar w 1442 r. jako wydarzenie w fabule (propozycja).

### Silnik
Przy stałym widoku izometrycznym i małym fragmencie miasta najbliżej jest do three.js (diorama już tak działa) albo Godota 4 z kamerą ortograficzną; Unreal traci przewagę (propozycja Claude'a, 14 XII 2026).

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
