# Implementation Plan - Reyond Duplex App

## Overview
A comprehensive society management app built with Flutter, focusing on a modern, dark-themed UI (Jazzy UI), SQLite database for local storage, and features for residents and admin.

## Features Implemented

1.  **Authentication**
    *   **Login Screen**: Modern UI with animations. (Simulated login flow).
    *   **Splash Screen**: Animated entry screen.

2.  **Dashboard (Home)**
    *   **Overview**: Admin view with "Hello, Admin".
    *   **Quick Actions**: Maintenance payment card (simulated).
    *   **Service Grid**: Navigation to Maintenance, Events, Visitors, Notices, Documents, Help Desk.
    *   **IOT Section**: Toggle switches for smart devices (Gate, Light, AC, Camera).

3.  **Community Management**
    *   **Members Screen**: List of residents/owners.
    *   **Add Member**: Admin capability to add new members (stored in SQLite).

4.  **Services & Modules**
    *   **Maintenance**: List pending/paid bills, "Pay Now" feature updates DB.
    *   **Events**: List upcoming society events.
    *   **Visitors**: Track Guests and Vehicle entry/exit logs.
    *   **Notices**: Priority-based notice board.
    *   **Documents**: Repository for society documents (PDF/Doc placeholders).
    *   **Help Desk**: List of staff (Maids, Drivers) with "Inside/Outside" status.

5.  **Settings**
    *   **Profile**: Admin profile view.
    *   **Logout**: Navigates back to Login screen.

## Technical Details

*   **Framework**: Flutter (Channel Stable).
*   **Database**: `sqflite` for local storage of Users, Events, Notices, Maintenance, Staff, Logs.
*   **State Management**: `setState` (sufficient for this scope, scalable to Provider/Bloc).
*   **UI/UX**:
    *   `google_fonts`: 'Outfit' font for modern look.
    *   `animate_do` & `flutter_animate`: Rich animations for entry and interactions.
    *   `font_awesome_flutter`: High-quality icons.
    *   **Theme**: Dark mode with gradients (Deep Blue/Purple/Teal accents).

## Database Schema (SQLite)

*   `users`: Residents and Admin.
*   `homes`: Flat details.
*   `maintenance`: Billing and payments.
*   `events`: Society events.
*   `notices`: Announcements.
*   `staff`: Service personnel.
*   `entry_logs`: Visitor/Vehicle tracking.
*   `documents`: Files.
