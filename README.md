# JebCasino

Strona (Banan Slot) + mod Fabric 1.21.11, który jest botem: widzi wpłaty `/pay`, wysyła wypłaty, rusza się i pisze wiadomość pod klawiszem P.

- `index.html` – strona (GitHub Pages: https://jebcasino1.github.io)
- `config.json` – adres bota (tunel ngrok); ustawia się go skryptem `ustaw-ngrok.bat` / `ustaw-ngrok.sh`
- `mod/` – kod moda; `mod/build.bat` (Windows) albo `mod/build.sh` (Linux/Mac) pobiera Javę 21 + Gradle i buduje `mod/dist/*.jar`

## Jak to działa

```
gracz → jebcasino1.github.io (strona) ──► adres z config.json (tunel ngrok) ──► mod w Minecrafcie (API na 127.0.0.1:8080)
```

Mod uruchamia na Twoim komputerze małe API (port 8080). Ngrok wystawia je do internetu pod stałym adresem `https://…ngrok-free.app`, a strona na GitHubie czyta ten adres z `config.json` i do niego wysyła logowanie, spiny i wypłaty.

## Podłączenie ngroka (jednorazowo)

1. Załóż konto na ngrok.com, zainstaluj ngroka i wpisz token z panelu: `ngrok config add-authtoken TWÓJ_TOKEN`.
2. Wgraj do Minecrafta nowego moda (`mod/build.bat` → `mod/dist/*.jar` do `.minecraft/mods`) i uruchom grę.
3. W drugim oknie uruchom tunel: `ngrok http 8080`
   (konto darmowe ma jedną stałą domenę typu `nazwa.ngrok-free.app` – nie zmienia się po restarcie, więc kolejne kroki robisz raz).
4. Uruchom `ustaw-ngrok.bat` (Linux/Mac: `./ustaw-ngrok.sh`). Skrypt pyta lokalnego ngroka o adres, wpisuje go do `config.json` i na życzenie robi `git commit` + `git push`.
   Ręcznie: w `config.json` wpisz `{"api": "https://TWOJA-DOMENA.ngrok-free.app"}` i wrzuć plik na GitHuba.
5. Po 1–2 minutach (GitHub Pages) strona działa. Test tunelu bez strony:
   `curl -H "ngrok-skip-browser-warning: 1" https://TWOJA-DOMENA.ngrok-free.app/api/ping` → `{"ok":true,"bot":"…","online":true}`.

Mod sam wykrywa tunel ngroka (co 15 s) i po wejściu na serwer wypisuje na czacie adres bota; zapisuje też gotowy plik `.minecraft/config/jebcasino-config.json` (to jest zawartość `config.json` dla strony). Wyłączysz to przez `"ngrokAuto": false`.

Każdy raz potrzebny jest włączony: Minecraft z modem (wejście na serwer) **i** `ngrok http 8080`. Bez któregoś strona pokaże „Brak połączenia z botem”.

### Uwagi
- Strona musi leżeć w repo o nazwie `NAZWA-KONTA.github.io` (dla konta `jebcasino1`: `jebcasino1.github.io`), inaczej GitHub da jej adres z dopiskiem `/nazwa-repo/`. Włącz ją w Settings → Pages (branch `main`, folder `/ (root)`).
- Darmowe konto ngrok ma jedną stałą domenę: weź ją w panelu ngroka (Domains) i uruchamiaj tunel jako `ngrok http --url=TWOJA-DOMENA 8080`.
- Darmowy ngrok pokazuje stronę ostrzegawczą tylko komuś, kto otwiera sam adres ngroka w przeglądarce. Zapytania strony z GitHuba omijają ją nagłówkiem `ngrok-skip-browser-warning` (strona i mod już to obsługują).
- Gracze wchodzą na `https://jebcasino1.github.io`, a nie na adres ngroka (tam mod serwi tę samą stronę, ale wtedy każde wejście zużywa ~1 MB transferu z limitu ngroka).
- Jeśli strona stoi pod inną domeną niż `jebcasino1.github.io`, wpisz ją w `allowedOrigin` (można kilka po przecinku).

## Klawisze w grze (zmienisz je w Opcje → Sterowanie → Różne)
| klawisz | działanie |
|---|---|
| Numpad 0 | otwiera panel bota (zakładki: Status, Ustawienia, Dane) |
| P | bot od razu pisze wiadomość z `wiadomoscP` (poza tym robi to sam co kilka sekund, patrz `autoWiadomosc`) |
| O | włącza/wyłącza ruch bota |
| U | włącza/wyłącza automatyczne wysyłanie wiadomości (co `wiadomoscCoSekund` s) |

## Panel w grze (GUI)
Otwierasz go klawiszem Numpad 0 albo w Mod Menu: JebCasino Bot → przycisk konfiguracji.

- **Status** – nick bota, czy jest online, adres API i ngrok, liczba kont, suma sald; przyciski: ruch ON/OFF, wyślij wiadomość (P), kopiuj adres API, kopiuj `config.json` dla strony.
- **Ustawienia** – wszystkie pola configu (nick bota, wiadomość pod P, ruch, maksymalna stawka, `allowedOrigin`, regex wpłaty i błędu wypłaty, port) z walidacją i zapisem do `jebcasino.json`. Zmiany działają od razu, oprócz portu (po restarcie gry).
- **Dane** – najwyższe salda, kolejka wypłat, ręczna korekta salda gracza (np. `500k`, `1m`) i przycisk „Zwróć kolejkę wypłat" (anuluje czekające wypłaty i oddaje kwoty na salda).

Mod Menu jest potrzebny tylko do kompilacji przycisku konfiguracji (`modCompileOnly` w `mod/build.gradle`); w grze mod działa też bez niego.

## Config moda (`.minecraft/config/jebcasino.json`)
Plik tworzy się przy pierwszym uruchomieniu; zmiana domyślnych wartości w kodzie nie nadpisze już istniejącego pliku, więc nick zmieniasz też w nim (albo usuń plik, a mod stworzy nowy).

| pole | opis |
|---|---|
| `botNick` | nick bota, na który gracze robią /pay (domyślnie `JebCasino2Bw1`; strona bierze go z moda, więc nigdzie indziej go nie wpisujesz) |
| `wiadomoscP` | co bot pisze po wciśnięciu P (zaczyna się od `/` = komenda) |
| `autoWiadomosc` | `true` = bot sam wysyła `wiadomoscP` co `wiadomoscCoSekund` sekund (włączysz/wyłączysz też klawiszem U lub w panelu) |
| `wiadomoscCoSekund` | co ile sekund bot wysyła wiadomość (domyślnie 5; uwaga na antyspam serwera) |
| `ruchCoSekund` | co ile sekund bot robi ruch (O włącza/wyłącza) |
| `wzorPlatnosci` | regex wiadomości o otrzymanej wpłacie (musi pasować do Twojego serwera) |
| `port` | port serwera API (domyślnie 8080; po zmianie użyj go też w `ngrok http PORT`) |
| `allowedOrigin` | skąd wolno wołać API; domyślnie `https://jebcasino1.github.io`; kilka adresów po przecinku, `*` = każda strona |
| `maxStawka` | największa stawka jednego spinu (domyślnie 500000); ustaw tak, żeby największa możliwa wygrana (do ok. 200× stawki) nie przekraczała salda bota |
| `wzorBledu` | regex komunikatu serwera, gdy `/pay` się nie uda (np. brak pieniędzy u bota). Gdy pasuje w ciągu 8 s od wypłaty, kwota wraca na saldo gracza. Pusty = wyłączone |
| `ngrokAuto` | `true` = mod sam wykrywa tunel ngroka i pokazuje adres w czacie |
