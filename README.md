# Souq Corner — Graduation Project

## The Business Idea
Souq Corner is a local social marketplace: a place for small sellers (home bakers, handmade-craft makers, small shops) to list products, and for buyers nearby to discover them, save favorites, and place simple orders — all inside one community-driven app.

**Pitch:** "Every small seller with a phone and a product should be able to reach buyers nearby, without needing a website, a developer, or a marketing budget."

## Core Features
- **Discover:** Browsable, filterable product feed (by category).
- **Product Details:** Full details, seller info, and favorite button.
- **My Favorites:** Personal, cloud-synced list.
- **Sell an Item:** Form to list new products.
- **My Listings:** Edit or remove your own products.
- **Profile & Account:** Firebase Auth (Email/Password).
- **Settings:** Persistent local preferences using SharedPreferences.

## Technical Stack
- **State Management:** Cubit (Bloc).
- **Networking:** Dio (Fake Store API).
- **Backend:** Firebase Auth & Cloud Firestore.
- **Local Storage:** SharedPreferences.
- **UI:** Flutter Material 3 with responsive design elements.

## Getting Started
1. Ensure you have Flutter installed.
2. Run `flutter pub get`.
3. Configure Firebase for your project (add `google-services.json`).
4. Run the app: `flutter run`.
