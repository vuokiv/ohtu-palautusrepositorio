# Kivi, paperi, sakset

## Käyttöliittymän käynnistys

Asenna riippuvuudet uv:lla ja käynnistä Flask-palvelin:

```powershell
uv sync --group test
uv run --directory src python web_app.py
```

Avaa sitten http://127.0.0.1:5000 selaimessa.

## Robot Framework -testit

Testit käynnistävät palvelimen automaattisesti ja sulkevat sen testien jälkeen:

```powershell
uv run robot tests/acceptance.robot
```
