You are an expert Flutter developer.  
Generate a complete Flutter project scaffold for an offline **POS (Point of Sale)** application for a **fruit and vegetable store**, with the following details:

### 🧩 Tech Stack

- **Framework:** Flutter (latest stable version)
- **State Management:** Riverpod (hooks_riverpod)
- **Local Database:** SQLite (using drift) OR Hive (recommend best fit)
- **UI Framework:** Material 3 + responsive layout

### 🎯 App Overview

The app is a **POS system** for managing transactions, stock, and finances in a fruit & vegetable store.

### 📱 Core Features

1. **Transaction Management**

   - Create new sales transactions
   - Add multiple items (fruit/vegetable) per transaction
   - Support quantity, unit price, and total calculation
   - Generate receipt number (auto-increment)
   - Show total sales per day

2. **Inventory Management**

   - Manage stock of products (fruit & vegetable)
   - Each product has:
     - name
     - type (fresh/wet or dry)
     - unit (kg, pcs, bundle, etc.)
     - stock quantity
     - purchase price
     - selling price
   - Auto-reduce stock after sales
   - Add/edit/delete products

3. **Financial Management**
   - View daily, weekly, monthly reports
   - Calculate total sales, profit, and expense
   - Simple charts/summary

### 🗂 Folder Structure

Use a clean, modular folder architecture like:

lib/
├─ main.dart
├─ core/
│ ├─ utils/
│ ├─ constants/
├─ data/
│ ├─ models/
│ ├─ db/
│ └─ repositories/
├─ features/
│ ├─ transaction/
│ ├─ inventory/
│ └─ finance/
├─ providers/
└─ ui/
├─ pages/
├─ widgets/
└─ dialogs/

### ⚙️ Additional Requirements

- Use **Riverpod providers** for state management (e.g. productProvider, transactionProvider)
- Use Hive with adapters
- Include basic UI pages:
  - Dashboard Page (summary & charts)
  - Inventory Page
  - Transaction Page
  - Finance Report Page
- Include dummy data seeder
- Implement a simple **theme.dart** for consistent Material 3 colors
- Prepare a **receipt print preview page** (no printer integration yet)

### 📋 Deliverables

Generate:

1. Complete project folder structure with example files.
2. Example Riverpod providers (for products, transactions, finance).
3. Example Drift/Hive models for Product, Transaction, TransactionItem.
4. Simple working UI with navigation between pages (bottom navigation or sidebar).
5. Demo data seeding logic.

### 🧠 Notes

- Keep the UI simple, functional, and easy to extend later.
- Ensure all code is null-safety compliant.
- Include comments explaining the logic for key classes.
