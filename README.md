# CineBoard

iOS movie-discovery app with a custom Node.js backend that aggregates **TMDB**, **YouTube**, and **Watchmode**. Built with SwiftUI + SwiftData on iOS 17+, MVVM architecture.

## Features

- Trending / Popular / Upcoming / Top-Rated movie carousels
- Search with 300 ms debounce
- Detail view with cast, streaming providers, and YouTube trailer
- Local watchlist
- Genre browsing
- Rate & review

## Team

Natalia Partykowska - App architecture, domain & persistence models, ViewModels, unit tests
Łukasz Chlipała - UI views, navigation, reusable components, snapshot & UI tests
Jakub Bieńkowski - Node.js backend, iOS networking layer (DTOs, mappers, `APIClient`)

## Running

**1. Start the backend:**

```bash
cd cineboard-backend
cp .env.example .env   # then open .env and paste your TMDB / YouTube / Watchmode keys
npm install && npm run dev
```

**2. Run the iOS app:**

```bash
brew install xcodegen && xcodegen generate
open CineBoard.xcodeproj
```

Press **⌘R** in Xcode to launch the simulator. Press **⌘U** to run the tests.
