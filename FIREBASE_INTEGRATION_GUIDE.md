# Firebase Integration Guide for SocietyApp

## Overview
This guide explains how the SocietyApp has been converted from SQLite to Firebase and how to use the new Firebase services in your screens.

## Files Created/Modified

### New Files
1. **lib/services/firebase_service.dart** - Core Firebase operations
2. **lib/services/auth_service.dart** - Authentication logic
3. **lib/firebase_options.dart** - Firebase configuration
4. **lib/screens/login_screen_firebase.dart** - Example login screen with Firebase
5. **FIREBASE_SETUP.md** - Complete Firebase setup instructions

### Modified Files
1. **pubspec.yaml** - Added Firebase dependencies
2. **lib/main.dart** - Added Firebase initialization

## Architecture Overview

```
┌─────────────────────────────────┐
│      Screens (UI Layer)         │
│   (Use AuthService + Firebase)  │
└────────────────┬────────────────┘
                 │
┌────────────────▼────────────────┐
│   AuthService (Auth Logic)      │
│   - Sign Up/In                  │
│   - Profile Management          │
│   - Email Verification          │
└────────────────┬────────────────┘
                 │
┌────────────────▼────────────────┐
│  FirebaseService (CRUD Ops)     │
│  - Users, Events, Notices       │
│  - Maintenance, Visitors, etc.  │
└────────────────┬────────────────┘
                 │
┌────────────────▼────────────────┐
│    Firebase (Cloud Backend)     │
│  - Firestore Database           │
│  - Firebase Auth                │
│  - Cloud Storage                │
└─────────────────────────────────┘
```

## Usage Examples

### 1. Authentication

#### Sign Up
```dart
import 'package:society_app/services/auth_service.dart';

final authService = AuthService();

try {
  await authService.signUp(
    email: 'user@example.com',
    password: 'password123',
    name: 'John Doe',
    phone: '9876543210',
    flatNo: 'A-101',
    role: 'resident',
  );
  // Navigate to dashboard
} catch (e) {
  print('Sign up error: $e');
}
```

#### Sign In
```dart
try {
  await authService.signIn(
    email: 'user@example.com',
    password: 'password123',
  );
  // Navigate to dashboard
} catch (e) {
  print('Sign in error: $e');
}
```

#### Listen to Auth State Changes
```dart
import 'package:firebase_auth/firebase_auth.dart';

StreamBuilder<User?>(
  stream: authService.authStateChanges,
  builder: (context, snapshot) {
    if (snapshot.hasData) {
      // User is logged in
      return const DashboardScreen();
    } else {
      // User is not logged in
      return const LoginScreenFirebase();
    }
  },
)
```

### 2. Working with Events

#### Create Event
```dart
import 'package:society_app/services/firebase_service.dart';

final firebaseService = FirebaseService();

try {
  String eventId = await firebaseService.addEvent(
    title: 'Annual Dinner',
    description: 'Annual community dinner',
    date: '2025-03-15',
    location: 'Main Hall',
  );
  print('Event created: $eventId');
} catch (e) {
  print('Error: $e');
}
```

#### Load Events (Real-time)
```dart
StreamBuilder(
  stream: firebaseService.listenToEvents(),
  builder: (context, snapshot) {
    if (snapshot.hasData) {
      final events = snapshot.data!.docs;
      return ListView.builder(
        itemCount: events.length,
        itemBuilder: (context, index) {
          final event = events[index].data() as Map<String, dynamic>;
          return ListTile(
            title: Text(event['title']),
            subtitle: Text(event['date']),
          );
        },
      );
    }
    return const CircularProgressIndicator();
  },
)
```

#### Update Event
```dart
try {
  await firebaseService.updateEvent(eventId, {
    'title': 'Updated Title',
    'description': 'Updated description',
  });
} catch (e) {
  print('Error: $e');
}
```

#### Delete Event
```dart
try {
  await firebaseService.deleteEvent(eventId);
} catch (e) {
  print('Error: $e');
}
```

### 3. Working with Notices

#### Create Notice
```dart
try {
  String noticeId = await firebaseService.addNotice(
    title: 'Maintenance Work',
    content: 'Water maintenance on weekend',
    date: '2025-02-15',
    priority: 'high', // high, medium, low
  );
} catch (e) {
  print('Error: $e');
}
```

#### Listen to Notices
```dart
StreamBuilder(
  stream: firebaseService.listenToNotices(),
  builder: (context, snapshot) {
    if (snapshot.hasData) {
      final notices = snapshot.data!.docs;
      // Build your UI
    }
    return const CircularProgressIndicator();
  },
)
```

### 4. Working with Maintenance

#### Add Maintenance Record
```dart
try {
  await firebaseService.addMaintenance(
    title: 'Monthly Maintenance',
    description: 'Common area maintenance',
    amount: 5000,
    dueDate: '2025-02-28',
    status: 'pending',
    userId: 'user123',
  );
} catch (e) {
  print('Error: $e');
}
```

#### Listen to Maintenance
```dart
StreamBuilder(
  stream: firebaseService.listenToMaintenance(),
  builder: (context, snapshot) {
    if (snapshot.hasData) {
      final maintenance = snapshot.data!.docs;
      // Build your UI
    }
    return const CircularProgressIndicator();
  },
)
```

### 5. Working with Users

