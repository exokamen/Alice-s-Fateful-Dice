# Google Play Store Release Checklist for Alice's Fateful Dice

## 1. Google Play Console Setup
- [X] **Create Developer Account**: Go to [Google Play Console](https://play.google.com/console) and sign up ($25 one-time fee).
- [ ] **Verify Identity**: Complete the identity verification process.

## 2. Prepare Store Assets
- [x] **App Icon**: High-res icon (512x512 px, 32-bit PNG).
- [ ] **Feature Graphic**: 1024x500 px (JPG or 24-bit PNG, no alpha).
- [ ] **Phone Screenshots**: At least 2 screenshots (JPEG or 24-bit PNG, min 320px, max 3840px).
- [ ] **Tablet Screenshots**: 7-inch and 10-inch tablet screenshots (optional but recommended).

## 3. Store Listing Details
- [X] **App Name**: "Alice's Fateful Dice" (max 30 chars).
- [X] **Short Description**: Max 80 chars. A TTRPG dice roller: D&D, Daggerheart, CoC support. No ads, no tracking.
- [X] **Full Description**: Max 4000 chars: 
      1. Clean, intuitive interface with visual feedback
      2. No ads, no tracking - just dice
      3. Specialized mechanics (advantage/disadvantage, Hope/Fear, percentile rolls)
      4. Stat tracking and roll history
      5. Perfect for in-person or online games
      6. Fast, responsive, works offline
- [ ] **Privacy Policy URL**: A hosted URL containing your privacy policy. TODO: Add email contact info.

## 4. App Content & Compliance
- [ ] **Content Rating**: Complete the questionnaire to get an IARC rating.
- [ ] **Target Audience**: Specify target age groups.
- [ ] **News Apps**: Declare if it is a news app (No).
- [ ] **Data Safety**: Complete the Data Safety form (declare data collection/sharing).
- [ ] **Advertising ID**: Declare if you use the Advertising ID.
- [ ] **Government Apps**: Declare if you are a government entity (No).

## 5. Technical Setup (Flutter)
- [ ] **Update Version**: Check `pubspec.yaml` version (e.g., `1.0.0+1`).
- [ ] **Generate Keystore**:
    ```bash
    keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
    ```
- [ ] **Configure Signing**: Create `android/key.properties` and update `android/app/build.gradle`.
- [ ] **Build App Bundle**:
    ```bash
    flutter build appbundle
    ```

## 6. Release Management
- [ ] **Create Release**: Go to **Testing > Internal testing** or **Production**.
- [ ] **Upload Bundle**: Upload the `build/app/outputs/bundle/release/app-release.aab` file.
- [ ] **Release Notes**: Add notes for this version.
- [ ] **Review & Rollout**: Submit for review.

## 7. Post-Release
- [ ] **Monitor Vitals**: Check Android Vitals for crashes/ANRs.
- [ ] **Reply to Reviews**: Engage with users.

---

Roll with Style

Gaby's Fateful Dice brings simple, classic dice rolling to your tabletop RPG sessions. Whether you're playing Dungeons & Dragons, Daggerheart, Call of Cthulhu, or other d20 systems, this app provides fast, intuitive dice rolls with clear visual feedback.

KEY FEATURES

• Multiple Game Systems - Built-in support for D&D 5e, Daggerheart, and Call of Cthulhu
• Specialized Tools - Ability checks, saving throws, damage calculator, and more
• Advantage/Disadvantage - Full support for D&D's and Call of Cthulhu's advantage systems
• Hope & Fear Dice - Daggerheart's unique dual d12 mechanic with automatic modifiers
• Percentile Rolls - Perfect d100 rolls for Call of Cthulhu skill checks
• Roll History - Track your last 10 rolls with detailed breakdowns
• Statistics - See your averages, crits, and rolling patterns
• Jail the dice that betray you and replace them with fresh ones!
• Clean Interface - Intuitive design that gets out of your way
• Offline Ready - No internet required, works anywhere

GAME MODES

D20 Checks
Roll d20 with modifiers, advantage/disadvantage, and automatic calculations. Perfect for ability checks, saving throws, and attack rolls.

Ability Checks
Manage all your character's abilities in one place. Track proficiency bonuses, modifiers, and roll modes for each skill. Ideal for D&D 5e characters.

Damage Rolls
Calculate complex damage with multiple dice types (d4, d6, d8, d10, d12, d20, d100). Add ability modifiers, proficiency, and other bonuses. Perfect for combat encounters.

Call of Cthulhu
Specialized d100 percentile rolls with advantage/disadvantage for skill checks. Track your success rate and critical outcomes.

Daggerheart
Experience the unique Hope & Fear dual d12 system. Roll with advantage/disadvantage d6 modifiers, track critical successes (doubles), and see which die wins.

PRIVACY & PERFORMANCE

• No Ads - Focus on your game, not distractions
• No Tracking - Your rolls stay on your device
• No Account Required - Start rolling immediately
• Lightweight - Fast performance even on older devices
• Offline First - Never lose access during your game

PERFECT FOR

• Forgotten your physical dice? Fear not!
• Online RPG games
• Solo adventures
• Learning new game systems

SUPPORTED DICE

d4, d6, d8, d10, d12, d20, d100 - All the dice you need for your adventures.

FEATURES IN DETAIL

Roll History
Every roll is saved with full context - see exactly what you rolled, what modifiers were applied, and what the final result was. Perfect for resolving disputes or analyzing your luck.

Statistics Tracking
Track your rolling patterns over time. See your average rolls, count your natural 20s and 1s, and discover which way Fate leans today.

Dice Pool Management
Manage multiple dice with the Dice Pool and Dice Jail system. Perfect for complex rolls or when you need to replace a die that keeps betraying you, so it knows who's boss.

Responsive Design
Optimized for phones and tablets. The interface adapts to your screen size, whether you're on a small phone or a large tablet.

SUPPORT

Questions or feedback? Contact us through the in-app link.

---

Start your adventure with Alice's Fateful Dice - and forge your own destiny!
