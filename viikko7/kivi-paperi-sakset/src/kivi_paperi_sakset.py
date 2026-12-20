from tuomari import Tuomari

class KiviPaperiSakset:
    def pelaa(self):
        tuomari = Tuomari()

        ekan_voitot = 0
        tokan_voitot = 0

        ekan_siirto = self._ensimmaisen_siirto()
        tokan_siirto = self._toisen_siirto(ekan_siirto)

        while (
            self._onko_ok_siirto(ekan_siirto)
            and self._onko_ok_siirto(tokan_siirto)
        ):
            tuomari.kirjaa_siirto(ekan_siirto, tokan_siirto)
            print(tuomari)

            if (
                tuomari.ekan_pisteet >= 3
                and tuomari.ekan_pisteet >= tuomari.tokan_pisteet + 2
            ):
                ekan_voitot += 1
                tuomari.ekan_pisteet = 0
                tuomari.tokan_pisteet = 0
            elif (
                tuomari.tokan_pisteet >= 3
                and tuomari.tokan_pisteet >= tuomari.ekan_pisteet + 2
            ):
                tokan_voitot += 1
                tuomari.ekan_pisteet = 0
                tuomari.tokan_pisteet = 0

            if self.voittaja(tuomari, ekan_voitot, tokan_voitot) is not None:
                break

            ekan_siirto = self._ensimmaisen_siirto()
            tokan_siirto = self._toisen_siirto(ekan_siirto)

        print("Kiitos!")
        print(tuomari)

    def pelaa_kierros(self, ekan_siirto, tuomari, tokan_siirto=None):
        if self.voittaja(tuomari) is not None:
            raise ValueError("Peli on jo päättynyt")

        if not self._onko_ok_siirto(ekan_siirto):
            raise ValueError("Ensimmäisen pelaajan siirron pitää olla k, p tai s")

        if tokan_siirto is None:
            tokan_siirto = self._toisen_siirto(ekan_siirto)

        if not self._onko_ok_siirto(tokan_siirto):
            raise ValueError("Toisen pelaajan siirron pitää olla k, p tai s")

        tuomari.kirjaa_siirto(ekan_siirto, tokan_siirto)
        return tokan_siirto

    def voittaja(self, tuomari, ekan_voitot, tokan_voitot):
        if ekan_voitot >= 3 and ekan_voitot >= tokan_voitot + 2:
            return "player"
        if tokan_voitot >= 3 and tokan_voitot >= ekan_voitot + 2:
            return "opponent"
        return None

    def _ensimmaisen_siirto(self):
        return input("Ensimmäisen pelaajan siirto: ")
    
    def _toisen_siirto(self, ensimmaisen_siirto):
        raise Exception("Tämä metodi pitää korvata aliluokassa")

    def _onko_ok_siirto(self, siirto):
        return siirto == "k" or siirto == "p" or siirto == "s"