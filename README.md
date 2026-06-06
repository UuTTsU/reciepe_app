# 🍽️ Flutter Recipe App

A Flutter application that fetches recipes from the [DummyJSON API](https://dummyjson.com/recipes), featuring a clean architecture, BLoC state management, animations, and Lottie.

---

## 📁 Project Structure

```
lib/
├── core/
│   ├── constants/       # API constants
│   ├── theme/           # App theme & colors
│   └── utils/           # Service locator (GetIt)
├── data/
│   ├── datasources/     # Dio HTTP client
│   ├── models/          # RecipeModel, RecipesResponse
│   └── repositories/    # Repository implementation
├── presentation/
│   ├── blocs/           # RecipesBloc, RecipeDetailBloc
│   ├── screens/         # RecipesListScreen, RecipeDetailScreen
│   └── widgets/         # Cards, chips, Lottie widgets
└── main.dart
```

---

## ✅ Features

### Screen 1 – Recipe List
- Recipe cards with photo, name, cuisine, difficulty, cook time, rating, calories, servings
- Pull-to-refresh
- Infinite scroll pagination
- Fade + slide-in animation per card (Implicit `TweenAnimationBuilder`)
- Press scale feedback (`AnimatedScale`)

### Screen 2 – Recipe Detail
- Full-screen image with `SliverAppBar`
- Hero transition from list → detail (image + name)
- Content fade-in + slide-up on load (Explicit `AnimationController`)
- FAB bounce animation (`elasticOut`)
- Tab switcher (Ingredients / Instructions) with `AnimatedSwitcher`
- Staggered list animations for ingredients and steps
- Meal type bottom sheet

### Animations
| Type | Where Used |
|------|-----------|
| `TweenAnimationBuilder` (Implicit) | Card fade-in + slide per index |
| `AnimatedScale` (Implicit) | Card press feedback |
| `AnimatedContainer` (Implicit) | Tab bar selection highlight |
| `AnimatedSwitcher` (Implicit) | Tab content switch |
| `AnimationController` + `FadeTransition` + `SlideTransition` (Explicit) | Detail screen content entrance |
| `AnimationController` + `ScaleTransition` (Explicit) | FAB elastic bounce |
| Hero animations | Image + title transition between screens |
| Lottie | Loading, Error, Empty states |

---

## 🚀 Setup & Run

### 1. Install dependencies
```bash
flutter pub get
```

### 2. Run the app
```bash
flutter run
```

### 3. (Optional) Add local Lottie files
Download `.json` files from [LottieFiles](https://lottiefiles.com) and place them in `assets/lottie/`:
- `assets/lottie/loading.json`
- `assets/lottie/error.json`
- `assets/lottie/empty.json`

Then update `lottie_widgets.dart` to use `Lottie.asset(...)` instead of `Lottie.network(...)`.

---

## 📦 Dependencies

| Package | Purpose |
|---------|---------|
| `flutter_bloc` | State management |
| `equatable` | Value equality for BLoC states |
| `dio` | HTTP client |
| `lottie` | Lottie animations |
| `cached_network_image` | Efficient image loading |
| `get_it` | Dependency injection |

---

## 🌐 API

- **List:** `GET https://dummyjson.com/recipes?limit=20&skip=0`
- **Detail:** `GET https://dummyjson.com/recipes/{id}`
