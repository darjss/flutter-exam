# Shoply - Shopping App

A modern shopping app built with Flutter and Firebase, featuring authentication, product catalog, cart, favorites, and push notifications.

## Features

1. **Authentication** - Email/password login and registration using Firebase Auth
2. **Product Catalog** - Products fetched from [Fake Store API](https://fakestoreapi.com/)
3. **Shopping Cart** - Add/remove items, adjust quantities (saved to Firestore)
4. **Favorites** - Mark products as favorites (saved to Firestore)
5. **Comments** - Write and read comments on products (saved to Firestore)
6. **Push Notifications** - Receive notifications via Firebase Cloud Messaging

## Prerequisites

- Flutter SDK 3.x
- Firebase CLI
- Android Studio / VS Code
- Android device or emulator

## Setup Instructions

### 1. Enable Firebase Authentication

Go to [Firebase Console](https://console.firebase.google.com/project/flutter-exam-9da65):

1. Navigate to **Authentication** > **Sign-in method**
2. Click on **Email/Password**
3. Toggle **Enable** to ON
4. Click **Save**

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Run the App

```bash
# Run on connected device/emulator
flutter run

# Build release APK
flutter build apk --release
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── firebase_options.dart     # Firebase configuration
├── models/                   # Data models
├── providers/                # State management (Provider)
├── services/                 # API, Auth, Firestore, FCM services
├── screens/                  # UI screens
└── widgets/                  # Reusable widgets
```

## Testing Push Notifications

### Option 1: Firebase Console
1. Go to Firebase Console > Cloud Messaging
2. Click "Send your first message"
3. Enter title and body
4. Select target: Topic = `promotions`
5. Click "Review" then "Publish"

### Option 2: Using FCM Token
1. Open the app and sign in
2. Go to Profile > Notifications > FCM Token
3. Copy the token
4. Use the token in Firebase Console for test messages

## Firestore Data Structure

```
users/{userId}/
  ├── cart/{productId}
  │     └── { productId, title, price, image, quantity, addedAt }
  └── favorites/{productId}
        └── { productId, title, price, image, addedAt }

products/{productId}/comments/{commentId}
  └── { userId, userEmail, text, createdAt }
```

## Tech Stack

- **Flutter** - UI framework
- **Firebase Auth** - Authentication
- **Cloud Firestore** - Database
- **Firebase Cloud Messaging** - Push notifications
- **Provider** - State management
- **HTTP** - API calls
- **Cached Network Image** - Image caching

## Screenshots

The app includes:
- Clean login/register screens
- Product grid with search and category filters
- Product detail page with comments
- Shopping cart with quantity controls
- Favorites list
- Profile with notification settings
