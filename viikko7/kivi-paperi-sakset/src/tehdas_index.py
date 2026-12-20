from kps_pelaaja_vs_pelaaja import KPSPelaajaVsPelaaja
from kps_tekoaly import KPSTekoaly
from kps_parempi_tekoaly import KPSParempiTekoaly

def luo_peli(vastasus):
    if vastasus == "a":
        return KPSPelaajaVsPelaaja()
    elif vastasus == "b":
        return KPSTekoaly()
    elif vastasus == "c":
        return KPSParempiTekoaly()
    return None