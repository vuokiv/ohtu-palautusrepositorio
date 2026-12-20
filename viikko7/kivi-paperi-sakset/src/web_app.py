from uuid import uuid4

from flask import Flask, jsonify, render_template, request

from tehdas_index import luo_peli
from tuomari import Tuomari


app = Flask(__name__)
pelit = {}
SIIRROT = {"k", "p", "s"}


@app.get("/")
def etusivu():
    return render_template("index.html")


@app.get("/api/health")
def terveys():
    return jsonify({"status": "ok"})


@app.post("/api/games")
def aloita_peli():
    tiedot = request.get_json(silent=True) or {}
    if not isinstance(tiedot, dict):
        return jsonify({"error": "Pelitiedot ovat virheelliset"}), 400

    pelityyppi = tiedot.get("mode")
    peli = luo_peli(pelityyppi)

    if peli is None:
        return jsonify({"error": "Tuntematon pelimuoto"}), 400

    pelitunnus = str(uuid4())
    pelit[pelitunnus] = {
        "peli": peli,
        "tuomari": Tuomari(),
        "pelityyppi": pelityyppi,
    }

    return jsonify({"game_id": pelitunnus, "mode": pelityyppi})


@app.post("/api/games/<pelitunnus>/rounds")
def pelaa_kierros(pelitunnus):
    pelitila = pelit.get(pelitunnus)
    if pelitila is None:
        return jsonify({"error": "Peliä ei löydy"}), 404

    peli = pelitila["peli"]
    tuomari = pelitila["tuomari"]
    if peli.voittaja(tuomari) is not None:
        return jsonify({"error": "Peli on jo päättynyt"}), 409

    tiedot = request.get_json(silent=True) or {}
    if not isinstance(tiedot, dict):
        return jsonify({"error": "Kierroksen tiedot ovat virheelliset"}), 400

    pelaajan_siirto = tiedot.get("move")
    vastustajan_siirto = tiedot.get("opponent_move")
    if not isinstance(pelaajan_siirto, str) or pelaajan_siirto not in SIIRROT:
        return jsonify({"error": "Siirron pitää olla k, p tai s"}), 400

    if pelitila["pelityyppi"] == "a" and (
        not isinstance(vastustajan_siirto, str) or vastustajan_siirto not in SIIRROT
    ):
        return jsonify({"error": "Toisen pelaajan siirron pitää olla k, p tai s"}), 400

    aiemmat_pisteet = tuomari.ekan_pisteet, tuomari.tokan_pisteet, tuomari.tasapelit

    try:
        vastustajan_siirto = peli.pelaa_kierros(
            pelaajan_siirto,
            tuomari,
            vastustajan_siirto,
        )
    except ValueError as virhe:
        return jsonify({"error": str(virhe)}), 400

    if tuomari.ekan_pisteet > aiemmat_pisteet[0]:
        tulos = "player"
    elif tuomari.tokan_pisteet > aiemmat_pisteet[1]:
        tulos = "opponent"
    else:
        tulos = "tie"

    voittaja = peli.voittaja(tuomari)

    return jsonify({
        "move": pelaajan_siirto,
        "opponent_move": vastustajan_siirto,
        "result": tulos,
        "finished": voittaja is not None,
        "winner": voittaja,
        "score": {
            "player": tuomari.ekan_pisteet,
            "opponent": tuomari.tokan_pisteet,
            "ties": tuomari.tasapelit,
        },
    })


def main():
    app.run(host="127.0.0.1", port=5000, debug=False)


if __name__ == "__main__":
    main()
