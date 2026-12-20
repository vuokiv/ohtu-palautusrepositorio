---
name: ui-testaus
description: Testaa sovelluksen web-käyttöliittymä ja API uv-pohjaisessa projektissa. Käytä käyttöliittymämuutosten yhteydessä tai kun web-sovellusta pyydetään testaamaan.
---

1. Tarkista ensin projektin README ja olemassa oleva testikattavuus:
   - `README.md`
   - `tests/acceptance.robot`
   - `src/web_app.py`
   - `src/templates/index.html`
   - `src/static/game.js`
   
   Älä toteuta pelilogiikkaa uudelleen. Käytä olemassa olevaa `luo_peli()`, `Tuomari`-luokkaa ja `/api/games` sekä `/api/games/<id>/rounds` -rajapintoja.

2. Asenna projektin riippuvuudet uv:lla:
   - `uv sync --group test`
   - `uv run rfbrowser init` tarvittaessa, jos Chromium ei ole asennettu.

3. Käynnistä sovellus uv:lla:
   - `uv run --directory src python web_app.py`
   - Varmista terveystarkistuksella `http://127.0.0.1:5000/api/health`.

4. Hyödynnä ensin projektin olemassa olevia Robot Framework -testejä:
   - `uv run robot tests/acceptance.robot`
   - Testit käynnistävät ja sammuttavat Flask-sovelluksen automaattisesti.
   - Raportit ovat `report.html`, `log.html` ja `output.xml`.

5. Testaa selaimessa ainakin seuraavat käyttöliittymäpolut:
   - etusivu ja kaikki kolme pelimuotoa latautuvat
   - Aloita-painike on käytössä vasta, kun pelimuoto on valittu
   - kaksinpeli: molemmat pelaajat voivat valita siirron
   - tekoäly: pelaajan siirto lähetetään APIlle ja vastustajan siirto näkyy tuloksessa
   - oppiva tekoäly: peli toimii useiden kierrosten ajan
   - piste-, erä- ja otteluvoitot päivittyvät näkyviin
   - erä päättyy sääntöjen mukaisesti
   - ottelu päättyy ja pelin lopputila estää lisäkierrokset
   - Pelaa uudelleen aloittaa uuden pelin eikä nollaa pelimuodon ottelutilastoja
   - Vaihda peliä palauttaa valintanäkymän
   - eri pelimuotojen ottelutilastot säilyvät erillisinä samassa sivun istunnossa

6. Käytä testauksessa vakaita sivuelementtejä:
   - `data-mode`
   - `data-player`
   - `data-move`
   - `data-testid`
   - API:n virheviestit
   - näkymän `aria-live="polite"` tulosviesti

   Odota aina asynkronisen API-kutsun valmistumista valmiin elementin, tekstin tai painikkeen tilan perusteella. Älä käytä kiinteitä Sleep-arvoja.

7. Testaa virhetilanteet projektin API-käyttäytymisen mukaisesti:
   - tuntematon pelimuoto
   - virheellinen siirto
   - puuttuva toisen pelaajan siirto kaksinpelissä
   - peliä ei löydy
   - peli on jo päättynyt
   - palvelimen yhteysvirhe

8. Testaa toimivuus selaimen pienimmässä ja suuren näytön koossa. Tarkista myös:
   - painikkeiden `aria-pressed`- ja `disabled`-tilat
   - klaviatiikin ja Tab-navigoinnin perustoiminta
   - focus-tyylit
   - `role="alert"`- ja `role="status"`-elementit
   - että sisältö ei leikkaudu tai päällekkäin

9. Raportoi aina:
   - testattujen tapausten lukumäärä
   - läpäisseet, epäonnistuneet ja ohitetut tapaukset
   - onnistumisprosentti
   - havaittu selain ja resoluutio
   - komennot, joilla testit suoritettiin
   - palvelimen ja testien loogit
   - mahdolliset Playwright-kuvat tai tallenteet
   - linkitetyt HTML-raportit
   - löydettyjen virheiden etenemisvaiheet ja odotettu / todellinen tulos

10. Lopullinen onnistumisprosentti lasketaan:

```text
läpäisseet testit / (läpäisseet + epäonnistuneet) * 100