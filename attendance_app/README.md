# GraminSync 📱🇮🇳
### Automated Attendance System for Rural Schools (SIH 2025)

**GraminSync** is an offline-first mobile application designed to automate attendance in rural schools with limited internet connectivity. It utilizes Geofencing and Facial Recognition to ensure data integrity and prevent proxy attendance.

## 🚀 Features
*   **Offline-First:** Works 100% without internet. Syncs automatically when online.
*   **Geofencing:** Ensures teachers are physically present at the school.
*   **Face Detection:** Verifies identity using on-device ML.
*   **Dashboard:** Centralized admin panel for government officials.

## 🛠️ Tech Stack
*   **Mobile:** Flutter (Dart) + Hive (Local DB)
*   **Backend:** Node.js + Express
*   **Database:** MongoDB (Cloud)
*   **AI/ML:** Google ML Kit

## 📂 Structure
*   `/mobile_app`: Flutter Application
*   `/backend`: Node.js API Server

## 🏁 Getting Started
1.  Navigate to `mobile_app` and run `flutter run`.
2.  Navigate to `backend` and run `npm install && npm start`.
