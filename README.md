# Mohalla Help App

Flutter client for **[Mohalla Help](https://github.com/muzamilshaikh99/mohalla-help-api)** — join a verified mohalla, ask neighbors for help, and chat until it’s resolved.

## Screenshots

| Login | Feed | Post detail |
|-------|------|-------------|
| ![Login](screenshots/01_login.png) | ![Feed](screenshots/04_feed.png) | ![Post detail](screenshots/06_post_detail.png) |

| Register | Join mohalla | Create post |
|----------|--------------|-------------|
| ![Register](screenshots/02_register.png) | ![Join](screenshots/03_join_mohalla.png) | ![Create](screenshots/05_create_post.png) |

## Features

- Register / login with phone + password (JWT session)
- Browse areas and join with invite code
- Neighborhood feed of open help requests
- Create posts by category (electrician, plumber, tool borrow, …)
- Post detail with “I Can Help”, resolve, and chat
- Navy + sunset brand UI with mobile-first layout

## Stack

| Layer | Tech |
|-------|------|
| UI | Flutter |
| State | Provider |
| Networking | `http` |
| Session | Shared Preferences |
| Fonts | Google Fonts (Fraunces / Manrope) |

## Prerequisites

- Flutter SDK (3.5+)
- Running API from [mohalla-help-api](https://github.com/muzamilshaikh99/mohalla-help-api) on port **8090**

```bash
# in mohalla-help-api
./mvnw spring-boot:run
```

## Setup

```bash
flutter pub get
```

## Run

Default API base URL: `http://localhost:8090`

```bash
# Chrome (mobile-sized window recommended)
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8090

# iOS simulator
flutter run --dart-define=API_BASE_URL=http://localhost:8090

# Android emulator
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8090

# Physical device (use your machine LAN IP)
flutter run --dart-define=API_BASE_URL=http://192.168.x.x:8090
```

## Demo flow

1. Register or login  
2. Join a mohalla from the areas list (invite code comes from the API)  
3. Create a help post  
4. Open the post → chat / offer help → mark resolved  

## Project structure

```
lib/
  config/       API base URL
  models/       DTOs
  providers/    Auth state
  screens/      Login, register, join, feed, create, detail
  services/     REST client
  theme/        Colors, typography, theme
  widgets/      Brand, cards, loaders, layout
screenshots/    Portfolio UI captures
```

## Related repo

Backend API: [mohalla-help-api](https://github.com/muzamilshaikh99/mohalla-help-api)

## License

Personal / portfolio project.
