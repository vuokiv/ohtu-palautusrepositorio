from tehdas_index import luo_peli


def main():
    while True:
        print("Valitse pelataanko"
              "\n (a) Ihmistä vastaan"
              "\n (b) Tekoälyä vastaan"
              "\n (c) Parannettua tekoälyä vastaan"
              "\nMuilla valinnoilla lopetetaan"
              )

        vastaus = input()
        peli = luo_peli(vastaus)
        if peli is None:
            break
        print("Erän voittaa kolmella kierrosvoitolla ja vähintään kahden voiton johdolla.")
        print("Ottelun voittaa kolmella erävoitolla ja vähintään kahden erän johdolla.")
        print("Virheellinen siirto lopettaa pelin.")
        peli.pelaa()




if __name__ == "__main__":
    main()
