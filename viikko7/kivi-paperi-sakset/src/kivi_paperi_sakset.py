from tuomari import Tuomari

class KiviPaperiSakset:
    def pelaa(self):
        tuomari = Tuomari()

        ekan_siirto = self._ensimmaisen_siirto()
        tokan_siirto = self._toisen_siirto(ekan_siirto)

        while (
            self._onko_ok_siirto(ekan_siirto)
            and self._onko_ok_siirto(tokan_siirto)
        ):
            self.pelaa_kierros(ekan_siirto, tuomari, tokan_siirto)
            print(tuomari)

            if self.voittaja(tuomari) is not None:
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
        self._kirjaa_eran_voitto(tuomari)
        return tokan_siirto

    def voittaja(self, tuomari):
        if tuomari.ekan_erat >= 3 and tuomari.ekan_erat >= tuomari.tokan_erat + 2:
            return "player"
        if tuomari.tokan_erat >= 3 and tuomari.tokan_erat >= tuomari.ekan_erat + 2:
            return "opponent"
        return None

    def _kirjaa_eran_voitto(self, tuomari):
        if (
            tuomari.ekan_pisteet >= 3
            and tuomari.ekan_pisteet >= tuomari.tokan_pisteet + 2
        ):
            tuomari.ekan_erat += 1
        elif (
            tuomari.tokan_pisteet >= 3
            and tuomari.tokan_pisteet >= tuomari.ekan_pisteet + 2
        ):
            tuomari.tokan_erat += 1
        else:
            return

        tuomari.ekan_pisteet = 0
        tuomari.tokan_pisteet = 0

    def _ensimmaisen_siirto(self):
        return input("Ensimmäisen pelaajan siirto: ")
    
    def _toisen_siirto(self, ensimmaisen_siirto):
        raise Exception("Tämä metodi pitää korvata aliluokassa")

    def _onko_ok_siirto(self, siirto):
        return siirto == "k" or siirto == "p" or siirto == "s"