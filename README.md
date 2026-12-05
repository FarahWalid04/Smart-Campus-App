# 🎓 Smart Campus Application

A Flutter-based mobile application designed to help university students manage their academic activities and access important campus-related information in one place.

The application combines Firebase cloud services, local data storage, and an external REST API to provide a convenient experience with both online and offline functionality.

---

## 📌 Table of Contents

- [Overview](#-overview)
- [Features](#-features)
- [Technologies Used](#-technologies-used)
- [Application Components](#-application-components)
- [Getting Started](#-getting-started)
- [Firebase Configuration](#-firebase-configuration)
- [External API](#-external-api)
- [Project Structure](#-project-structure)
- [Screenshots](#-screenshots)
- [Team](#-team)

---

## 🌟 Overview

Smart Campus is a mobile application developed using **Flutter and Dart** as part of the Mobile Computing course project.

It provides students with essential features, including account management, personal profiles, university announcements, offline class schedules, and public holiday information.

The application uses Firebase for authentication and cloud data management, Hive and SharedPreferences for local persistence, and the Nager.Date API to retrieve public holidays in Egypt.

## ✨ Features

- **User Authentication:** Register, log in, and log out using email and password.
- **User Profiles:** View and update personal information and profile pictures.
- **Real-Time Announcements:** Receive automatically updated university announcements.
- **Offline Class Schedule:** Add, view, edit, and delete courses without an internet connection.
- **Persistent Settings:** Save and restore the selected schedule display preference.
- **Public Holidays:** Retrieve and display public holiday information for Egypt.
- **Responsive Interface:** Support different screen sizes and increased device font sizes.
- **Error Handling:** Display appropriate messages for authentication failures and API connection problems.

## 🛠 Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform mobile application development |
| Dart | Application programming language |
| Firebase Authentication | User registration and login |
| Cloud Firestore | User profile storage |
| Firebase Realtime Database | Real-time announcements |
| Hive | Local storage for class schedules |
| SharedPreferences | Persistent application settings |
| HTTP Package | Sending requests to the external API |
| Nager.Date API | Retrieving public holiday information |

## 📱 Application Components

### 1. User Interface and Navigation

Provides a responsive interface with separate screens for authentication, home, schedule, announcements, public holidays, and user profiles.

### 2. Firebase Authentication

Manages user registration, login, logout, and authentication state persistence using email and password.

### 3. Firestore User Profiles

Stores user information in the `users` collection. Users can view and update their names and profile photo URLs.

### 4. Real-Time Announcements

Uses Firebase Realtime Database to display announcements and support adding, editing, and deleting announcement records.

### 5. Offline Schedule Management

Uses Hive to store course information locally and SharedPreferences to save the selected schedule view. Students can manage their schedules without an internet connection.

### 6. External REST API Integration

Uses the Nager.Date API to retrieve public holidays for Egypt. The application processes JSON responses and displays the retrieved holiday information with loading and error states.

## 🚀 Getting Started

Follow these steps to run the project locally.

### Prerequisites

Make sure you have installed:

- Flutter SDK
- Dart SDK (included with Flutter)
- Visual Studio Code or Android Studio
- A supported Android device, emulator, or Chrome for web testing
- A Firebase project

### Installation

**1. Clone the repository**

```bash
git clone https://github.com/FarahWalid04/Smart-Campus-App
```

**2. Navigate to the project directory**

```bash
cd smart_campus_app
```

**3. Install dependencies**

```bash
flutter pub get
```

**4. Configure Firebase**

Follow the Firebase Configuration section below.

**5. Run the application**

```bash
flutter run -d chrome --web-port=8080
```

## 🔥 Firebase Configuration

The application uses three Firebase services:

- Firebase Authentication
- Cloud Firestore
- Firebase Realtime Database

To configure Firebase:

1. Create a project in the [Firebase Console](https://console.firebase.google.com/).
2. Register your application with Firebase.
3. Enable Email/Password authentication.
4. Create a Cloud Firestore database.
5. Create a Realtime Database.
6. Configure the required database security rules.
7. Configure the Flutter project using FlutterFire CLI.

The project uses `firebase_options.dart` to initialize Firebase for the configured platforms.

**Important:** Do not upload private credentials, service account keys, or other sensitive configuration files to a public repository. Review your Firebase security rules before deployment.

## 🌐 External API

The application uses the **Nager.Date Public Holiday API**.

API documentation: [Nager.Date API](https://date.nager.at/Api)

The application retrieves public holiday data for Egypt using the country code `EG`.

Example API endpoint:

```text
https://date.nager.at/api/v3/PublicHolidays/2026/EG
```

The API response is returned in JSON format and converted into Dart model objects before being displayed in the application.

## 📂 Project Structure

```text
smart_campus_app/
│
├── assets/
│   ├── login_screen.png
│   ├── register_screen.png
│   ├── home_screen.png
│   ├── profile_screen.png
│   ├── announcements_screen.png
│   ├── schedule_screen.png
│   └── public_holidays_screen.png
│
├── lib/
│   ├── models/
│   ├── screens/
│   ├── services/
│   ├── theme/
│   ├── widgets/
│   ├── app.dart
│   ├── main.dart
│   └── firebase_options.dart
│
├── test/
├── pubspec.yaml
└── README.md
```


## 📸 Screenshots

The following screenshots demonstrate the main features and user interface of the Smart Campus Application.

### 1. Login Screen

![Login Screen](assets/login_screen.png)

### 2. Registration Screen

![Registration Screen](assets/register_screen.png)

### 3. Home Screen

![Home Screen](assets/home_screen.png)

### 4. Profile Screen

![Profile Screen](assets/profile_screen.png)

### 5. Announcements Screen

![Announcements Screen](assets/announcements_screen.png)

### 6. Schedule Screen

![Schedule Screen](assets/schedule_screen.png)

### 7. Public Holidays Screen

![Public Holidays Screen](assets/public_holidays_screen.png)

## 👥 Team Members

This project was developed collaboratively by the following six students as part of the Mobile Computing course:

1. **Farah Walid**
2. **Nour Essam**
3. **Basmala Hossam El-Din**
4. **Mariam Ahmed**
5. **Rodina Mohamed**
6. **Mesk Ayman**

**Course:** Mobile Computing  
**Project:** Smart Campus Application  
**Framework:** Flutter  
**Language:** Dart

---

⭐ Thank you for exploring the Smart Campus Application!