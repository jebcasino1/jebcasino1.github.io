# JebCasino

Strona (Banan Slot) + mod Fabric 1.21.11, który jest botem: widzi wpłaty `/pay`, wysyła wypłaty, rusza się i pisze wiadomość pod klawiszem P.

- `index.html` – strona (GitHub Pages: https://jebcasino.github.io)
- `config.json` – adres bota (tunel), edytuj po zmianie adresu
- `mod/` – kod moda; `mod/build.bat` (Windows) albo `mod/build.sh` (Linux/Mac) pobiera Javę 21 + Gradle i buduje `mod/dist/*.jar`
- `.github/workflows/build.yml` – GitHub sam buduje moda po każdym wgraniu zmian (Actions → ostatni przebieg → Artifacts → jebcasino-mod)

## Config moda (`.minecraft/config/jebcasino.json`)
| pole | opis |
|---|---|
| `botNick` | nick bota, na który gracze robią /pay |
| `wiadomoscP` | co bot pisze po wciśnięciu P (zaczyna się od `/` = komenda) |
| `ruchCoSekund` | co ile sekund bot robi ruch (O włącza/wyłącza) |
| `wzorPlatnosci` | regex wiadomości o otrzymanej wpłacie (musi pasować do Twojego serwera) |
| `port` | port serwera API (domyślnie 8080) |
| `allowedOrigin` | skąd wolno wołać API; domyślnie `https://jebcasino.github.io` |
