Miten tekoälyn käyttösi muuttui kurssin aikana?

    Pyrin muuttamaan toteutustapaa pieniin muutoksiin sekä hyvin määriteltyihin parannuksiin. En aina laiskuudestani seurannut tätä ja se johti paljon pidempään toteutusaikaan kun ongelmia syntyi.

Missä tekoäly auttoi eniten, ja missä siitä oli haittaa?

    Auttoi staattisessa koodin analyysissä, löytämään ongelmia ja nopeutti huomattavasti testien luomista. Oli haittaa koodin ymmärtämisessä kun kehityksen tahti oli niin nopea etten voinut sitä seurata samalla kun toteutus tapahtui. Tarkoitti sitä että olen itse se bottleneck käyttätavassa ja ideaalisti sitä pitäisi muuttaa että en hidastaisi toteutusta.

Mitkä kurssilla opituista ohjelmistotuotannon käytänteistä ovat mielestäsi tärkeimpiä agentteja käytettäessä?

    Erittäin tärkeätä on mielestäni sandboxata agentin työympäristö. Rajoittaa käyttöoikeudet ja varmistaa käyttötarkoitus. Koodia kirjoitellessa, tekoälyagenttien hyödyntäminen koodin analyysiin, ja pienien ymmärrettävien muutosten tekeminen helpottaa ihmisen tarkistusta. Pyrkimys ymmärtämään joka vaiheessa auttaa projektin etenemistä vaikka hidastaakin tekoälyagentin touhua.
    (/tangent :P) Tietoturvasta ylipäätään mietin että miten pienten tai keskikokoisten yritysten on tarkoitus tehdä riittävää tarkastelua ja testaamista tietoturvariskien kannalta, kun heidän hallussaan olevat tekoälymallit ovat yhtä hyviä kuin mahdollisten hyökkääjien. On helpompaa löytää jokin yksi virhe kuin varmistaa että ei ole yhtään virhettä tai design ongelmaa implementaatiossa. Ei heillä ole varaa maksaa suuresta määrästä penetraatiotestauksesta, ai agent swarm tyyppisestä testauksesta e.g. mitä tässä käytettiin: https://openai.com/index/a-thousand-fewer-paths-to-root/. 

Minkälaiset pelisäännöt tekoälyn käytölle sopisit miniprojektisi tiimin kanssa, tai tulevassa työpaikassasi?

    Kaikki koodi minkä hyväksyt tekoälyn tuottaman, on sinun koodiasi. Olet vastuussa sen toiminnasta ja turvallisuudesta. Varmistetaan ettei agenteilla ole mahdollisuutta päästä käsiksi haitalliseen tietoon, ja parannetaan projektia pieninä, ymmärrettävinä ja konkreettisina askeleina. Tavoitteena olisi turvallinen, luotettava ja toimiva toteutustapa, mutta en tiedä tuleeko sitä olemaan mahdollista toteuttaa tulevaisuudessa niin, jos kehityksen tahdin oletetaan nousevan vielä paljon nykyisestä. Tiedän kavereita nopeasti kasvavassa firmassa jotka ovat olleet siinä pisteessä että odotetaan työtuotosta niin paljon että tulle "aivokärähdys", kun pitää painotella 4:jää ei tekoälyagenttia jotka tekee eri projekteihin muutoksia. (Voi olla vain bad management.)

Miten tekoälyn käyttö vaikutti siihen, kuinka paljon keskustelitte koodista ja ratkaisuista tiimin kanssa?

    Hyväksiluin projektin. Yleisestä kokemuksesta sanon että vähemmän keskustellaan yhdessä toteutustavasta ja mahdollisista ratkaisuista, ja annetaan yksilön hieman enemmän löytää hyvä ratkaisu yksinkin tekoälyn avulla. Luulen että ylipäätään siirrytään siihen että yksittäisellä kehittäjällä on suurempi vastuu, ja oletetaan että hän osaa toimia laajemmassa numerossa rooleja, kun käyttää tekoälyagentteja osana työtään. 


Tekoälyagentti on erinomainen työkalu kun teke prototyyppejä, ideoita ja MVP versioita ohjelmistoista tai ratkaisuista. Sen avulla nopeasti tuottaa design dokumentteja, joiden perusteella voi luoda spec dokumentteja joiden avulla voi luoda prototyypin, josta saamalla palautteella niin parantaa. Pienen kokoisen ongelman ratkaisussa tämä toimii tosi suvujasti, mutta jos lähtee tekemään jotain paljon laajempaa niin helposti töyssää ongelmissa kun sinä tekijänä et ymmärrä koodin specifi ongelmia, ja tekoäly agentti/agentit eivät saa sitä itse ratkaistua. Sama pätee kuin ennenkin, hyvä paloittelu (decomposition) auttaa toteuttamaan suurenkin ratkaisun kunhan tekee siitä yksi kerralla ratkaistavia pikku ongelmia. 