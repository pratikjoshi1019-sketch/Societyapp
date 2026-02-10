# Firebase Setup Guide for SocietyApp

## Overview
This document provides step-by-step instructions to configure Firebase for the SocietyApp Flutter application.

## Prerequisites
- Flutter SDK installed
- A Google account
- Firebase CLI installed (optional but recommended)

## Step 1: Create a Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Create a project"
3. Enter your project name: `society-app` (or your preferred name)
4. Choose your region
5. Click "Create project" and wait for it to complete

## Step 2: Set Up Firebase for Web

1. In Firebase Console, click the web icon `</>`
2. Register your app with the name "Society App Web"
3. Copy the Firebase configuration (you'll need this)
4. Update `lib/firebase_options.dart` with your credentials:

```dart
static const FirebaseOptions web = FirebaseOptions(
  apiKey: 'YOUR_WEB_API_KEY',
  appId: 'YOUR_WEB_APP_ID',
  messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
  projectId: 'your-firebase-project-id',
  authDomain: 'your-firebase-project-id.firebaseapp.com',
  storageBucket: 'your-firebase-project-id.appspot.com',
  measurementId: 'YOUR_MEASUREMENT_ID',
);
```

## Step 3: Set Up Firebase for Android

1. In Firebase Console, click the Android icon
2. Register your app with package name: `com.example.society_app`
3. Download `google-services.json`
4. Place it at: `android/app/google-services.json`
5. Update `lib/firebase_options.dart` with Android credentials

## Step 4: Set Up Firebase for iOS

1. In Firebase Console, click the iOS icon
2. Register your app with bundle ID: `com.example.societyApp`
3. Download `GoogleService-Info.plist`
4. Open iOS project in Xcode and add the file to Runner
5. Update `lib/firebase_options.dart` with iOS credentials

## Step 5: Enable Firebase Services

### Firestore Database

1. In Firebase Console, go to **Firestore Database**
2. Click "Create database"
3. Choose "Start in production mode"
4. Select your region
5. Click "Create"

#### Set Firestore Security Rules

Go to **Firestore** → **Rules** and replace with:

```firestore
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Allow authenticated users to read/write their own data
    match /users/{uid} {
      allow read, write: if request.auth.uid == uid;
    }
    
    // Allow reading events and notices for all authenticated users
    match /events/{document=**} {
      allow read: if request.auth != null;
      allow create, update, delete: if request.auth.uid != null && hasAdminRole();
    }
    
    match /notices/{document=**} {
      allow read: if request.auth != null;
      allow create, update, delete: if request.auth.uid != null && hasAdminRole();
    }
    
    // Allow reading maintenance for authenticated users
    match /maintenance/{document=**} {
      allow read: if request.auth != null;
      allow create, update: if request.auth != null;
    }
    
    // Default deny all
    match /{document=**} {
      allow read, write: if false;
    }
    
    // Helper function to check admin role
    function hasAdminRole() {
      return get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
  }
}
```

### Authentication

1. In Firebase Console, go to **Authentication**
2. Click "Get started"
3. Enable **Email/Password** provider
4. Enable **Google** provider (optional)

### Storage (for documents/images)

1. In Firebase Console, go to **Storage**
2. Click "Get started"
3. Choose "Start in production mode"

#### Set Storage Security Rules

Go to **Storage** → **Rules** and replace with:

```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /documents/{userId}/{allPaths=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    match /avatars/{userId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## Step 6: Update pubspec.yaml

Dependencies have already been added. Run:

```bash
flutter pub get
```

## Step 7: Initialize Firebase in Your App

The `main.dart` has been updated to initialize Firebase. The app automatically loads from `firebase_options.dart`.

## Step 8: Testing the Setup

Run the app with:

```bash
# For Web
flutter run -d chrome

# For Android
flutter run -d android

# For iOS
flutter run -d ios
```

## Firebase Service Usage

The `FirebaseService` class provides convenient methods for all database operations:

### Authentication Example

```dart
final firebaseService = FirebaseService();

// Sign up
await firebaseService.signUp('user@example.com', 'password123');

// Sign in
await firebaseService.signIn('user@example.com', 'password123');

// Get current user
User? user = firebaseService.getCurrentUser();
```

### Data Operations Example

```dart
// Create user
await firebaseService.createUser(
  uid: 'user123',
  name: 'John Doe',
  email: 'john@example.com',
  phone: '9876543210',
  role: 'resident',
  flatNo: 'A-101',
);

// Add event
String eventId = await firebaseService.addEvent(
  title: 'Community Dinner',
  description: 'Annual community dinner',
  date: '2025-03-15',
  location: 'Main Hall',
);

// Listen to events in real-time
firebaseService.listenToEvents().listen((snapshot) {
  final events = snapshot.docs;
  // Update UI with events
});
```

## Collections Structure

### Users Collection
```
{
  uid: string,
  name: string,
  email: string,
  phone: string,
  role: 'admin' | 'resident' | 'security',
  flat_no: string,
  created_at: timestamp,
  updated_at: timestamp
}
```

### Events Collection
```
{
  title: string,
  description: string,
  date: string (YYYY-MM-DD),
  location: string,
  created_at: timestamp
}
```

### Notices Collection
```
{
  title: string,
  content: string,
  date: string (YYYY-MM-DD),
  priority: 'high' | 'medium' | 'low',
  created_at: timestamp
}
```

### Maintenance Collection
```
{
  title: string,
  description: string,
  amount: number,
  due_date: string (YYYY-MM-DD),
  status: 'pending' | 'paid',
  user_id: string,
  created_at: timestamp
}
```

### Other Collections
- **homes**: Flat information
- **staff**: Service staff details
- **visitors**: Visitor logs
- **documents**: Shared documents
- **household**: Family member information

## Environment Configuration

For local development, create a `.env` file (optional):

```
FIREBASE_PROJECT_ID=your-project-id
FIREBASE_API_KEY=your-api-key
```

## Troubleshooting

### Firebase not initializing
- Check that `firebase_options.dart` has correct credentials
- Ensure `lib/` is in the app's imports
- Verify Firebase Console project exists

### Authentication errors
- Enable Email/Password auth in Firebase Console
- Check Firestore security rules allow the operation
- Verify user has the correct role/permissions

### Firestore operations failing
- Check security rules in Firestore Console
- Ensure user is authenticated
- Verify collection names match exactly

### Android build issues
- Place `google-services.json` in correct location
- Run `flutter clean && flutter pub get`

## Additional Resources

- [Firebase Documentation](https://firebase.google.com/docs)
- [Flutter Firebase Plugin](https://firebase.flutter.dev/)
- [Firestore Security Rules](https://firebase.google.com/docs/firestore/security/start)

## Next Steps

1. Update all screens to use `FirebaseService` instead of `DatabaseHelper`
2. Implement authentication UI in `login_screen.dart`
3. Update data loading to use real-time listeners where applicable
4. Add error handling and user feedback
5. Deploy to Firebase Hosting (optional)

---

**Note**: Never commit API keys or credentials. Use environment variables or Firebase Console for sensitive data.
