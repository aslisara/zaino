# 🎒 Zaino

An AI-powered travel guide: spin a 3D globe, pick any of 196 countries, get an AI city guide with photos and weather, plan trips on a map, and collect a sticker for every place you have been.

**Stack:** Java 21 · Spring Boot 4 · Spring Security (JWT) · Spring Data JPA · PostgreSQL 16 · Flyway · Docker · Flutter

![Globe](docs/02-globe.png)

## Features

**Mobile / web app (Flutter)**
- Interactive 3D globe (custom orthographic projection, drawn with `CustomPainter`) with all 196 countries, country borders and highlighting, zoom and search
- Cities per country, plus "more cities" generated on demand
- AI city guide: overview, must-see places, what to eat, tips. Every line can be favorited or added to a trip
- City photos (Wikipedia / Wikimedia Commons) and a 5-day weather forecast (Open-Meteo)
- AI trip planner: pick a city, days and interests, get a day-by-day plan saved as a trip
- Trip map (OpenStreetMap): stops numbered and colored per day, route lines, day filter
- Share a trip via WhatsApp, e-mail or clipboard
- Trip calendar: optional start date per trip, a month view with all dated trips, dates on every day of the plan, and "Add to phone calendar" (exports the trip as an `.ics` file that Google Calendar, Apple Calendar and Outlook can import)
- Book and song recommendation for every country
- Sticker collection: collect a sticker (country silhouette) for each place you visited; visited countries light up on the globe; progress stats
- Profile: display name, short bio, accent color that themes the whole app
- Turkish / English UI, including country and city names and AI answers
- Light and dark theme

**Backend (Spring Boot)**
- Register / login with BCrypt-hashed passwords and JWT access tokens
- Trips with days and ordered stops (add, move, delete), favorites, stickers, profile
- iCalendar (RFC 5545) export: one all-day event per trip day with the stops in the description; text escaping and 75-octet line folding done by hand. The `.ics` is served through a signed link that is valid for 10 minutes and only for that trip, because calendar apps cannot send an `Authorization` header. These purpose-scoped tokens are rejected as normal API tokens, and session tokens are rejected on the calendar link
- AI endpoint that builds prompts on the server and calls the Anthropic API (the key never reaches the client)
- PII masking: e-mail addresses, phone numbers, Turkish ID numbers (TCKN), IBANs and card numbers in user input are replaced with placeholders such as `[EMAIL]` before anything is sent to the AI model. TCKN, IBAN and card numbers are verified with their checksums to avoid false positives, and logs record only what kind of data was masked, never the values
- Schema versioned with Flyway migrations
- Unit tests with JUnit 5 and Mockito

## Screenshots

| Login | Globe | Country card |
|---|---|---|
| ![Login](docs/01-login.png) | ![Globe](docs/02-globe.png) | ![Country](docs/03-country.png) |

| City guide | Trip plan | Trip map |
|---|---|---|
| ![Guide](docs/04-guide.png) | ![Trip](docs/07-trip.png) | ![Map](docs/05-map.png) |

| Sticker collection | Profile |
|---|---|
| ![Stickers](docs/06-stickers.png) | ![Profile](docs/08-profile.png) |

## Architecture

```
Flutter app ──HTTP/JSON + JWT──▶ Spring Boot API ──JPA──▶ PostgreSQL
     │                                  │
     ├─ Open-Meteo (weather)            └─ Anthropic API (AI guides, plans)
     ├─ Wikipedia (photos)
     └─ OpenStreetMap / Nominatim (map, geocoding)
```

Backend packages: `auth`, `user`, `profile`, `trip`, `favorite`, `sticker`, `ai`, plus security configuration. Each feature has a controller, service, repository and DTO records; controllers read the user id from the JWT subject, so a user can only access their own data.

### Main endpoints

| Method | Path | Description |
|---|---|---|
| POST | `/api/auth/register`, `/api/auth/login` | Create account, get a JWT |
| PUT | `/api/me/password` | Change password (needs the current one) |
| GET / PUT | `/api/profile` | Read / update display name, bio, accent color |
| GET / POST | `/api/trips` | List / create trips |
| GET / DELETE | `/api/trips/{id}` | Trip with days and stops / delete |
| PUT | `/api/trips/{id}/start-date` | Set or clear the start date (`null` clears) |
| POST | `/api/trips/{id}/calendar-link` | Short-lived link to the trip's `.ics` file |
| GET | `/api/calendar/{token}.ics` | Download the calendar file (public, authorized by the signed token) |
| POST | `/api/trips/{id}/stops` | Add a stop |
| PUT / DELETE | `/api/trips/{id}/stops/{stopId}` | Move (`/move`) / delete a stop |
| GET / POST / DELETE | `/api/favorites` | Favorite places, foods, cities |
| GET / POST / DELETE | `/api/stickers` | Sticker collection (one per user, country and city) |
| POST | `/api/ai` | Send a prompt to the AI model |

## Running locally

**Requirements:** Java 21, Docker, Flutter 3.x and an Anthropic API key (only needed for the AI features).

**1. Database**
```bash
docker compose up -d
```
PostgreSQL 16 starts on port `5433`. Flyway creates the schema when the backend starts.

**2. Backend**
```bash
export ANTHROPIC_API_KEY=your-key      # PowerShell: $env:ANTHROPIC_API_KEY="your-key"
./mvnw spring-boot:run
```
The API listens on `http://localhost:8080`. Health check: `http://localhost:8080/actuator/health`.

**3. App**
```bash
cd app
flutter pub get
flutter run -d chrome
```
On the Android emulator the app reaches the backend at `http://10.0.2.2:8080`.

## Tests

```bash
./mvnw test
```

75 unit tests cover the service layer: authentication (including Turkish-locale e-mail normalization), trips and stops, trip dates and the iCalendar export (escaping, line folding, all-day dates), calendar link tokens (expired, tampered and wrong-purpose tokens), stickers (duplicate detection, ownership checks), profile updates, password change, account deletion, the daily AI usage limit, backend-built AI prompts and PII masking. `ExploreworldApplicationTests` additionally starts the full application context and needs the PostgreSQL container from step 1.

## Roadmap

- [x] Deploy the backend (Render + Neon Postgres, HTTPS)
- [ ] Android release on Google Play (closed test first)
- [ ] iOS build
- [x] Persist the language and theme choice on the device
- [ ] Integration tests with Testcontainers

## Notes

Map data © OpenStreetMap contributors. Photos from Wikipedia / Wikimedia Commons under their respective licenses. Weather data from Open-Meteo.
