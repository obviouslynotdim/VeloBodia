<div align="center">

<p align="center">
  <img src="https://readme-typing-svg.herokuapp.com?font=Fira+Code&size=40&duration=3000&pause=1000&color=FFFFFF&center=true&vCenter=true&width=300&lines=VeloBodia" alt="VeloBodia">&nbsp;
  <img width="80" alt="VeloBodia Logo" src="https://media.tenor.com/hKjSdE-nBfsAAAAi/bike-bicycle.gif">
</p>

### VeloToulouse Bike Rental Improvement App 
**Flutter Project**  

</div>

<p align="center">
  <img src="https://img.shields.io/badge/MySQL-Database-orange?style=for-the-badge&logo=mysql">
  <img src="https://img.shields.io/badge/Figma-UI%20Design-purple?style=for-the-badge&logo=figma">
  <img src="https://img.shields.io/badge/Jira-Project%20Management-blue?style=for-the-badge&logo=jira">
</p>

---

## 📱 Features

* 📍 View nearby bike stations (map & list)
* 🚲 Check real-time bike and dock availability
* 🔓 Rent and manage bike rides
* ⏱️ Track active ride duration
* 💳 Subscription system (monthly / yearly plans)
* 👤 User profile & rental history
* 🔔 Notifications (ride reminders, updates)

---

## 🏗️ Architecture

This project follows a **clean and scalable architecture** using:

* MVVM (Model - View - ViewModel)
* Repository Pattern
* Feature-based structure

### 🔄 Data Flow

```
UI (Screen)
   ↓
ViewModel
   ↓
Repository
   ↓
API / Local Storage
   ↓
DTO → Model
   ↑
Back to UI
```

---

## 📂 Project Structure

```
lib/
│
├── app/                      # App configuration
├── core/                     # Shared utilities, theme, widgets
├── data/                     # Data layer (DTOs, repositories, APIs)
├── model/                    # Domain models
├── ui/                       # Screens, view models, states
└── main.dart
```

### Key Modules

* **data/** → API calls, DTOs, repositories
* **model/** → Clean data models
* **ui/** → Screens, ViewModels, States, Widgets
* **core/** → Reusable components, themes, utilities

---

## 🧩 Main Features Breakdown

### 🏠 Home

* Map view of stations
* Nearby station list

### 📍 Station Detail

* Available bikes & docks
* Station information

### 🚲 Rental

* Start / End ride
* Ride timer

### 💳 Subscription

* View plans
* Subscribe / Cancel
* Check active status

### 👤 Profile

* User info
* Rental history

---

## 🛠️ Technologies Used

* Flutter (Dart)
* REST API
* MVVM Architecture
* Repository Pattern

---

## 🚀 Getting Started

### 1. Clone the repository

```
git clone https://github.com/your-repo/velotoulouse-app.git
```

### 2. Install dependencies

```
flutter pub get
```

### 3. Run the app

```
flutter run
```

---

## 👥 Team Members

| Sao Sethavathanak | Eang Haysan | Rith Seyhak |

---

## 🎯 Project Purpose

This project was developed as a **final year project** to demonstrate:

* Mobile app development with Flutter
* Clean architecture design
* Real-world problem solving (urban mobility & bike rental systems)

---

## 📌 Future Improvements

* 🗺️ Google Maps integration
* 🔔 Push notifications (Firebase)
* 💳 Payment integration (Stripe / local payment)
* 📡 Real-time updates (WebSocket / Firebase)
* ⭐ Favorite stations

---

<p align="center">
This project is for educational purposes - VeloBodia Project | 2026 ©
</p>
