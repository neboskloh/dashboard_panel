# user_mgmt

# Flutter Admin Panel

A Flutter-based **Admin Panel** for managing users and monitoring active sessions.  
The app integrates with a backend API (`api_service.dart`) for authentication, user management, and session control.  
It uses **Provider** with `ChangeNotifier` for clean and reactive **state management**.

---

## ✨ Features

- 🔐 **Authentication**
  - Login with username/password
  - JWT token storage via `SharedPreferences`
  - Automatic session heartbeat
  - Secure logout (client + server)

- 👥 **User Management**
  - Fetch all users
  - Display total user count
  - Create new users
  - Update user status (active/inactive)
  - Delete users

- 🖥️ **Session Management**
  - Fetch active sessions
  - Terminate sessions remotely

- ⚙️ **State Management**  ## not yet implement
  - `Provider` + `ChangeNotifier`
  - `SessionState` for login/logout
  - `UsersState` for CRUD user operations
  - `ActiveSessionsState` for session handling

---

## 📂 Project Structure


