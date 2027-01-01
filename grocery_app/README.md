# Petal Market

A grocery shopping app built with Flutter and Firebase, with two roles:
**customer** (browse, cart, order, track) and **admin** (manage the store).

## Tech stack

- Flutter (Android, iOS and web for testing), Riverpod (state), GoRouter (navigation)
- Firebase: Authentication, Cloud Firestore
- Cloudinary (free image hosting)

## Design decisions: free Firebase plan

The project runs on the free **Spark** plan. Cloud Functions and Cloud Storage
need the paid Blaze plan, so:

| Need | What we use instead |
|---|---|
| Admin role | The `role` field in `users/{uid}`, protected by the security rules |
| Product and category images | Cloudinary (the app saves only the image URL) |
| Placing orders | A Firestore transaction in the app (later days) |
| Rating summary and reports | Calculated in the app (later days) |
| Push notifications | Skipped. Order status updates live through Firestore |

The `functions/` folder holds a Cloud Functions design (custom admin claims).
It is **not deployed**. It shows how a production version would work.

## Getting started

1. Install Flutter and the Firebase CLI.
2. Run `flutterfire configure` to create `lib/firebase_options.dart`.
3. Run `flutter pub get`.
4. Open `lib/core/config/app_config.dart` and set your Cloudinary **cloud name**
   and **unsigned upload preset**.
5. Deploy the security rules: `firebase deploy --only firestore:rules`
6. Run the app: `flutter run -d chrome` (or a connected Android phone).

## How to promote an admin

Everyone who signs up is a **customer**. Nobody can make themselves an admin,
because the rules forbid changing `role` from the app.

1. The person signs up in the app.
2. Open the Firebase console, then **Firestore Database**, then **users**.
3. Open their document and change the field `role` from `customer` to `admin`.
4. The app moves them to the admin area within a second.

To remove admin access, change `role` back to `customer`.

## Firestore collections

| Collection | Purpose | Who can write |
|---|---|---|
| `users/{uid}` | Profile, addresses, `role` | The owner (never the role) |
| `users/{uid}/favorites/{productId}` | Saved products | The owner |
| `categories/{id}` | Aisles: name, image, order, visibility | Admin |
| `banners/{id}` | Home slides: image, title, link, order, on/off | Admin |
| `products/{id}` and `variants/{id}` | Products and their sizes and prices | Admin |
| `products/{id}/reviews/{uid}` | One review per user | The owner |
| `carts/{uid}` | One cart per user | The owner |
| `orders/{id}` | Orders with status history | Customer creates or cancels, admin updates |
| `settings/app` | Delivery fee, minimum order, store open | Admin |
| `reports/{id}` | Saved reports | Admin |

Built so far: `users`, `categories`, `banners`.
The rest have rules already and get their screens in later weeks.

## Security rules (`firestore.rules`)

- Signed-out visitors can read nothing.
- Signed-in users can read the store data (categories, banners, products, settings).
- Only an admin (`role == 'admin'` in the user's profile) can write store data,
  and the data must have the right shape (for example, a category needs a picture).
- A user can create only their own profile, only as a `customer`, and can never change their `role`.
- Carts, favorites and orders are private to their owner (admins can read all orders).
- A customer can cancel an order only before it is packed, and can change nothing else.
- Everything that is not listed is denied.

## Testing

```bash
flutter analyze   # code checks
flutter test      # unit tests

# Security rules, in the local emulator (needs Java):
npm --prefix rules_test install
firebase emulators:exec --only firestore --project demo-petal-market "npm --prefix rules_test test"
```

## Folder structure

- `lib/core/` theme, routes, constants, utils, errors, config
- `lib/data/` models, services, repositories
- `lib/features/` customer and admin features
- `lib/shared/` widgets used by both roles
- `rules_test/` security rules tests
- `functions/` reference Cloud Functions design (not deployed)

## Progress

- [x] Week 1: setup, theme, models, services, login and signup, roles, security rules
- [x] Admin: categories and banners, with images
- [ ] Admin: products and variants
- [ ] Customer: home, aisles, product detail, search
- [ ] Cart, checkout, orders and tracking
- [ ] Reports and settings

## Known limitations

- Images are uploaded with an unsigned Cloudinary preset, so anyone who finds the
  preset name could upload to the account. A production app would sign uploads on a server.
- Deleting a category or banner does not delete its picture from Cloudinary.
- The admin check reads the user's profile inside the rules. A production app
  would use a custom claim set by a Cloud Function.