# VoiceBloom (Echoo)

<p align="center">
  <img src="assets/images/voicebloom1.png" alt="VoiceBloom logo" width="160">
</p>

**VoiceBloom** is a picture-based communication app for children with special needs, built with Flutter. A child taps large, clear pictures and the app speaks for them. It works the same way as AAC (Augmentative and Alternative Communication) tools: the child can say what they need, how they feel, and where they want to go, without typing anything.

> The app shows the name **"Echoo"** on its welcome screen. The project and package are named `voicebloom`.

---

## Features

- **Speaks out loud.** Each picture is read aloud with on-device text-to-speech. The default is an Indian English (`en-IN`) voice at a slower speed.
- **Yes / No sentences.** Every card has big **Yes** and **No** buttons that speak full sentences, such as *"I want to go to School"* or *"I don't want to go to School"*.
- **Large, simple cards.** One card per screen, a large image and a large label. Swipe left or right to see more cards.
- **Swipe up to open a category.** On the home screen, swiping up on a category card opens the cards inside it.
- **Haptic feedback.** The phone vibrates gently every time something is spoken, so the child knows the tap worked.
- **Works on any screen.** Cards resize for small phones, tablets and landscape mode.
- **Screen-reader friendly.** Cards and buttons have TalkBack / VoiceOver labels, and screen-reader users get an "Open" action in place of the swipe up.
- **Personalised for each child.** A short registration asks for the child's name, age and gender:
  - The app greets the child by name with a spoken "Hello" and an animation.
  - The **Periods** category only appears for girls older than 10.
