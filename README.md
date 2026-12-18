# Flashcard Maker: Deck Builder

Build a deck, set the next review, export it to study offline

Write a card's front and back, put it in a deck, and set when it should come back. The stack shows what is due, and the export gives you a printable sheet or a file you can carry to another device. Built for a student making their own cards: no account, no server, no analytics.

- Package: `com.roidnet.flashcardmaker`
- Repo: `flashcardmaker`
- Ads and purchases are wired but inert until their ids exist: an empty id
  means no ad is requested and billing stays unconfigured.

## Build

```
flutter pub get
flutter analyze
flutter test
```
