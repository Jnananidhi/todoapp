# To-Do App (Bloc + MVVM)

A simple, entry-level Flutter to-do app that demonstrates:

- Local storage (todos are saved on the device with `shared_preferences`)
- Mark todos complete / incomplete
- Offline syncing (changes are saved locally first, then pushed to a fake
  server when the device is online)
- Search todos by title

## How it works (MVVM + Bloc)

The app is split into small, single-responsibility layers (SOLID):

```
View (widgets)  ->  ViewModel (Bloc)  ->  Repository  ->  Data sources
```

- **Model** (`lib/models/todo.dart`): the `Todo` data class.
- **View** (`lib/view/`): pure UI. Sends events to the Bloc and rebuilds from
  its state. No `setState` and no business logic.
- **ViewModel** (`lib/viewmodel/`): `TodoBloc` receives events and emits state.
- **Repository** (`lib/data/repositories/`): the single source the Bloc talks
  to. Local storage is the source of truth; it syncs to remote when online.
- **Data sources** (`lib/data/datasources/`): local (SharedPreferences) and a
  fake remote (simulated network) hidden behind interfaces.
- **Core** (`lib/core/`): `ConnectivityService` for online/offline detection.

### Offline sync in one line

Every change is saved locally with `isSynced = false`. When the app is online
(checked on each change, on startup, and whenever the connection returns),
the pending items are pushed to the server and marked `isSynced = true`.

## Run

```bash
flutter pub get
flutter run
```
