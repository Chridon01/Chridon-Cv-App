# Chridon Panizza — Portfolio App

A premium Flutter portfolio/CV app built with the **Obsidian Glass** design system.
Dark UI, glassmorphism, animated backgrounds, staggered motion, and a 5-tab floating dock nav.
Targets Android (arm64) and Web (Chrome / Edge).

> "I treat software like I treated tickets: reproduce, root-cause, document, automate."

---

## Contact

| | |
|---|---|
| Email | chridonpa@gmail.com |
| Phone | +264 81 8932 391 |
| Location | Windhoek, Khomas, Namibia |
| GitHub | [github.com/Chridon01](https://github.com/Chridon01) |

---

## Design System — Obsidian Glass

| Token | Value |
|---|---|
| Background | `#10131A` (Deep Obsidian) |
| Primary / Electric Blue | `#4D8EFF` |
| Secondary / Neon Cyan | `#4CD7F6` |
| Accent Orange | `#FFB786` |
| Available Green | `#4ADE80` |
| Glass Fill | `rgba(30,41,59, 0.50)` |
| Glass Border | `rgba(255,255,255, 0.10)` |

- All glass surfaces use `BackdropFilter` with `ImageFilter.blur(sigmaX: 20, sigmaY: 20)`
- Bottom floating dock — pill-shaped, blur 40px, cyan glow indicator dot under active icon
- Animated background — drifting Electric Blue / Neon Cyan orbs + subtle dot grid
- All buttons have `onTapDown` / `onTapUp` / `onTapCancel` press scale animations

---

## Sections (5-tab AnimatedSwitcher dock)

- **Home** — Availability badge, name, value prop, credential chips (CompTIA A+ / Cybersecurity Dip. / HP & Dell Certified), proof row (15+ Certs / 2+ Yrs IT / 1 Mission), CTAs
- **Journey** — 7-node vertical timeline: Maxes Office Machines → Zata Construction → GDSC Bootcamp → NIT Cybersecurity Diploma → IT Intern → IT Support Engineer → CompTIA A+ → HP/Dell Certs → Warranty Technician (current)
- **Skills** — 3 honest categories: IT Systems (Hardware Diagnosis, Printer/LaserJet, Warranty Mgmt, Windows, Networking) / Security (CompTIA A+ 2024, Cyber NQF5, DSP Security, Audit) / Software Dev (Flutter, Dart, Git, REST). "Currently learning" row with pulsing dots.
- **Projects** — 3 real GitHub repos: Renovtech (React/Supabase full-stack marketplace), Portfolio CV App (Flutter), Client-Contact (PHP/MySQL)
- **Contact** — 2×2 action grid (Email / LinkedIn / GitHub / Download CV) + availability card (phone, location) + glass message form

---

## Real Projects

| Project | Tech | Repo |
|---|---|---|
| Renovtech — Smart Home Marketplace | React 19, TypeScript, Supabase, PostgreSQL, PayFast, Vite | [Chridon01/renovtech](https://github.com/Chridon01/renovtech) |
| Portfolio CV App | Flutter, Dart, dart:ui, Material 3 | [Chridon01/Chridon-Cv-App](https://github.com/Chridon01/Chridon-Cv-App) |
| Client-Contact | PHP, MySQL, CSS, HTML | [Chridon01/Client-Contact](https://github.com/Chridon01/Client-Contact) |

---

## Tech Stack

- Flutter 3.38+ / Dart 3.8+
- `dart:ui` — `BackdropFilter`, `ImageFilter`
- `SystemChrome` — transparent status/nav bar
- Android (arm64), Web (Chrome / Edge)

---

## Getting Started

### Prerequisites

- Flutter SDK ≥ 3.38
- Android SDK with NDK 27.0.12077973

### Run on Android device (wireless ADB)

```bash
flutter devices                          # confirm your device ID
flutter run -d <device-id>
```

### Run on Chrome

```bash
flutter run -d chrome
```

### Build debug APK

```bash
flutter build apk --debug
# Output: build/app/outputs/flutter-apk/app-debug.apk
```

### Build release APK

```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

---

## Project Structure

```
lib/
  main.dart                     # Entry point, transparent status bar
  theme/
    app_theme.dart              # Obsidian Glass color tokens, gradients, typography
  models/
    portfolio_models.dart       # ProjectModel, SkillModel, SocialLink
  widgets/
    glass_card.dart             # Glassmorphism card (BackdropFilter blur)
    common_widgets.dart         # GradientText, TechTag, PrimaryButton, SecondaryButton,
                                #   FadeSlideIn, SectionHeading, GradientDivider
    animated_background.dart    # Animated orbs + dot grid background
  sections/
    hero_section.dart           # Availability badge, cert chips (15+ certs), proof row, CTAs
    journey_section.dart        # 7-node vertical career timeline
    skills_section.dart         # 3-category skill bars + currently-learning row
    projects_section.dart       # 3 real GitHub projects
    contact_section.dart        # 2x2 action grid + availability card + glass form
  screens/
    home_screen.dart            # 5-tab AnimatedSwitcher dock nav + footer
```

---

## Elevation Roadmap

| Feature | Status |
|---|---|
| Hero refactor (real name, availability, cred chips, proof row) | ✅ Done |
| Journey timeline — 7 real career milestones from CV | ✅ Done |
| 5-tab AnimatedSwitcher dock (each tab = only its section) | ✅ Done |
| CV data corrected from actual documents | ✅ Done |
| Real projects from github.com/Chridon01 | ✅ Done |
| Skills — IT/Security/Dev categories, honest % reflecting real certs | ✅ Done |
| Contact — real email, phone, location, GitHub | ✅ Done |
| Button press animations (scale + glow, all interactive widgets) | ✅ Done |
| Motion polish (scroll-triggered skill bars, noise texture) | ⬜ Next |
| go_router + deep links | ⬜ Planned |
| Widget tests + CI badge | ⬜ Planned |
| Downloadable PDF CV | ⬜ Planned |

---

## License

Private — all rights reserved by Chridon Panizza.
