<p align="center">
  <img src="wwwroot/assets/readme_assets/top-Banner.png" width="100%">
</p>

# Krisis - semesterprosjekt BAC-IT - UiA

Krisis er et semesterprosjekt laget av gruppe 14 på bachelor i IT og informasjonssystemer ved Universitetet i Agder, høsten 2026. Oppdragsgivere er Heimevernet og Kartverket.

I en krise trenger Heimevernet raskt oversikt over hvilke ressurser som finnes, og hvor de trengs. Krisis samler dette på ett sted. Privatpersoner og bedrifter kan tilby ressurser, som kjøretøy, maskiner, strømaggregat og personell, og Heimevernet kan melde behov. Alt vises på et kart. I portalen kobler Heimevernet og administratorer hvert behov til en ressurs som kan dekke det, og følger koblingen til behovet er løst.

Appen er laget med ASP.NET Core MVC og MariaDB, og kjører i Docker.

Du kan prøve appen uten å installere noe på [krisis.voidrift.no](https://krisis.voidrift.no/).

## Medlemmer [G14]

<!-- Hvert medlem legger inn en egen rad med GitHub-brukernavn og fullt navn. -->
| GitHub-brukernavn | Fullt navn |
|---|---|
| [dvnnyle](https://github.com/dvnnyle) | Danny Nguyen Le |
| JosephMTP | Joseph Trung Minh Pham |
| [ekkkxs](https://github.com/ekkkxs) | Nikolai Muldsvor |
| erikhki | Erik Hodneland Kildehaug |
| [Rahmanudin123](https://github.com/Rahmanudin123) |Rahmanudin Manan
| [Hasanerdogan06](https://github.com/ditt-Hasanerdogan06) | Hasan Burhan Erdogan |




## Kom i gang

Du trenger [Docker Desktop](https://www.docker.com/products/docker-desktop/) og [Git](https://git-scm.com/downloads). Start Docker Desktop før du kjører kommandoene under.

**1. Hent koden**

```bash
git clone https://github.com/dvnnyle/azir-semproGH.git
cd azir-semproGH
```

Har du ikke Git, kan du laste ned koden fra GitHub med Code → Download ZIP, pakke den ut og åpne en terminal i mappen.

**2. Start**

Kopier kommandoene som de står, eller bytt ut databasepassordene mellom anførselstegnene med dine egne. Bruk bare bokstaver, tall og bindestrek. Databasen husker passordene fra første oppstart, så bruk de samme hver gang.

Windows (PowerShell):

```powershell
$env:MYSQL_ROOT_PASSWORD = "root123"
$env:DB_APP_PASSWORD = "app123"
docker compose up -d --build
```

Mac og Linux:

```bash
export MYSQL_ROOT_PASSWORD="root123"
export DB_APP_PASSWORD="app123"
docker compose up -d --build
```

**3. Åpne appen**

Første gang tar det noen minutter. Gå så til `http://localhost:8080` og logg inn med en testbruker under.

Stopp appen med `docker compose down`. Feilsøking, lokal utvikling uten Docker og testene står i [Oppsett og konfigurering](Documentation/oppsett.md).

## Testbrukere

Disse opprettes automatisk når appen kjører i Development, som er standard med `docker-compose.yml`. De er bare for lokal testing.

| Rolle | E-post | Passord |
|---|---|---|
| Admin | `admin@krisis.no` | `!Krisis123` |
| Heimevernet | `bruker@heimevernet.no` | `!Heimervernet123` |
| Privatperson | `privat@krisis.no` | `!Privat123` |

Admin og Heimevernet kommer til portalen etter innlogging, og Privatperson kommer til kartet. Nye brukere kan registrere seg selv på `/register` og får rollen Privatperson. Se [Brukere og roller](Documentation/brukere.md) for hva hver rolle kan gjøre.

## Dokumentasjon

| Side | Innhold |
|---|---|
| [Oppsett og konfigurering](Documentation/oppsett.md) | Krav, miljøvariabler, lokal utvikling, testene og feilsøking |
| [Brukere og roller](Documentation/brukere.md) | Rollene, testbrukerne, nye kontoer og hvordan roller gis |
| [Arkitektur, funksjoner og navigasjon](Documentation/arkitektur.md) | Oppbygging, controllers, database, funksjoner, statusflyt og hvordan man navigerer per rolle |
| [Sikkerhet](Documentation/sikkerhet.md) | Tilgangskontroll, innlogging, validering, headere, HTTPS og begrensning av forsøk |
| [Testing](Documentation/testing.md) | Automatiske tester, sikkerhetssjekker, manuelle tester og brukervennlighetstester, med resultater |
| [Database](Data/sql/README.MD) | SQL-skriptene, ER-diagram og domenemodell |
| [Bruk av KI](Documentation/bruk-av-ki.md) | Verktøy, hva de ble brukt til, eksempler på prompts og hva vi lærte |
| [Git-flyt for gruppa](howToRun.md) | Branch, commit og pull request |

## Bruk av KI

Vi har brukt GitHub Copilot, Claude og ChatGPT som hjelp i utviklingen. Hva vi brukte dem til, eksempler på prompts og hva vi lærte, står i [Bruk av KI](Documentation/bruk-av-ki.md).

## Lenker

- [Nettsiden](https://krisis.voidrift.no/)
- [GitHub](https://github.com/dvnnyle/azir-semproGH)
- [Trello](https://trello.com/b/9TofOcKn/azir-semproTL)
- [Figma](https://www.figma.com/design/43vJYUOC0oBQ4l5ZFmEe3o/azir-semproFM?t=pe3a3mwMyu3gA6o4-1)

<p align="center">
  <img src="wwwroot/assets/readme_assets/bottom-banner.png" width="100%">
</p>