#### Get User Profile
```dart
try {
  final user = await firebaseService.getUser('uid123');
  if (user.exists) {
    final userData = user.data() as Map<String, dynamic>;
    print('User: ${userData['name']}');
  }
} catch (e) {
  print('Error: $e');
}
```

#### Update User Profile
```dart
try {
  await firebaseService.updateUser('uid123', {
    'name': 'New Name',
    'phone': '9876543210',
  });
} catch (e) {
  print('Error: $e');
}
```

### 6. Working with Visitors

#### Add Visitor
```dart
try {
  await firebaseService.addVisitor(
    name: 'Guest Name',
    purpose: 'Meeting',
    dateTime: '2025-02-15 10:00 AM',
    flatNo: 'A-101',
    status: 'pending', // pending, approved, rejected
  );
} catch (e) {
  print('Error: $e');
}
```

#### Listen to Visitors
```dart
StreamBuilder(
  stream: firebaseService.listenToVisitors(),
  builder: (context, snapshot) {
    if (snapshot.hasData) {
      final visitors = snapshot.data!.docs;
      // Build your UI
    }
    return const CircularProgressIndicator();
  },
)
```

### 7. Working with Household Members

#### Add Household Member
```dart
try {
  await firebaseService.addHouseholdMember(
    userId: 'user123',
    name: 'Family Member',
    relationship: 'Son',
    age: 25,
  );
} catch (e) {
  print('Error: $e');
}
```

#### Get Household Members
```dart
try {
  final members = await firebaseService.getHouseholdMembers('user123');
  final membersList = members.docs;
  // Process members
} catch (e) {
  print('Error: $e');
}
```

## Migration from SQLite to Firebase

### Key Differences

| SQLite | Firebase |
|--------|----------|
| Local database | Cloud database |
| Synchronous operations | Asynchronous operations |
| Manual data sync | Real-time sync |
| No built-in auth | Built-in authentication |
| Manual backup | Automatic backup |

### Migration Steps for Your Screens

1. **Remove SQLite imports**
   ```dart
   // Remove these
   import 'package:sqflite/sqflite.dart';
   import 'package:society_app/db/database_helper.dart';
   ```

2. **Add Firebase imports**
   ```dart
   import 'package:society_app/services/firebase_service.dart';
   import 'package:society_app/services/auth_service.dart';
   ```

3. **Replace database calls**
   ```dart
   // Old way (SQLite)
   final db = await DatabaseHelper.instance.database;
   final data = await db.query('events');

   // New way (Firebase)
   final firebaseService = FirebaseService();
   final snapshot = await firebaseService.getAllEvents();
   final events = snapshot.docs;
   ```

4. **Use StreamBuilder for real-time updates**
   ```dart
   StreamBuilder(
     stream: firebaseService.listenToEvents(),
     builder: (context, snapshot) {
       // Build UI from snapshot
     },
   )
   ```

## Error Handling

### Firebase Auth Errors
```dart
try {
  await authService.signIn(email: email, password: password);
} on FirebaseAuthException catch (e) {
  String errorMessage;
  if (e.code == 'user-not-found') {
    errorMessage = 'No user found with this email';
  } else if (e.code == 'wrong-password') {
    errorMessage = 'Wrong password';
  } else {
    errorMessage = e.message ?? 'An error occurred';
  }
  print(errorMessage);
} catch (e) {
  print('Unexpected error: $e');
}
```

### Firestore Errors
```dart
try {
  await firebaseService.addEvent(
    title: title,
    description: description,
    date: date,
    location: location,
  );
} catch (e) {
  if (e is FirebaseException) {
    print('Firebase error: ${e.message}');
  } else {
    print('Error: $e');
  }
}
```

## Best Practices

1. **Use Singleton Pattern**
   - Both `FirebaseService` and `AuthService` are singletons
   - Access them globally: `FirebaseService()`, `AuthService()`

2. **Real-time Updates**
   - Use `listen*()` methods for real-time data
   - Use streams in `StreamBuilder` for UI updates

3. **Error Handling**
   - Always wrap Firebase calls in try-catch
   - Show user-friendly error messages

4. **Authentication**
   - Check current user before accessing protected data
   - Use `authStateChanges` stream for auth state management

5. **Performance**
   - Use pagination for large datasets
   - Index frequently queried fields in Firestore

6. **Security**
   - Store sensitive data in environment variables
   - Never commit Firebase credentials
   - Properly configure Firestore security rules

## Next Steps

1. ✅ Update all screens to use `FirebaseService`
2. ✅ Replace `DatabaseHelper` with `FirebaseService`
3. ✅ Implement authentication flow with `AuthService`
4. ✅ Update UI to use `StreamBuilder` for real-time updates
5. ✅ Test all features with Firebase
6. ✅ Deploy to Firebase Hosting (optional)

## Resources

- [Firebase Documentation](https://firebase.google.com/docs)
- [FlutterFire Documentation](https://firebase.flutter.dev/)
- [Firestore Best Practices](https://firebase.google.com/docs/firestore/best-practices)
- [Firebase Security Rules](https://firebase.google.com/docs/firestore/security/start)

---

**Need Help?**
- Check [FIREBASE_SETUP.md](FIREBASE_SETUP.md) for setup instructions
- Review example screens: `login_screen_firebase.dart`
- Check Firebase Console for errors and monitoring
