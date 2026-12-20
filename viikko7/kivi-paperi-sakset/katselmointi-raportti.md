Optimized tool selection

Updated todo list

# Katselmusraportti

## Katselmuksen parannukset

Kaksi aiempaa katselmusta analysoitiin yhdessä ja niistä kehitettiin tarkempi raportti.

- Poistettiin epävarma väite samanaikaisten HTTP-pyyntöjen lukituksesta; koodissa ei ole näyttöä siitä, että rinnakkaisuutta olisi testattu tai käytännössä toteutettu.
- Lisättiin täsmälliset tiedostot ja riviviitteet kaikille olennaisille havainnoille.
- Selvennettiin, mitkä tiedostot kuuluivat lähde- ja testikatselmukseen.
- Erotettiin oikeat koodiviat, testaukselliset puutteet ja vahvuudet.
- Tarkennettiin oppivan tekoälyn virheellisen ehdon kuvaus.
- Lisättiin lista kaikista läpikäydyistä tiedostoista.
- Havaintojen korjausehdotukset muotoiltiin konkreettisiksi toteutuksiksi.

## Löydökset

### 1. API sallii tekoälyvastustajan siirron lähettämisen

**Tiedosto:** `web_app.py:62`

**Havainto:** API lukee `opponent_move`-kentän ja välittää sen peliluokalle kaikissa pelimuodoissa. Kaksinpelin validointi sallii kentän vain pelimuodossa `a`, mutta toiminnallinen ohitus ei estä kentän lähettämistä muille pelimuodoille.

**Vaikutus:** Asiakas voi välittää tekoälyn sijaan oman vastustajansa siirron API:n kautta. Tällöin tekoäly ei aina ole toteutuksen määräystä vastaava vastustaja.

**Korjaus:** Palauta virhe, jos tekoälypelimuodoissa `b` tai `c` vastaanotetaan `opponent_move`-kenttä. Älä välitä kenttää peliluokalle näissä pelimuodoissa.

### 2. Oppivan tekoälyn valintaehdot ovat virheellisiä

**Tiedosto:** `tekoaly_parannettu.py:43`

**Havainto:** Ehdossa käytetään loogista tai-operaattoria:

- jos `kivi > paperi` tai `kivi > sakset`, palautetaan paperi
- jos `paperi > kivi` tai `paperi > sakset`, palautetaan sakset
- muutoin palautetaan kivi

Näin siirto voidaan valita laskurin ollessa suurempi vain yhtä toista vaihtoehtoa vastaan, vaikka se ei ole kaikkien muiden joukossa eniten esiintynyt.

**Korjaus:** Käytä ehtoja, jotka vertaavat laskuria kumpaankin muuhun laskuriin:

```python
if k > p and k > s:
    return "p"
elif p > k and p > s:
    return "s"
else:
    return "k"
```

Lisää tasapelitapaukselle määrämätön mutta testattu sääntö.

### 3. Muistin koko ei ole validoitu

**Tiedosto:** `tekoaly_parannettu.py:3`

**Havainto:** Luokka hyväksyy minkä tahansa muistin koon. Nolla tai negatiivinen arvo voi aiheuttaa virheellisen muistitilan tai indeksivirheen.

**Korjaus:** Tarkista konstruktorissa:

```python
if muistin_koko <= 0:
    raise ValueError("Muistin koon on oltava positiivinen")
```

Lisää myös yksikkötestit nollalle, negatiiviselle ja puuttuvan muistin tapauksille.

### 4. Pelisessioita ei poisteta

**Tiedosto:** `web_app.py:10`

**Havainto:** `web_app.py:36` lisää jokaisen pelin globaaliin `pelit`-sanakirjaan, mutta koodissa ei ole poistomekanismia. Päättyneitä pelejä ei poisteta `web_app.py:101` paluuhetkellä.

**Vaikutus:** Pitkäaikainen käyttö kasvattaa prosessin muistinkäyttöä loputtomasti.

