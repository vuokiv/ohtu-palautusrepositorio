from kivi_paperi_sakset import KiviPaperiSakset


class KPSParempiTekoaly(KiviPaperiSakset):
    def _toisen_siirto(self, ensimmaisen_siirto, tekoaly, parempitekoaly):
        tokan_siirto = parempitekoaly.anna_siirto()
        print(f"Tietokone valitsi: {tokan_siirto}")
        parempitekoaly.aseta_siirto(ensimmaisen_siirto)
        return tokan_siirto