# Sikkerhet

[Tilbake til README](../README.md)

Kort oppsummert:

- innlogging med ASP.NET Core Identity, hashede passord og midlertidig låsing etter fem feil forsøk
- rollebasert tilgang til portalen
- anti-forgery-token på alle skjemaer
- validering av all inndata på serveren
- parameteriserte databasespørringer
- Content Security Policy og andre sikkerhetsheadere
- begrensning av antall forsøk på innlogging og registrering
- en databasebruker med minst mulig rettigheter

Se [testing](testing.md#sikkerhetssjekker) for hvordan dette er testet.

## Tilgangskontroll

Ressurslisten og kartet kan leses av alle. Hele skjemaet for å melde inn noe krever innlogging. Nye kontoer får automatisk rollen `Privatperson`, og registreringen kan ikke velge eller gi `Admin`, `Heimevernet` eller `Bedrift`. Portalen og endring eller sletting av andres meldinger er begrenset til rollene `Admin` og `Heimevernet`. Sider som bare Admin skal se, kan bruke `[Authorize(Policy = AppRoles.AdminOnly)]`. Hvordan privilegerte roller gis, står i [brukere](brukere.md#gi-en-bruker-rollen-admin-heimevernet-eller-bedrift).

Identity-kontoer kobles til meldinger gjennom `Submissions.IdentityUserId`. Min side viser bare den innloggede brukerens egne meldinger og utkast. Eieren kan endre egne detaljer, men ikke status, type eller kartområde. Den offentlige ressurslisten kan bare leses. Portalen kan redigere alle meldinger, men type kan ikke endres hvis meldingen er koblet. Sletting fjerner først tilhørende koblinger og sletter deretter meldingen. Kartpunktene slettes av databasens kaskaderegel.

E-postadressen til den som publiserte vises bare for Admin og Heimevernet, i arkivet over koblinger. Kartet viser navnet til den som publiserte, og ressurslisten viser navn og telefonnummer. Begge sidene er åpne for alle.

## Innlogging og passord

Innlogging bruker Identity-cookies. Passord lagres med Identity sin passordhasher, aldri i klartekst. Etter fem feil passord blir kontoen låst i 15 minutter. E-postbekreftelse er utsatt til en e-posttjeneste er satt opp, så en ny bruker kan logge inn uten å bekrefte e-posten.

## Anti-forgery

Alle POST-, PUT-, PATCH- og DELETE-forespørsler må ha et gyldig anti-forgery-token. Det er slått på for hele appen med `AutoValidateAntiforgeryTokenAttribute` i `Program.cs`.

## Validering av inndata

Skjemaer valideres på serveren med Data Annotations og `ModelState`. HTML-attributter gir bare rask tilbakemelding i nettleseren og erstatter ikke validering på serveren. Kategorier som sendes inn, må finnes i databasen. Filterverdier og datoer er begrenset, og kartpunkter må være gyldig JSON med gyldige koordinater og et begrenset antall punkter.

## Beskyttelse mot SQL-injeksjon

Alle databasespørringer i appen bruker Entity Framework Core med LINQ, som sender brukerdata som SQL-parametere. Søket i `ResourcesController` er et eksempel. Fortsett å bruke LINQ (`Where`, `FindAsync` og lignende) i stedet for å bygge SQL-strenger med brukerdata.

Hvis rå SQL blir nødvendig, bruk `FromSqlInterpolated` eller eksplisitte parametere. Ikke sett brukerdata inn i en SQL-streng som sendes til `FromSqlRaw` eller `ExecuteSqlRaw`. Parametere kan heller ikke brukes for tabell- eller kolonnenavn. Slike verdier må velges fra en fast liste.

## Databasebruker

Appen kobler til med brukeren `krisisapp`, som bare har SELECT, INSERT, UPDATE og DELETE på `krisisdb`. Den kan ikke endre eller slette tabeller. Root-passordet brukes bare når databasen opprettes.

## HTTP-sikkerhetsheadere

Appen sender en Content Security Policy med en unik nonce for hvert svar. Da kan de innebygde skriptene kjøre uten at vilkårlige innebygde skript tillates. Policyen begrenser også hvilke ressurser som kan lastes, til appen selv og tjenestene som kart, adressesøk, fonter og ikoner bruker. `style-src 'unsafe-inline'` er beholdt fordi kartbiblioteket og enkelte sider setter stiler direkte.

I tillegg sendes `X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy` og `Permissions-Policy`. `Server`- og `X-Powered-By`-headerne er fjernet fra svarene. Får appen nye eksterne ressurser eller tjenester, må de vurderes og eventuelt legges til i CSP-en i `Program.cs`.

## HTTPS og proxy

HTTP-forespørsler sendes videre til HTTPS, og HSTS sendes i produksjon med ett års varighet. Identity- og anti-forgery-cookies krever HTTPS utenfor Development. I Development kan localhost bruke HTTP, og HSTS er av.

I produksjon skal TLS avsluttes på en reverse proxy eller lastbalanserer foran appen. Proxyen må sende `X-Forwarded-Proto` og videresende trafikken over et privat nettverk. Sett proxyens IP i `ForwardedHeaders:KnownProxies`, for eksempel med miljøvariabelen `ForwardedHeaders__KnownProxies__0=10.0.0.10`. Appen stoler i utgangspunktet bare på videresendte headere fra loopback og proxyer som er satt opp på denne måten. I produksjon avviser appen skjemaforespørsler som kommer frem over vanlig HTTP. Proxyen må ha et gyldig sertifikat, og enten sende offentlig HTTP videre til HTTPS selv, eller sette `ASPNETCORE_HTTPS_PORT=443`.

`docker-compose.yml` setter `ForwardedHeaders__TrustAllProxies` til `true`, fordi appen har kjørt bak en Cloudflare-tunnel med ukjent IP. Det er trygt så lenge porten bare er åpen på `127.0.0.1`, slik den er i compose-filen. Hvis appens port åpnes direkte mot Internett, må innstillingen fjernes.

## Begrensning av forsøk

Innlogging er begrenset til 10 forsøk per IP per minutt, og registrering til 5 per IP per time. Begrensningene lagres i minnet i appen. Kjører flere instanser av appen, må proxyen eller en felles tjeneste håndheve grensene.

## Avhengigheter

`MySqlConnector` er låst til versjon 2.6.1, som er den første versjonen som retter sårbarheten GHSA-473q-m89c-ghf8.
