# Quiz Flutter App 🎮

A comprehensive multiplayer quiz application built with Flutter, featuring modern UI/UX design, real-time gameplay, and extensive customization options.

## 📱 Features

### Game Modes
- **Offline Quiz Mode** - Play solo with customizable question sets
- **Online Multiplayer Quiz** - Compete with friends in real-time
- **Story Game Mode** - Interactive narrative-based quiz experiences
- **Get to Know Game** - Icebreaker questions for social gatherings
- **Custom Quiz Builder** - Create your own quiz questions and categories

### Core Functionality
- ✅ **Multi-language Support** - Internationalization with easy language switching
- ✅ **Multiple Answer Types** - Single choice, multiple choice, true/false
- ✅ **Player Management** - Invite and manage multiple players
- ✅ **Live Leaderboards** - Real-time scoring and rankings
- ✅ **Result Analytics** - Detailed performance statistics and history
- ✅ **Answer Review** - Review correct/incorrect answers with explanations
- ✅ **Timer & Counters** - Customizable time limits per question
- ✅ **Celebration Animations** - Trophy, medals, and achievement displays

### UI/UX Highlights
- 🎨 **Modern Light Theme** - Glassmorphism design with gradient backgrounds
- 🎨 **Consistent Design System** - Centralized AppTheme with reusable components
- 🎨 **Smooth Animations** - Fade, slide, and shimmer transitions
- 🎨 **3D Card Effects** - Elevated shadows and depth perception
- 🎨 **Responsive Layout** - Optimized for phones and tablets

## 🏗️ Architecture

### Project Structure
```
lib/
├── main.dart                                    # App entry point
├── design_system.dart                          # Centralized theme & styling
├── common_bottom_nav.dart                      # Bottom navigation bar
├── side_navigation_drawer.dart                 # Side menu drawer
│
├── Core Screens/
│   ├── home_screen.dart                       # Main dashboard
│   ├── main_menu_screen.dart                  # Menu navigation
│   ├── welcome_back_screen.dart               # Login/welcome
│   └── verification_screen.dart               # OTP/verification
│
├── Game Modes/
│   ├── all_games_screen.dart                  # Game mode selection
│   ├── game_types_screen.dart                 # Game type categories
│   ├── new_game_screen.dart                   # New game creation
│   ├── offline_quiz_screen.dart               # Single player quiz
│   ├── offline_quiz_game_screen.dart          # Offline gameplay
│   ├── enhanced_quiz_screen.dart              # Enhanced multiplayer
│   ├── quiz_screen.dart                       # Standard quiz mode
│   ├── get_to_know_game_screen.dart          # Icebreaker game
│   └── test_screen.dart                       # Testing/demo mode
│
├── Story Game Mode/
│   ├── story_selection_screen.dart            # Story selection
│   ├── story_start_screen.dart                # Story game start
│   ├── story_leader_instruction_screen.dart   # Leader instructions
│   └── story_players_ready_screen.dart        # Player ready status
│
├── Quiz Creation & Management/
│   ├── custom_quiz_builder_screen.dart        # Quiz creation tool
│   └── custom_quiz_manager_screen.dart        # Manage custom quizzes
│
├── Setup & Configuration/
│   ├── offline_quiz_setup_screen.dart         # Offline quiz settings
│   ├── online_quiz_setup_screen.dart          # Online quiz setup
│   ├── get_to_know_setup_screen.dart         # Icebreaker setup
│   ├── choose_players_screen.dart             # Player selection
│   ├── invite_players_screen.dart             # Send invitations
│   ├── invitation_screen.dart                 # Invitation management
│   ├── options_screen.dart                    # Game options
│   └── platform_test_screen.dart              # Platform testing
│
├── Results & Analytics/
│   ├── multi_player_quiz_results_screen.dart  # Multiplayer results
│   ├── multi_player_quiz_results_screen_new.dart # Updated results
│   ├── offline_quiz_results_screen.dart       # Solo results
│   ├── quiz_results_screen.dart               # Standard results
│   ├── modern_quiz_results_screen.dart        # Modern results UI
│   ├── comprehensive_quiz_results_screen.dart # Detailed analytics
│   ├── multi_player_answer_review_screen.dart # Answer review
│   ├── quiz_answer_screen.dart                # Answer display
│   ├── game_summary_screen.dart               # Game summary
│   └── result_history_screen.dart             # Historical results
│
├── Leaderboards & Rankings/
│   ├── leaderboard_screen.dart                # Main leaderboard
│   ├── quiz_leaderboard_screen.dart           # Quiz-specific ranks
│   ├── ranking_screen.dart                    # Player rankings
│   └── statistics_screen.dart                 # Player statistics
│
├── User Profile & Settings/
│   ├── modern_profile_screen.dart             # Modern profile UI
│   ├── user_profile_screen.dart               # User profile view
│   ├── users_screen.dart                      # User management
│   ├── personalization_screen.dart            # App customization
│   ├── notifications_screen.dart              # Notification center
│   ├── language_selection_screen.dart         # Language settings
│   └── skills_screen.dart                     # Skills/achievements
│
├── Information & Support/
│   ├── information_screen.dart                # App information
│   ├── help_center_screen.dart                # Help & FAQs
│   ├── about_us_screen.dart                   # About the app
│   ├── feedback_screen.dart                   # User feedback
│   ├── terms_conditions_screen.dart           # Terms & conditions
│   └── localization_demo_screen.dart          # i18n demonstration
│
├── Components/
│   └── components/                            # Reusable UI components
│
├── Models/
│   └── models/                                # Data models
│
├── Services/
│   └── services/                              # Business logic & APIs
│
├── Utils/
│   └── utils/                                 # Helper functions
│
├── Widgets/
│   └── widgets/                               # Custom widgets
│
└── Localization/
    └── l10n/                                  # Language files
```

