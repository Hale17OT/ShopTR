# Inventory Management Mobile App

Flutter mobile application for multi-tenant inventory management.

## Setup

1. Install dependencies:
```bash
flutter pub get
```

2. Update API base URL in `lib/services/api_service.dart`:
   - Android emulator: `http://10.0.2.2:3000/api`
   - iOS simulator: `http://localhost:3000/api`
   - Physical device: `http://YOUR_IP:3000/api`

3. Run the app:
```bash
flutter run
```

## Project Structure

- `lib/models/` - Data models
- `lib/providers/` - Riverpod state providers
- `lib/screens/` - UI screens
- `lib/services/` - API service layer
- `lib/theme/` - Theme configuration
- `lib/widgets/` - Reusable widgets

## Features

- Splash screen with auth check
- Login screen
- Dashboard with low stock alerts and recent activity
- Inventory list with search
- Product management (CRUD)
- Profile with theme toggle
- Bottom navigation

## State Management

Uses Riverpod for state management:
- `authProvider` - Authentication state
- `themeProvider` - Theme mode (light/dark)

