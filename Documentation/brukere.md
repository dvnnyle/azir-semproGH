# Brukere og roller

[Tilbake til README](../README.md)

Alle kan se forsiden, kartet og listen over ressurser og behov uten å logge inn. For å melde inn noe må du ha en konto. Brukere kan opprette konto selv, men da får de alltid rollen Privatperson. Admin og Heimevernet opprettes bare av appen i Development, eller av en databaseansvarlig.

## Rollene

De fire rollene opprettes automatisk når appen starter, i alle miljøer.

| Rolle | Slik får du rollen | Dette kan rollen |
|---|---|---|
| Gjest (ikke innlogget) | Ingen konto | Se forsiden, kartet, ressurslisten og tilgjengelighetsvalgene |
| Privatperson | Registrer deg selv på `/register` | Alt gjesten kan, og i tillegg: melde inn ressurser og behov, lagre utkast, se, endre og slette egne meldinger på Min side, se når en melding er koblet, endre innstillinger og slette kontoen |
| Bedrift | Bare med SQL, se under | Det samme som Privatperson. Rollen finnes i databasen, men appen har ingen egne funksjoner for den ennå |
| Heimevernet | Testbruker i Development, ellers med SQL | Alt Privatperson kan, og i tillegg portalen på `/Admin`: oversikt over alle meldinger, filtrering, utskrift, redigering, sletting, kobling av behov og ressurser og arkiv over koblinger. Ser kontaktinformasjonen til den som publiserte |
| Admin | Testbruker i Development, ellers med SQL | Det samme som Heimevernet |

Admin og Heimevernet har i dag samme tilgang. `Program.cs` har en policy, `AppRoles.AdminOnly`, som kan brukes på sider som bare Admin skal se, men ingen sider bruker den ennå.

Registreringsskjemaet kan ikke velge eller gi rollene Admin, Heimevernet eller Bedrift.

## Testbrukere

Når appen kjører i Development, opprettes tre testbrukere automatisk ved oppstart. Docker-oppsettet bruker Development, så de finnes når du følger «Kom i gang» i README. E-post og passord står i [README](../README.md#testbrukere).

| Rolle | E-post | Kommer til etter innlogging |
|---|---|---|
| Admin | `admin@krisis.no` | Portalen på `/Admin` |
| Heimevernet | `bruker@heimevernet.no` | Portalen på `/Admin` |
| Privatperson | `privat@krisis.no` | Kartet på `/Map` |

I produksjon opprettes ingen testbrukere.

Vil du teste som Privatperson, registrerer du en ny konto på `/register`.

## Krav til en ny konto

- Fornavn, etternavn, e-post og telefonnummer må fylles ut.
- E-posten kan bare brukes på én konto.
- Passordet må ha minst 8 tegn, med stor og liten bokstav, tall og spesialtegn.
- E-posten trenger ikke bekreftes, fordi appen ikke har en e-posttjeneste ennå.

## Glemt passord og låst konto

- Etter fem feil passord blir kontoen låst i 15 minutter. Innloggingssiden sier fra om dette.
- «Glemt passord?» lager en lenke for å sette nytt passord. Appen har ingen e-posttjeneste, så i Development skrives lenken til loggen. Se den med `docker compose logs app`. I produksjon blir lenken ikke sendt.

## Gi en bruker rollen Admin, Heimevernet eller Bedrift

Privilegerte roller gis bare av en betrodd databaseansvarlig. Registrer kontoen først, og kjør så spørringen under én gang. Bytt e-posten og rollen (`'ADMIN'`, `'HEIMEVERNET'` eller `'BEDRIFT'`). Kontroller at nøyaktig én rad ble lagt til.

```sql
INSERT INTO AspNetUserRoles (UserId, RoleId)
SELECT u.Id, r.Id
FROM AspNetUsers u
JOIN AspNetRoles r ON r.NormalizedName = 'ADMIN'
WHERE u.NormalizedEmail = UPPER('admin@example.com')
  AND NOT EXISTS (
      SELECT 1
      FROM AspNetUserRoles ur
      WHERE ur.UserId = u.Id AND ur.RoleId = r.Id
  );
```

Brukeren må logge ut og inn igjen før den nye rollen gjelder.
