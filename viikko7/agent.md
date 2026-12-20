Päätyikö agentti toimivaan ratkaisuun, ja miten varmistuit siitä?

&#x09;Päätyi ainakin suurimmalta osin. Tein manuaalista testausta, luin agentin luomat testit ja totesin että kattoivat ainakin päätoiminnallisuuden.

Kuinka paljon jouduit ohjaamaan agenttia matkan varrella?

&#x09;Annoin agentin tehdä paljon, change->test->fix->test syklejä sen sijaan että annoin paljon ohjausta. Joten en.

Kuinka hyviä agentin tekemät testit olivat?

&#x09;Ne olivat ihan hyvät testaamaan käyttöliittymää ja ongelmatapauksia pelisääntöjen kannalta, mutta eivät testanneet "tekoaly" toiminnallisuutta ollenkaan. Tämä on siksi että se oli kurssimateriaalia, ja sen käyttäytyminen oli mielestäni taattu.

Onko agentin tekemä koodi ymmärrettävää, ja miten agentti muutti edellisessä tehtävässä tekemääsi koodia?

&#x09;Oli ymmärrettävää, muutti lisäämällä funktionaliteettia vanhan tekemäni koodin pohjalle. Muutokset oli melkein ainoastaan kivi\_paperi\_sakset.py tiedostossa.

Oliko itse tehtävän muutoksen tekeminen helppoa?

&#x09;Ei super, mutta ei myöskään yhtään mahdotonta. Kesti aikaa saada selville miten koodi toimii agentin muutosten jälkeen. Tämä myös johti siihen että tein "huonon" implementaation tehtävän suorittamiseksi.

Noudattiko agentti prompt-tiedoston ohjeita? Miten varmistit sen, ja pitikö prompt-tiedostoa muuttaa?

&#x09;En tiedä noudattiko se kaikkia haluamiani tarkistuspointteja, mutta kertoi hyvin lopussa mitä tietoja tarkistanut. Pyysin pientä parannusta ja uutta tarkistusta, ja sitten pyysin luomaan raportin siitä mitä muutoksia oli raporttien välillä ja mitä yhteistä.

Mitä katselmointi löysi, ja olivatko löydökset aiheellisia?

&#x09;Löysi "haavoittuvuuden" jossa pelaaja voi välittää tekoälyn sijaan oman vastustajansa siirron API:n kautta.

&#x09;tekoaly\_parannettu koodista mahdollisia koodin parannuspisteitä:

&#x09;	valintaehdot ovat virheellisiä tekoaly\_parannettu.py:43

&#x09;	muistin koko ei ole validoitu

&#x09;Ja muuta lisää jotka voit tarkistaa katselmointi-raportti tiedostosta.

Mitä uutta opit?

&#x09;Kuinka vaikeaa voi olla toteuttaa toiminnallisuutta ilman hyvää ideaa siitä miten se pitäisi toteuttaa AI agentin kanssa. Se tekee asioita jotka eivät ole helpoin tai paras tapa usein, ja joudut revertata commitin tai discardata muutoksen ja aloittaa uudestaan.

