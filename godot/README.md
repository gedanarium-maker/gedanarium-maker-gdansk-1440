# Projekt Godot – test stałego widoku (fragment nabrzeża przy Żurawiu)

Godot **4.3**, renderer **Compatibility** (OpenGL; ten sam działa w przeglądarce).

Otwórz folder `godot/` w Godocie (Import → `project.godot`) i uruchom (F5). Pokazuje się nieruchomy widok izometryczny nabrzeża Motławy przy Żurawiu, jak na zrzucie z mapy z 14 XII 2026 (`docs/wzory/`). Na razie bez postaci i bez sterowania – to test, czy miasto z mapy wygląda w Godocie tak samo.

## Co gdzie jest

- `dane/` – eksport z mapy (zob. `narzedzia/eksport/`): `fragment.glb`, `woda_dist.png`, `fragment.json`. Ustawienia importu GLB w `fragment.glb.import` (bez kompresji siatek i LOD – kompresja psuje dane w UV2).
- `sceny/fragment_zuraw.tscn` + `skrypty/fragment.gd` – scena: wczytuje GLB, nakłada shadery, ustawia kamerę ortograficzną, słońce z cieniem i tło.
- `shadery/` – przeniesione z mapy:
  - `budynki.gdshader` (+ `budynki_dwustronne`) – materiał budynków: cegła, dachówka, tynk, deski, szachulec, bruk, okna; oświetlenie toon w 5 progach;
  - `teren.gdshader` – grunt, ulice z koleinami i kałużami, trawa;
  - `woda.gdshader` – Motława (animowana);
  - `obrys.gdshader` – linie tuszem;
  - `krawedzie.gdshader` – końcowy przebieg: obrys z bufora głębi;
  - `wspolne.gdshaderinc` – szum, światło półkuli, przeliczenia kolorów.

## Zrzut ekranu bez otwierania edytora

```bash
godot --path godot --rendering-driver opengl3 -- --zrzut=/tmp/zrzut.png
```

## Ustalenia techniczne (sprawdzone 14 XII 2026)

- Mapa renderuje scenę do bufora pośredniego, więc **bez tonemappingu**: kolor liniowy → obcięcie do [0, 1] → sRGB. W Godocie tonemapping jest wyłączony (liniowy).
- Godot 4.3 Compatibility przelicza na sRGB wynik `light()`, ale nie materiały `unshaded` – te liczą sRGB same (`na_srgb`).
- Kolory wierzchołków z glTF Godot bierze bez zmian (liniowo), ale zapisuje w 8 bitach – najciemniejsze odcienie tracą trochę dokładności.
- Cienie: jak w three.js do mapy cieni trafiają tylne ściany (`shadow_reverse_cull_face`), więc strona odwrócona od słońca nie zacienia sama siebie.
- Linie obrysu są zbudowane pod tę jedną kamerę. Przy przesuwaniu lub obracaniu kamery trzeba będzie je wygenerować inaczej.

## Zgodność z mapą

Porównanie: `docs/wzory/porownanie-mapa-godot-2026-12-14.jpg` (góra – mapa, dół – Godot). Kadr, kolory, woda i obrysy zgodne. Różnice: cienie w Godocie są ostrzejsze i miejscami trochę inaczej rozłożone; część miejsc wychodzi o kilka procent ciemniej.
