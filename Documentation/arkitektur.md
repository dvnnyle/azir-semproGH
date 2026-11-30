# Arkitektur, funksjoner og navigasjon

[Tilbake til README](../README.md)

## Oversikt

Krisis er en ASP.NET Core MVC-app som kjører i Docker sammen med en MariaDB-database. Nettleseren sender forespørsler til controllerne. Controllerne leser og lagrer data gjennom modellene og Entity Framework Core, og svarer med Razor-views. Kartet tegnes i nettleseren med Leaflet, med kartfliser og adresseoppslag fra Kartverket og Geonorge.

![Systemarkitektur](../wwwroot/assets/readme_assets/sysarkv3.png)

| Del | Teknologi |
|---|---|
| Webapp | ASP.NET Core MVC på .NET 10, Razor-views |
| Database | MariaDB 11, med Entity Framework Core og Pomelo |
| Innlogging og roller | ASP.NET Core Identity |
| Kart | Leaflet, Leaflet-Geoman (tegning) og Leaflet.markercluster (klynger) |
| Eksterne tjenester | Kartverket (kartfliser og kommuneoppslag) og Geonorge (adressesøk), kalt fra nettleseren |
| Kjøring | Docker Compose med to containere, `krisis-app` og `krisis-db` |
| Tester | xUnit, med SQLite i minnet for testene som trenger en database |

## Mappestruktur

| Mappe | Innhold |
|---|---|
| `Controllers/` | Logikken bak hver side, se tabellen under |
| `Models/` | Tabellene (`Submission`, `Request`, `Point`, `Category`, `ResourceDraft`, `ApplicationUser`) og view-modellene med validering |
| `Views/` | Razor-sidene, én mappe per controller, og felles layout i `Shared/` |
| `Data/` | `AppDbContext`, rollene i `AppRoles.cs` og SQL-skriptene i `Data/sql/` |
| `Services/` | `Matching.cs` (forslag og kobling) og `DevEmailSender.cs` (lenke for glemt passord) |
| `wwwroot/` | CSS, JavaScript, bilder og bibliotekene i `lib/` |
| `azir-sempro.Tests/` | De automatiske testene |

## Controllers

| Controller | Adresser | Tilgang | Hva den gjør |
|---|---|---|---|
| `HomeController` | `/` | Alle | Forsiden, med de tre nyeste meldingene |
| `MapController` | `/Map` | Alle | Kart over alle meldinger, med klynger når mange ligger tett. Viser navnet på den som publiserte |
| `ResourcesController` | `/Resources` | Alle | Liste over ressurser og behov, med søk og filter på type, kategori, status og dato. Viser navn og telefonnummer til den som publiserte |
| `AccessibilityController` | `/Accessibility` | Alle | Tilgjengelighetsvalg: høy kontrast, større tekst, lettlest skrift, understrekede lenker, tydelig fokus og redusert bevegelse |
| `FormController` | `/Form` | Innlogget | Skjemaet for å melde inn en ressurs eller et behov, i fire steg |
| `AccountController` | `/login`, `/register`, `/profile`, `/settings` og flere | Delvis innlogget | Registrering, innlogging, glemt passord, Min side, redigering og sletting av egne meldinger, innstillinger og sletting av konto |
| `AdminController` | `/Admin` og `/Admin/Kobling` | Admin og Heimevernet | Portalen: oversikt, redigering, sletting, kobling og arkiv |
| `ErrorController` | `/Error` | Alle | Feilside |

## Database

Databasen har 12 tabeller: sju fra ASP.NET Core Identity, og `Categories`, `Submissions`, `Points`, `Requests` og `ResourceDrafts`. Tabellene lages av SQL-skriptene i `Data/sql/`, ikke av EF Core-migrasjoner. Se [Data/sql/README.MD](../Data/sql/README.MD) for skriptene, ER-diagrammet og domenemodellen.

- Behov og ressurser ligger i samme tabell, `Submissions`, og skilles med kolonnen `Type`.
- Punktene som tegnes på kartet, ligger i `Points`, én rad per punkt.
- En kobling mellom et behov og en ressurs er en rad i `Requests`. En ressurs kan bare være koblet til ett behov, mens et behov kan ha flere ressurser.
- Utkast fra skjemaet lagres som JSON i `ResourceDrafts`.
- Appen kobler til med brukeren `krisisapp`, som bare har SELECT, INSERT, UPDATE og DELETE.

