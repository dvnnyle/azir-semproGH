# Oppsett og konfigurering

[Tilbake til README](../README.md)

Denne siden er for den som skal kjøre appen, for eksempel sensor. Den korte versjonen står under «Kom i gang» i README. Her står hva som trengs, hvordan du kjører appen utenfor Docker, og hva du gjør hvis noe går galt.

## Dette trenger du

| | Docker (anbefalt) | Lokal utvikling |
|---|---|---|
| [Docker Desktop](https://www.docker.com/products/docker-desktop/) | Ja | Ja, for databasen |
| [.NET 10 SDK](https://dotnet.microsoft.com/download/dotnet/10.0) | Nei | Ja |
| Ledige porter | 8080 (appen) og 3307 (databasen) | 5253 (appen) og 3307 (databasen) |

Begge portene publiseres bare på `127.0.0.1`, så appen og databasen er ikke tilgjengelige fra andre maskiner.

## Miljøvariabler

| Variabel | Brukes til | Må settes |
|---|---|---|
| `MYSQL_ROOT_PASSWORD` | Root-passordet til MariaDB | Ja, før `docker compose` |
| `DB_APP_PASSWORD` | Passordet til appbrukeren `krisisapp` | Ja, før `docker compose` |
| `ConnectionStrings__DefaultConnection` | Tilkoblingen fra appen til databasen | Bare ved lokal utvikling. Docker setter den selv |
| `ASPNETCORE_ENVIRONMENT` | `Development` gir testbrukere og detaljerte feilsider | Settes av `docker-compose.yml` |
| `ForwardedHeaders__KnownProxies__0` | IP-en til en reverse proxy i produksjon | Bare bak en proxy, se [sikkerhet](sikkerhet.md#https-og-proxy) |

Kommandoene i README og under har ferdige passord (`root123` og `app123`) som kan brukes som de er når appen kjører lokalt. Velger du egne, bruk bare bokstaver, tall og bindestrek, og ikke legg dem i Git. Tegn som `"`, `$` og `;` ødelegger kommandoene eller tilkoblingen til databasen. Databasen husker passordene fra første oppstart, så bruk de samme hver gang. Sett dem på nytt i hver nye terminal før du bruker `docker compose`.

## Greit å vite om Docker

- Etter `git pull` kjører du `docker compose up -d --build`.
- Stopp appen med `docker compose down`.
- `docker compose down -v` sletter databasen for godt.
- Se loggen til appen med `docker compose logs app`.
- Tabellene opprettes fra `Data/sql/` første gang databasen startes. Endringer i disse filene gjelder derfor ikke en database som allerede finnes. Se [Data/sql/README.MD](../Data/sql/README.MD).
- Docker-oppsettet kjører appen i `Development`. Det er bare ment for lokal kjøring og testing.

## Lokal utvikling

Her kjører appen utenfor Docker og oppdaterer seg selv når du lagrer, mens databasen fortsatt kjører i Docker.

Windows (PowerShell):

```powershell
$env:MYSQL_ROOT_PASSWORD = "root123"
$env:DB_APP_PASSWORD = "app123"
docker compose up -d db
$env:ConnectionStrings__DefaultConnection = "Server=127.0.0.1;Port=3307;Database=krisisdb;User=krisisapp;Password=$env:DB_APP_PASSWORD;"
dotnet watch run --launch-profile http
```

Mac og Linux:

```bash
export MYSQL_ROOT_PASSWORD="root123"
export DB_APP_PASSWORD="app123"
docker compose up -d db
export ConnectionStrings__DefaultConnection="Server=127.0.0.1;Port=3307;Database=krisisdb;User=krisisapp;Password=$DB_APP_PASSWORD;"
dotnet watch run --launch-profile http
```

Appen åpnes på `http://localhost:5253`. Bruk `127.0.0.1`, ikke `localhost`, i tilkoblingen. På Windows kan `localhost` gjøre hver side rundt to sekunder tregere.

## Kjøre testene

Stopp `dotnet watch` først, fordi den låser byggfilene. Kjør så:

```bash
dotnet test azir-sempro.Tests
```

Testene bruker SQLite i minnet og trenger ikke databasen. Se [testing](testing.md) for hva de sjekker.

## Hvis noe går galt

| Problem | Løsning |
|---|---|
| Siden svarer ikke | Første oppstart tar noen minutter. Sjekk med `docker compose ps` at begge containerne kjører. Har `krisis-app` stoppet, kjør `docker compose up -d app` |
| `Set DB_APP_PASSWORD in your environment` | Passordene er ikke satt i denne terminalen. Sett dem og kjør kommandoen på nytt |
| `port is already allocated` | Noe annet bruker port 8080 eller 3307. Stopp det, eller endre porten til venstre for kolonet under `ports` i `docker-compose.yml` |
| `Option '...' not supported` i `docker compose logs app` | Passordet i `DB_APP_PASSWORD` har semikolon (;), som deler opp tilkoblingen til databasen. Velg et passord uten semikolon, slett databasen med `docker compose down -v` og start på nytt |
| `Access denied for user 'krisisapp'` | Passordet er ikke det samme som første gang databasen ble startet. Bruk de opprinnelige passordene, eller slett databasen med `docker compose down -v` |
| `Unknown column 'Kommune'` | Databasen er laget før feltet fantes. Kjør kommandoen under én gang. Har du valgt et eget root-passord, bytter du ut `root123` med det |

```bash
docker exec krisis-db mariadb -uroot -proot123 krisisdb -e "ALTER TABLE Submissions ADD COLUMN IF NOT EXISTS Kommune VARCHAR(100) NULL AFTER Adresse"
```

## Oppdatere en database som finnes fra før

Init-skriptene og brukerrettighetene kjøres bare når MariaDB-volumet opprettes første gang. For en eksisterende database må databaseansvarlig:

1. ta sikkerhetskopi
2. opprette eller oppdatere `krisisapp` med passordet i `DB_APP_PASSWORD`, og gi den bare SELECT, INSERT, UPDATE og DELETE på `krisisdb`
3. kjøre `identity.sql`, `submission-identity-owner.sql`, `resource-drafts.sql` og `submission-kommune.sql` fra `Data/sql/`, i den rekkefølgen

Ikke slett volumet for å få med nye endringer. Det sletter alle data.