- **Remembers the child.** Profile data is stored on the device, so registration only happens once. The logout button in the app bar clears it.
- **Your own photo cards.** In settings, caregivers can add new cards with a photo from the camera or gallery (for example the child's real mum, their school or their favourite snack), or replace any built-in picture with their own photo. The Yes / No sentences are filled in automatically from the category and can be edited.
- **Caregiver settings.** The gear icon on the home screen opens settings, where you can change the voice language (English India/US/UK, Hindi, Kannada), speaking speed and pitch, and edit the child's name, age and gender without logging out.

## Categories

| Category      | Cards |
|---------------|-------|
| **Urgency**   | Pee, Thirsty, Hungry, Fever, Stomach ache |
| **Food**      | Juice, Snacks, Vegetables, Fruits |
| **Activity**  | Bath, Brush, Eat, Drink water, Play, Sleep |
| **Family**    | Father, Mother, Grandmother, Grandfather, Brother, Sister |
| **Places**    | Hospital, School, Station, Airport, Mall, Temple, Bank, Hotel |
| **Feelings**  | Happy, Sad, Angry, Disgusted, Excited |
| **Rooms**     | Living room, Bedroom, Toilet, Dining room, Bathroom, Kitchen |
| **Colors**    | Red, Blue, Yellow, Green, Orange, Pink |
| **Vehicle**   | Bus, Van, Bike, Cycle, Train, Metro |
| **Senses**    | Touch, Smell, Look, Hear |
| **Helpers**   | Teacher, Doctor, Police |
| **Periods**\* | Pad, Tampon, Cramps, Hot water bag |

\* Shown only for girls older than 10.

## How it works

```
Welcome screen (3 s)
      │
      ▼
Registration ── name, gender, age ──► saved with shared_preferences
      │
      ▼
Home: "Hello <name>" greeting + animation
      │
      ├─ tap card ............ speaks the category name
      ├─ Yes / No ............ speaks a full sentence
      ├─ swipe left/right .... next / previous category
      ├─ swipe up ............ opens that category's cards
      └─ gear icon ........... settings (voice + child profile)
                                    │
                                    ├─ tap card ... speaks the item
                                    └─ Yes / No ... speaks a full sentence
```

When the app starts, it checks for a saved profile. If one exists, it opens the home screen directly and skips the welcome and registration screens.

## Tech stack

| Package | Used for |
|---------|----------|
| [`flutter_tts`](https://pub.dev/packages/flutter_tts) | Text-to-speech |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) | Storing the child's profile and voice settings on the device |
| [`image_picker`](https://pub.dev/packages/image_picker) | Taking or choosing photos for caregiver cards |
| [`path_provider`](https://pub.dev/packages/path_provider) | Storing caregiver photos in the app's own folder |
| [`lottie`](https://pub.dev/packages/lottie) | Greeting animation on the home screen |
| [`google_fonts`](https://pub.dev/packages/google_fonts) | Lato font |

Dart SDK `^3.6.2`.

## Getting started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (with Dart 3.6.2 or later)
- Android Studio or Xcode, plus an emulator, simulator or physical device

Check your setup:

```bash
flutter doctor
```

### Run the app

```bash
git clone <repo-url>
cd voicebloom
flutter pub get
flutter run
```

### Build a release

```bash
flutter build apk --release   # Android
flutter build ios --release   # iOS (requires macOS + Xcode)
```

> **Tip:** Test text-to-speech on a real device. Some emulators have no TTS engine installed, so the app stays silent on them.

## Project structure

```
lib/
├── main.dart                    # Entry point; loads saved profile and picks the start screen
├── data/
│   └── categories.dart          # ALL categories, cards and sentences live here
├── models/
│   ├── category.dart            # CardItem and Category
│   └── user_profile.dart        # The child's name, age and gender
├── services/
│   ├── speech_service.dart      # Single shared text-to-speech engine + voice settings
│   ├── custom_card_store.dart   # Caregiver photo cards and replacement photos
│   └── profile_store.dart       # Saves/loads the child's profile
├── pages/
│   ├── welcome_page.dart        # Splash / welcome screen
│   ├── registration.dart        # First-time profile form
│   ├── home_page.dart           # Greeting + category carousel
│   ├── category_page.dart       # One generic page used by every category
│   ├── settings_page.dart       # Voice settings, photo cards and profile editing
│   ├── manage_cards_page.dart   # Choose a category, see its cards, change photos
│   └── edit_card_page.dart      # Add or edit a caregiver photo card
├── widgets/
│   ├── picture_card.dart        # The big picture card with Yes / No buttons
│   ├── card_image.dart          # Shows a bundled picture or a caregiver photo
│   └── profile_form.dart        # Name / gender / age form (registration + settings)
└── utils/
    ├── routes.dart              # Named route constants
    └── validators.dart          # Form validation rules
assets/
├── images/                      # Card pictures and logo
└── lottie/                      # Greeting animation
test/                            # Unit and widget tests
```

## Adding new cards

Caregivers can add cards from inside the app (**Settings → Photo cards**). To add a built-in card for everyone, edit the data in `lib/data/categories.dart`. You don't need a new page.

1. Put the image in `assets/images/`. Use lowercase file names with underscores and no spaces (for example `ice_cream.png`).
2. Add a line to the category's list. Most categories build their sentences from a pattern, so a label and an image are enough:
   ```dart
   items: _cards('I want', "I don't want", [
     ('Juice', 'juice.png'),
     ('Ice cream', 'ice_cream.png'),   // says "I want Ice cream" / "I don't want Ice cream"
   ]),
   ```
   If a card needs its own sentences, write a full `CardItem` (see Urgency or Periods for examples).
3. Run `flutter test`. The tests check that every image exists and every card has both sentences.

To add a whole **new category**, add a `Category(...)` to `allCategories`. It appears on the home screen automatically. To show it only to some children, pass an `isVisibleFor` rule, the way Periods uses `showsPeriods`.

## Roadmap ideas

- Translated card labels and sentences (the voice language can change, but card words are English)
- Record a parent's own voice for a card
- Parent alerts: send urgent cards to a parent's phone
- Adjustable card size in settings
- A sentence strip that builds sentences from several cards

## Contributing

Issues and pull requests are welcome. Please run `flutter analyze` and `flutter test` before you open a PR.