**Korjaus:** Poista peli sen päättymisen jälkeen. Vaihtoehtoisesti lisää istunnolle aikakatkaisu ja rajallinen säilytys.

### 5. Tuomarin ja tekoälyn riippuvuudet luodaan suoraan luokista

**Tiedostot:**

- `kivi_paperi_sakset.py:5`
- `kps_tekoaly.py:7`
- `kps_parempi_tekoaly.py:7`

**Havainto:** Peliluokat luovat käytettävän tuomarin tai tekoälyn suoraan konstruktorissa. Tämä yhdistää sovelluslogiikan konkreettisiin toteutuksiin.

**Korjaus:** Tuo tuomari ja tekoäly konstruktoriparametreina. Säilytä `tehdas_index.py` pelimuotojen luontipaikkana, mutta tee luokista riippumattomia injektoitavien rajapintojen suhteen.

### 6. Oppivan tekoälyn käyttäytymistä ei testata riittävästi

**Tiedosto:** `acceptance.robot:39`

**Havainto:** Testi tarkistaa vain siirron ja tuloksen mahdolliset arvot. Se ei todista, että tekoäly tallentaa siirtoja, löytää viimeisimmän siirron toistumisen tai valitsee vastauksen odotetulla tavalla.

**Korjaus:** Lisää suorat yksikkötestit:

- muistinsa etuliite pitää ennen toista siirtoa
- muistissa säilytetään vain viimeiset siirrot
- eniten esiintyvän siirron vastaus valitaan oikein
- tasatilanne valitsee määritellyn siirron
- muisti on täysi ja vanhin siirto poistetaan

### 7. Reunatapauksia ei testata riittävästi

**Tiedosto:** `acceptance.robot:47`

**Havainto:** Tuntematon pelimuoto ja virheellinen siirto testataan, mutta puuttuvat testit esimerkiksi:

- puuttuva JSON-payload
- väärä JSON-rakenne
- tuntematon pelitunnus
- puuttuva siirto
- kaksi pelaajaa mutta puuttuva `opponent_move`
- `opponent_move` tekoälypelimuodossa
- piste- ja erätason tasapelitilan pitkät juoksut
- jo päättynyt ottelu

**Korjaus:** Lisää API-testit vastauskoodien `400`, `404` ja `409` lisäksi epävalidille JSON-rakenteelle ja pelimuodon sääntöjä rikkovalle syötteelle.

## Vahvuudet

- Sovellus käynnistetään asetuksella `debug=False` `web_app.py:122`.
- Kovakoodattuja salaisuuksia ei havaittu.
- Siirrot validoidaan sekä API:ssa `web_app.py:64` että pelilogiikassa `kivi_paperi_sakset.py:29`.
- JavaScript käyttää `textContent`-ominaisuutta `game.js:134`, eikä käyttäjän syötteitä lisätä HTML-syntaksiin.
- Projektissa ei ole SQL-kyselyjä, joten suoraa SQL-injektioriskiä ei ole.
- Testit kattavat erän ja ottelun päättymisehdot sekä uudelleenpeluun liittyviä selaintiloja.
- Robot Framework -testit käyttävät selkeitä käyttäytymistä vahvistavia assertteja keskeisissä pelitilanteissa.
- Projektissa on käytössä `uv`, lukittu `uv.lock` ja selkeä testiriippuvuuksien ryhmä `pyproject.toml`.

## Läpikäydyt tiedostot

- `AGENTS.md`
- `.gitignore`
- `.python-version`
- `pyproject.toml`
- `uv.lock`
- `README.md`
- `katselmointi.prompt.md`
- `SKILL.md`
- `index.py`
- `kivi_paperi_sakset.py`
- `kps_parempi_tekoaly.py`
- `kps_pelaaja_vs_pelaaja.py`
- `kps_tekoaly.py`
- `tehdas_index.py`
- `tekoaly.py`
- `tekoaly_parannettu.py`
- `tuomari.py`
- `web_app.py`
- `index.html`
- `game.js`
- `styles.css`
- `acceptance.robot`