## Funksjoner

**For alle**

- Se meldinger på kartet og i listen, med søk og filter.
- Velge tilgjengelighetsvalg. Valgene lagres i nettleseren.

**For innloggede brukere**

- Melde inn en ressurs eller et behov i fire steg:
  1. **Tegn:** velg ressurs eller behov, og tegn en nål eller et område på kartet. Adresse og kommune fylles inn automatisk fra Kartverket og Geonorge.
  2. **Beskrivelse:** tittel, kategori, frist og beskrivelse. Behov får i tillegg prioritet (lav, middels eller høy).
  3. **Oppsummering:** se over før innsending.
  4. **Kvittering:** meldingen er lagret med status «ny».
- Skjemaet lagres som utkast etter hvert steg, og kan fortsettes senere eller fra en annen enhet.
- Min side viser egne meldinger og utkast. Eieren kan endre detaljer, men ikke status, type eller kartområde, og kan slette egne meldinger.
- Når en melding blir koblet, får eieren et merke i menyen og en beskjed på Min side med tittelen på det den er koblet til. Kontaktinformasjonen til den andre parten vises ikke.
- Innstillinger, glemt passord og sletting av konto.

**For Admin og Heimevernet (portalen)**

- **Oversikt** på `/Admin`: alle meldinger, med filter på kommune og type. «Skriv ut» gir en ressursliste for valgt kommune. Under «Rediger» kan alle feltene endres unntatt kartområdet: tittel, type, status, kategori, adresse, kommune, prioritet, frist og beskrivelse. Type kan ikke endres når meldingen er koblet.
- **Kobling** på `/Admin/Kobling`: lister åpne behov. «Finn ressurs» åpner `/Admin/Kobling/{id}` med kart over behovet og de ledige ressursene. Appen foreslår nærmeste ledige ressurs i samme kategori, og behov med høyest prioritet velger først. Avstanden regnes med Haversine-formelen i `Services/Matching.cs`. Koblingen gjøres alltid manuelt, og en annen ledig ressurs kan velges. Meldinger med utløpt frist kan ikke kobles.
- **Arkiv** på `/Admin/Kobling/arkiv`: alle koblinger, med filter på tildelt og løst. Her vises kontaktinformasjon til begge parter. «Marker som løst» setter behovet og ressursene som er koblet til det, til løst. En kobling kan også fjernes igjen.
- **Kart** i portalen, med de samme meldingene som det offentlige kartet.

## Status på en melding

| Status | Når |
|---|---|
| `ny` | Meldingen er sendt inn |
| `vurderes` | Satt av Admin eller Heimevernet, eller når en kobling fjernes og meldingen ikke har andre koblinger |
| `tildelt` | Behovet og ressursen er koblet |
| `lost` (vises som «Løst») | Behovet er markert som løst i arkivet |

## Slik navigerer du i appen

**Som gjest**

1. Forsiden (`/`) forklarer hva Krisis er og viser de nyeste meldingene.
2. «Kart» og «Ressurser» i menyen viser alle meldinger.
3. «Logg inn» og «Registrer deg» ligger i kontomenyen øverst til høyre. Prøver du å melde inn noe uten å være logget inn, sendes du til innloggingen og tilbake igjen etterpå.

**Som privatperson**

1. Registrer deg på `/register` og logg inn. Du kommer til kartet.
2. Trykk «Ny» i menyen for å melde inn en ressurs eller et behov, og følg de fire stegene.
3. Kontomenyen øverst til høyre har Min side (`/profile`), innstillinger, tilgjengelighet og «Logg ut».
4. Min side viser meldingene dine og om de er koblet.

**Som Heimevernet eller Admin**

1. Logg inn. Du kommer til portalen på `/Admin`.
2. Portalmenyen har Oversikt, Kobling, Kart og Arkiv.
3. Vanlig arbeidsflyt: åpne «Kobling», velg et åpent behov, trykk «Finn ressurs», koble til en ressurs, og marker behovet som løst i «Arkiv» når det er ferdig.
4. «Til nettstedet» i menyen tar deg til den vanlige delen av appen, og «Portal» tar deg tilbake.

## Kilder

- [Leaflet-Geoman, tegning på kartet](https://geoman.io/docs/leaflet/modes/draw-mode)
- [Kartverket, kartkatalog på Geonorge](https://kartkatalog.geonorge.no/?organization=Kartverket)
