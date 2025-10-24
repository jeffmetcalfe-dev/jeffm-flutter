# 🧭 Task & Expense Tracker (Flutter)

A clean, minimalist **Flutter** demo that showcases reactive UI, sorting, and **persistent local storage with Hive**.  
It includes a **Task Tracker** with priorities and a **Budget/Expense Tracker** with live budget status and warnings.

---

## Features

- **Task Tracker**
  - Add and delete tasks
  - Priority levels: High / Medium / Low
  - Sorting: Recent, Priority, Alphanumeric (natural)

- **Expense Tracker**
  - Set a **budget**
  - Add expenses with amount and timestamp
  - Live total vs. budget with **red warning** when over budget
  - Sorting: Recent, Alphanumeric (natural), Amount Low→High, Amount High→Low
  - Optional color scaling: larger expenses skew card color toward red

- **Persistence**
  - Uses **Hive** for local storage across web and mobile

---

## Tech Stack

- **Framework:** Flutter (Material)
- **Language:** Dart
- **State:** Stateful widgets + Hive boxes
- **Storage:** Hive / hive_flutter
- **Deployment (web):** Firebase Hosting

---

## Author

**Jeff Metcalfe**  
Link: https://jeffm-flutter-demo.web.app/