## 🎨 Design System

### AppTheme Configuration
The app uses a centralized design system (`design_system.dart`) with:

**Color Palette:**
- Primary: `#667EEA` (Indigo)
- Gradients: Multi-color background gradients
- Glass effects: Frosted glassmorphism overlays
- Status colors: Success, warning, error, info variants

**Typography:**
- Font Family: Google Fonts (Inter, Poppins)
- Scale: Display, Headline, Title, Body, Label variants
- Weights: 400-900 with proper letter spacing

**Spacing System:**
- 8px grid: `spaceXS` (4px) to `space4XL` (96px)
- Golden ratio scaling for visual harmony

**Shadows:**
- 3D elevation system: Small, Medium, Large, Elevated
- Colored accent shadows for depth
- Glassmorphic blur effects

**Components:**
- Reusable button styles
- Card variants with 3D effects
- Form input components
- Loading states and animations

## 🚀 Getting Started

### Prerequisites
- Flutter SDK: `>=3.0.0`
- Dart SDK: `>=3.0.0`
- Android Studio / VS Code
- Android SDK or iOS development tools

### Installation

1. **Clone the repository**
```bash
git clone https://github.com/nileshpatil6/Quiz-flutter-apk.git
cd Client2.0
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Run the app**
```bash
flutter run
```

### Build for Production

**Android:**
```bash
flutter build apk --release
# or for app bundle
flutter build appbundle --release
```

**iOS:**
```bash
flutter build ios --release
```

**Web:**
```bash
flutter build web --release
```

## 📦 Dependencies

### Core Packages
- `google_fonts` - Custom typography
- `shared_preferences` - Local data storage
- `sqflite` - SQLite database
- `path_provider` - File system access

### UI/UX
- `lottie` - Animation files
- `flutter_svg` - Vector graphics
- `cached_network_image` - Image optimization

### Functionality
- `device_info_plus` - Device details
- `package_info_plus` - App version info
- `url_launcher` - External links
- `permission_handler` - Runtime permissions
- `flutter_local_notifications` - Push notifications

### Authentication
- `pinput` - PIN input widget
- `sms_autofill` - OTP autofill
- `smart_auth` - Authentication helpers

## 🎯 Key Features Breakdown

### Multiplayer Quiz System
- Real-time player synchronization
- Turn-based answer submission
- Live score updates
- Player ranking with medals (🥇🥈🥉)
- Answer reveal with player selections
- Multi-select answer support

### Custom Quiz Builder
- Create unlimited questions
- Multiple question types
- Category organization
- Difficulty levels
- Time limit customization
- Import/Export functionality

### Result Analytics
- Detailed performance metrics
- Question-by-question review
- Correct vs incorrect answer breakdown
- Time spent per question
- Historical result tracking
- Exportable result summaries

### Story Game Mode
- Narrative-driven gameplay
- Category-based progression
- Get to Know questions
- Discussion prompts
- Compatibility scoring
- Like/Chat system per question

## 🛠️ Recent Updates

### October 10, 2025
- ✅ Fixed 25+ lint warnings across codebase
- ✅ Updated deprecated API usage (Radio, Matrix4)
- ✅ Migrated multi-player results screen to light theme
- ✅ Added celebration icons (trophies, medals, stars)
- ✅ Enhanced multi-select answer review display
- ✅ Improved animation handling for hot reload
- ✅ Code quality improvements with const keywords
- ✅ Removed unused imports and methods

## 🌐 Localization

The app supports multiple languages with easy switching:
- English (default)
- Additional languages via `l10n.yaml` configuration
- RTL support ready
- Locale-specific date/time formatting

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

### Code Style
- Follow Flutter/Dart style guide
- Use meaningful variable names
- Add comments for complex logic
- Maintain consistent formatting (use `dart format`)
- Write widget tests for new features

## 📝 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 👥 Team

**Developer:** Nilesh Patil
**Repository:** [Quiz-flutter-apk](https://github.com/nileshpatil6/Quiz-flutter-apk)

## 📧 Contact & Support

- **Issues:** [GitHub Issues](https://github.com/nileshpatil6/Quiz-flutter-apk/issues)
- **Email:** Contact through GitHub profile
- **Feedback:** Use in-app feedback screen

## ⚡ Performance

- Optimized widget rebuilds
- Lazy loading for large lists
- Cached images and fonts
- Minimal dependencies
- Efficient state management

## 🔮 Roadmap

### Planned Features
- [ ] Social login integration
- [ ] Cloud save/sync
- [ ] Global leaderboards
- [ ] Voice questions
- [ ] Image-based questions
- [ ] Power-ups and boosters
- [ ] Achievement system
- [ ] Friend challenges
- [ ] Tournament mode
- [ ] AI-generated questions

---

**Made with ❤️ using Flutter**
