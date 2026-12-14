# Eksport fragmentu mapy do gry

Skrypty, które z mapy „Średniowieczny Gdańsk” (repozytorium `gedanarium-maker/sredniowieczny-gdansk`) wycinają fragment widoczny w stałym kadrze gry i zapisują go w `godot/dane/`.

Potrzebne: zbudowana mapa (`python3 patch.py && python3 build.py t.html` w repozytorium mapy), Python 3 z `playwright`, `numpy`, `Pillow` oraz Chrome.

```bash
python3 kadr.py    /ścieżka/do/sredniowieczny-gdansk/t.html kadr.json kadr_mapa.png
python3 eksport.py /ścieżka/do/sredniowieczny-gdansk/t.html kadr.json export_raw.json
python3 glb.py     export_raw.json ../../godot/dane
```

Co powstaje:

- `fragment.glb` – siatki `budynki` (materiał mapy MED.mat, rodzaj powierzchni `mk` w UV2.x), `trawa` (dwustronna), `teren` (rodzaj gruntu i kierunek ulicy w UV/UV2) oraz `obrysy` (linie tuszem zamienione na wąskie czworokąty w płaszczyźnie kamery – działają tylko przy tej stałej kamerze);
- `woda_dist.png` – wycinek tekstury odległości od brzegu (głębia wody);
- `fragment.json` – kamera, światło, kolory wody i liczby trójkątów.

Kadr: azymut 22,5° (od płd.-płd.-wsch.), kąt 35,26°, połowa wysokości kadru 60 m (przybliżenie 10 w mapie), Żuraw w punkcie 960 × 320 obrazu 1624 × 863 – jak na zrzucie Michała z 14 XII 2026 (`docs/wzory/`). Do eksportu trafiają trójkąty, których choć jeden wierzchołek leży w kadrze powiększonym o 30% (żeby cienie spoza kadru padały poprawnie).
