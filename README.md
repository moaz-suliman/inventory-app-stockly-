# Stockly

A simple inventory management mobile app for small shop owners, built with **Flutter** and **Supabase**.

Users can manage products, record stock in / stock out movements, and track low-stock items. Each user sees only their own inventory.

---

## Screenshots

### Authentication

| Login | Sign Up |
|:---:|:---:|
| <img src="screen_shot/logIn.png" width="250"> | <img src="screen_shot/signUp.png" width="250"> |

### Home and Products

| Home | Products | Product Details |
|:---:|:---:|:---:|
| <img src="screen_shot/home_page.png" width="250"> | <img src="screen_shot/product_page.png" width="250"> | <img src="screen_shot/product_detail_page.png" width="250"> |

### Add / Edit Product

| Step 1 | Step 2 |
|:---:|:---:|
| <img src="screen_shot/add_prodcut/image.png" width="250"> | <img src="screen_shot/add_prodcut/image%20copy%203.png" width="250"> |

### Movements

| Movements | Add Movement (1) | Add Movement (2) |
|:---:|:---:|:---:|
| <img src="screen_shot/movment_page.png" width="250"> | <img src="screen_shot/add_movment/image.png" width="250"> | <img src="screen_shot/add_movment/image%20copy.png" width="250"> |

### Profile

| Profile |
|:---:|
| <img src="screen_shot/profile_page.png" width="250"> |

---

## Features

- **Authentication:** sign up, log in, log out, and persistent sessions (access + refresh tokens stored securely).
- **Dashboard:** total products, low-stock count, inventory value, and recent products, all calculated from real data.
- **Products:** list, search by name, filter by category, add, edit, delete, and view details.
- **Stock movements:** record Stock In / Stock Out with notes. Quantity can never go below zero.
- **Stock status indicators:** green (in stock), orange (low stock: `quantity <= min_quantity`), red (out of stock).
- **Profile:** user name, email, about, and logout.

---

## Tech Stack

| Area | Choice |
|---|---|
| Framework | Flutter (Material 3), Android |
| Backend | Supabase (PostgreSQL, Auth, auto-generated REST API) |
| Networking | `http`, calling the Supabase REST API directly (no Supabase SDK) |
| State management | Provider |
| Dependency injection | GetIt |
| Secure storage | flutter_secure_storage |
| Fonts / formatting | google_fonts (Inter), intl |

> The `http` package was chosen on purpose (instead of Dio) to understand exactly how every REST request, header, and error is handled.

---

## Architecture

Feature-first structure with **MVVM + Repository pattern**:

```
UI (views / widgets)
   ↓
Provider (state, loading, errors)
   ↓
Repository (abstract + implementation)
   ↓
Service (ApiService + StorageService)
   ↓
Supabase REST API
```

```
lib/
├── config/
├── core/
│   ├── constants/      # api constants
│   ├── di/             # GetIt registration
│   ├── services/       # ApiService, StorageService, ApiException
│   ├── utils/          # validators
│   ├── widgets/        # shared widgets
│   └── app_color.dart  # color palette
├── main.dart
└── feature/
    ├── auth/
    ├── home_page/
    ├── products/
    ├── movment/
    ├── profile/
    ├── dash board/     # bottom navigation shell
    └── splash_page/
```

Each repository has an **abstract class** (the contract) and an **implementation**. Providers depend only on the abstract class, and GetIt provides the implementation.

---

## Backend Design

### Tables

- `categories`: predefined list (Electronics, Furniture, Stationery).
- `products`: belongs to a user and a category.
- `movements`: belongs to a user and a product (type is `IN` or `OUT`).

### Security

- **Row Level Security** is enabled on all tables, so each user can only access their own data.
- The app uses only the **publishable key**. The secret / service-role key is never used in the app.
- `movements` has **no direct insert policy**: movements can only be created through the RPC function below.

### Atomic stock updates

The `record_movement` PostgreSQL function (called via Supabase RPC) runs in a single transaction:

1. validates the type and quantity,
2. locks the product row,
3. rejects the operation if stock is not enough,
4. updates the product quantity,
5. inserts the movement record.

Quantity and movement history therefore always stay consistent.

---

## Getting Started

### 1. Create a Supabase project

1. Create a project at [supabase.com](https://supabase.com).
2. Open **SQL Editor** and run the full setup script (tables, indexes, RLS policies, and the `record_movement` function).
3. In **Authentication → Sign In / Providers → Email**, turn off **Confirm email** for local testing.

### 2. Add your keys

Open `lib/core/constants/api_constants.dart` and set:

```dart
static const String baseUrl = 'https://YOUR_PROJECT.supabase.co';
static const String anonKey = 'YOUR_PUBLISHABLE_KEY';
```

Use the **publishable / anon** key only. Never put the secret key in the app.

### 3. Run the app

```bash
flutter pub get
flutter run
```

`flutter_secure_storage` requires `minSdk 23` or higher on Android.

---

## Known Limitations

- Product images use external image URLs. Uploading from the device (Supabase Storage) is not implemented yet.
- If the initial stock movement fails after a product is created, the product stays with quantity `0`.
- The Home tab refreshes by pull-to-refresh after adding a product or movement.
- Android only.

---

## What I Learned

REST APIs and JWT authentication, Row Level Security, atomic database functions, layered architecture with Provider and GetIt, and turning a design into a real data-driven app.
