# Obsigiac - Full Stack Task Manager

Obsigiac is a mobile task management application built with **Flutter** (Frontend) and **Node.js/Express/MongoDB** (Backend). It features secure user authentication, real-time database synchronization, and a beautiful glassmorphic UI.

## Features
*   **User Authentication**: Secure Login & Registration using JWT.
*   **Task Management**: Create, Read, Update, and Delete tasks.
*   **Cloud Sync**: All data is stored in MongoDB.
*   **Responsive UI**: Optimized for mobile devices.

## Tech Stack
*   **App**: Flutter (Dart)
*   **Backend**: Node.js, Express.js
*   **Database**: MongoDB (Atlas)
*   **Auth**: JSON Web Tokens (JWT) & bcryptjs

## Setup Instructions

### 1. Backend Setup
The backend handles API requests and database connections.
1.  Navigate to the backend folder:
    ```bash
    cd backend
    ```
2.  Install dependencies:
    ```bash
    npm install
    ```
3.  Configure Environment:
    -   Ensure `.env` exists with your `MONGO_URI`, `PORT`, and `JWT_SECRET`.
4.  Start the server:
    ```bash
    node server.js
    ```
    *Terminal should confirm: `Server running...` and `MongoDB Connected`.*

### 2. Mobile App Setup
1.  Ensure you have the Flutter SDK installed.
2.  **Running on Physical Device**:
    -   Connect your phone to the same WiFi as your computer.
    -   Open the App -> Click the **Settings Gear (⚙️)** on the login screen.
    -   Enter your computer's IP: `http://192.168.x.x:3000`.
    -   *No source code modification required!*
3.  Run the application:
    ```bash
    flutter run
    ```

## API Documentation
See [API_DOCUMENTATION.md](API_DOCUMENTATION.md) for detailed endpoint usage.

## Assignment Checkliist (Deliverables)
- [x] **Mobile Application**: Flutter App (Source Code Included).
- [x] **Backend**: Node.js/Express with MongoDB (Source Code Included).
- [x] **User Auth**: Registration, Login, and **Social Login (Google/Facebook)**.
- [x] **Dashboard**: Real-time stats fetching.
- [x] **CRUD**: Create, Read, Update, Delete tasks.
- [x] **Security**: JWT & Password Hashing implemented.
- [x] **Documentation**: API Docs & README included.

