# Rehlah — رحلة

A packing checklist that sorts what you need by kind and keeps an honest count of what is actually in the bag.

## What it does

- Add what you are taking and which kind of thing it is: clothes, personal things, documents, electronics, or anything else.
- Each item is a tick. The header shows how many of how many are packed and a progress bar, and says how many are left.
- The list is grouped by kind, each group with its own count, so nothing gets buried.
- One button puts the whole list back to unpacked for the trip home.
- The list is saved on the device with `shared_preferences`, so it is still there next time.

## Built with

Flutter and Dart. The rules live in `lib/logic/packing.dart` so they can be tested without the UI: the tick, the progress, what is left, the grouping by kind, the count per kind, removing, and unpacking everything.

```
lib/main.dart                  the app and the right-to-left wrapper
lib/logic/packing.dart         items, kinds, progress, grouping
lib/screens/home_screen.dart   the list, the groups and the add dialog
test/packing_test.dart         tests for the rules
```

## Running it

```
flutter test
flutter run -d chrome
```
