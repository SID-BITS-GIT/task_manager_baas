# Task Manager App (Flutter + Back4App)

A clean and simple Task Manager application built using **Flutter** and
**Back4App (Parse Server)**.\
Users can **sign up, log in, create tasks, edit tasks, delete tasks, and
mark tasks as completed**.

------------------------------------------------------------------------

## 🚀 Features

-   User authentication (Signup/Login)
-   Add new tasks
-   Edit existing tasks
-   Delete tasks
-   Mark tasks as completed
-   Tasks stored securely in Back4App
-   Only logged‑in user's tasks are fetched
-   Email validation for university domain

------------------------------------------------------------------------

## 🛠️ Tech Stack

-   **Flutter**
-   **Dart**
-   **Back4App** (Parse Server)
-   **parse_server_sdk_flutter**

------------------------------------------------------------------------

## 📦 Installation

``` bash
git clone <repo-url>
cd task_manager_baas
flutter pub get
flutter run
```

------------------------------------------------------------------------

## 🧩 Project Structure

    lib/
     ├── screens/
     │    ├── login_screen.dart
     │    ├── register_screen.dart
     │    ├── home_screen.dart
     │    └── task_form_screen.dart
     ├── services/
     │    └── parse_service.dart
     └── main.dart

------------------------------------------------------------------------

## 🔧 Backend (Back4App)

Required Class in Back4App:

### **Task**

  Field         Type                Description
  ------------- ------------------- ----------------------
  title         String              Task title
  description   String              Task details
  completed     Boolean             Whether task is done
  user          Pointer\<\_User\>   Logged‑in user

------------------------------------------------------------------------

## ▶️ Running the App

Ensure you have: - Flutter SDK installed - Back4App app with valid
keys - Correct App ID & Client Key in `parse_service.dart`

Then run:

``` bash
flutter run
```

it will ask for the device you want to run the app on

"
Connected devices:
Windows (desktop) • windows • windows-x64    • Microsoft Windows [Version 10.0.26200.6725]
Chrome (web)      • chrome  • web-javascript • Google Chrome 142.0.7444.60
Edge (web)        • edge    • web-javascript • Microsoft Edge 142.0.3595.53
[1]: Windows (windows)
[2]: Chrome (chrome)
[3]: Edge (edge)
"

select one and the app will run

------------------------------------------------------------------------

## 📄 License

This project is for academic use.
