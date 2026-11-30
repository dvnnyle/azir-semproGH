# Testing

[Tilbake til README](../README.md)

Vi har testet appen på fire måter:

- automatiske enhetstester
- sikkerhetssjekker mot appen mens den kjører
- manuelle tester i nettleseren
- brukervennlighetstester med personer utenfor gruppen

## Automatiske tester (xUnit)

Testene ligger i `azir-sempro.Tests/` og kjøres med `dotnet test azir-sempro.Tests`. Testene som trenger en database, bruker SQLite i minnet, så de krever ikke MariaDB.

| Testklasse | Hva den sjekker | Resultat |
|---|---|---|
| `AccountViewModelTests` | Registreringsskjemaet godtar gyldige data og avviser ugyldig e-post, for kort passord og tomt fornavn | 4 av 4 bestått |
| `FormViewModelTests` | Standardverdiene i skjemamodellen | 3 av 3 bestått |
| `InputValidationTests` | Avviser ugyldig telefonnummer, for lange tekster, ukjent type og status, og datoer utenfor tillatt område | 8 av 8 bestått |
| `MatchingTests` | Avstand mellom to steder, og rangering av forslag: samme kategori først, nærmeste ressurs, høy prioritet først, og en ressurs foreslås bare én gang | 5 av 5 bestått |
| `FormXssTests` | Kartdata (JSON) kan ikke lukke et `<script>`-element | 1 av 1 bestått |
| `AdminTilgangTests` | Portalen krever rollen `Admin` eller `Heimevernet`, ikke `Privatperson` | 1 av 1 bestått |
| `SubmitDatabaseTests` | En ressurs lagres med status `ny` og ett punkt per hjørne, og et behov uten prioritet lagres ikke | 2 av 2 bestått |
| `KoblingFristTests` | Et behov eller en ressurs med utløpt frist kan ikke kobles, mens en frist i dag fortsatt går | 3 av 3 bestått |

Sist kjørt 30. november 2026: 27 av 27 tester bestått.

## Sikkerhetssjekker

Kjørt 30. november 2026 med `curl` mot appen i Development på `http://127.0.0.1:5253`, uten å være logget inn.

| Sjekk | Forventet | Resultat |
|---|---|---|
| Sikkerhetsheadere på forsiden | `Content-Security-Policy`, `X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy` og `Permissions-Policy` er med, og `Server` og `X-Powered-By` mangler | Som forventet. Bestått |
| Åpne `/Admin` uten å være logget inn | Sendes til innloggingen | `302` til `/login?ReturnUrl=%2FAdmin`. Bestått |
| Åpne `/Form` uten å være logget inn | Sendes til innloggingen | `302` til `/login?ReturnUrl=%2FForm`. Bestått |
| Åpne `/profile` uten å være logget inn | Sendes til innloggingen | `302` til `/login?ReturnUrl=%2Fprofile`. Bestått |
| POST til `/login` uten anti-forgery-token | Avvises | `400 Bad Request`. Bestått |
| Over 10 innloggingsforsøk fra samme IP innen ett minutt | Avvises etter 10 forsøk | Forsøk 11 og 12 fikk `429 Too Many Requests`. Bestått |

At en innlogget Privatperson ikke slipper inn i portalen, er dekket av `AdminTilgangTests`.

## Manuelle tester

Testet i nettleseren av gruppen.

<!-- Fyll inn Resultat for radene som er tomme før innlevering. -->

| Scenario | Forventet | Resultat |
|---|---|---|
| Fylle ut hele skjemaet og sende inn | Kvittering med riktig tittel og kart | |
| Gå videre fra steg 2 uten tittel eller kategori | Feilmelding, blir på siden | Nettleseren viser «Fyll ut dette feltet», og skjemaet sendes ikke. Bestått |
| Åpne `/Resources` etter innsending | Meldingen vises i listen | |
| Registrere ny bruker | Brukeren lagres og sendes til innloggingen | Brukeren lagres og sendes til innloggingssiden. Bestått |
| Registrere med en e-post som finnes fra før | Feilmelding | «Denne e-posten er allerede registrert.» vises, og ingen ny bruker lages. Bestått |
| Lukke skjemaet etter steg 2 og åpne det igjen fra Min side | Utkastet fortsetter der det slapp | |
| Endre og slette en egen melding på Min side | Endringen lagres, og slettet melding forsvinner | |
| Logge inn som Heimevernet og koble et behov til en ressurs | Begge får status «tildelt», og koblingen vises i arkivet | |
| Marker et behov som løst i arkivet | Behovet og ressursene får status «Løst» | |
| Prøve å koble et behov med utløpt frist | Koblingen stoppes, og siden sier at fristen er gått ut | |
| Logge inn med feil passord fem ganger | Kontoen låses i 15 minutter med egen melding | |
| Glemt passord i Development | Lenken står i `docker compose logs app`, og nytt passord virker | |
| Bruke appen på mobil (bredde rundt 390 px) | Menyen, skjemaet og kartet kan brukes uten å zoome | |
| Slå på høy kontrast og større tekst under Tilgjengelighet | Valgene gjelder på alle sider og huskes ved neste besøk | |

## Brukervennlighetstester

<!-- Fyll inn med ekte resultater. Ikke legg inn noe som ikke er testet. -->

**Mål:** finne ut om nye brukere klarer de viktigste oppgavene uten hjelp, og hva som stopper dem.

**Slik testet vi:** Hver deltaker fikk oppgavene under, én om gangen, og ble bedt om å tenke høyt. Vi noterte om oppgaven ble løst, hvor lang tid den tok og hvor deltakeren stoppet opp. Vi hjalp ikke underveis.

**Deltakere:**

| Deltaker | Bakgrunn | Enhet | Dato |
|---|---|---|---|
| | | | |

**Oppgaver:**

1. Finn ut hvilke ressurser som finnes i Kristiansand, uten å logge inn.
2. Lag en konto og logg inn.
3. Meld inn et strømaggregat du kan låne ut. Tegn hvor det står på kartet.
4. Finn meldingen din igjen og endre beskrivelsen.
5. Gjør teksten større og kontrasten høyere.
6. Logg inn som Heimevernet og koble et åpent behov til en ressurs. Denne oppgaven gjelder bare deltakere som spiller Heimevernet.

**Resultater:**

| Oppgave | Løst (antall av deltakerne) | Hva som var vanskelig |
|---|---|---|
| 1 | | |
| 2 | | |
| 3 | | |
| 4 | | |
| 5 | | |
| 6 | | |

**Endringer etter testene:**

| Funn | Endring |
|---|---|
| | |

Vi har også fått tilbakemeldinger underveis om tekst som ikke passet budskapet, og om liten skrift og lav kontrast. Det førte til endringer i tekst, skriftstørrelser og kontrast.
