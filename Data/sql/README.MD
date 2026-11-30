# Database

Skriptene i denne mappen lager databasen. Docker kjører dem i rekkefølgen som står i `docker-compose.yml` første gang databasen startes. Prosjektet bruker ikke EF Core-migrasjoner.

| Fil | Hva den gjør |
|---|---|
| `identity.sql` | Tabellene til ASP.NET Core Identity (brukere, roller og koblingen mellom dem) |
| `categories.sql` | `Categories` med de ti kategoriene |
| `submissions.sql` | `Submissions`, både behov og ressurser |
| `submission-identity-owner.sql` | Kobler en melding til eieren i `AspNetUsers` |
| `resource-drafts.sql` | `ResourceDrafts`, utkast fra skjemaet |
| `requests.sql` | `Requests`, koblinger mellom behov og ressurser |
| `points.sql` | `Points`, punktene som er tegnet på kartet |
| `restrict-app-user.sql` | Gir appbrukeren `krisisapp` bare SELECT, INSERT, UPDATE og DELETE |
| `submission-kommune.sql` | Legger til `Kommune` i en database som er laget før feltet fantes. Trengs ikke for en ny database |

## ER-diagram

De fire Identity-tabellene som alltid er tomme, er utelatt.

![ER-diagram](../../wwwroot/assets/readme_assets/er-diagram.png)

## Domenemodell

![Domenemodell](../../wwwroot/assets/readme_assets/domenemodell.png)
