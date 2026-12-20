\---

description: 'Katselmoi koodi kurssin periaatteiden mukaan'

agent: 'ask'

\---

Katselmoi projektin koodi ja raportoi löydökset listana:



\- katselmoi koko projekti, älä rajaa katselmointia git diffiin eli viimeisimpiin muutoksiin

\- muodosta ensin luettelo kaikista lähdekoodi- ja testitiedostoista ja käy jokainen läpi kokonaan

\- tee katselmointi itse, älä delegoi sitä aliagentille

\- älä muuta tiedostoja katselmoinnin aikana

\- älä keksi löydöksiä tai rivinumeroita, vaan perusta kaikki lukemaasi koodiin

\- toisteinen koodi ja DRY-periaatteen rikkomukset

\- turhat ja konkreettiset riippuvuudet, esim. puuttuva riippuvuuksien injektointi tai perintä koostamisen sijaan

\- kerrosten riippuvuussuunta ja kerrosten ohittaminen

\- koheesio ja single responsibility, esim. liian montaa asiaa tekevät metodit ja luokat

\- kapselointi, selkeys ja yksinkertaisuus

\- koodihajut, esim. pitkät metodit ja kuollut koodi

\- moduulit ja funktiot, joille ei ole testejä

\- testaavatko testit käyttäytymistä, onko niissä mielekkäitä assertteja ja ovatko ne riippumattomia ja deterministisiä

\- onko reunatapaukset ja virhetilanteet testattu

\- onko koodi testattavaa, esim. stubit ja injektointi

\- onko sovellus käynnistetty `debug=True`-asetuksella

\- kovakoodatut salaisuudet, esim. salasanat, avaimet, tokenit ja `SECRET\_KEY`

\- käyttäjän syötteen validointi, erityisesti SQL-injektio ja XSS

\- kerro jokaisesta löydöksestä tiedosto ja rivit, havainto ja korjausehdotus

\- luettele raportin lopussa kaikki läpikäydyt tiedostot

