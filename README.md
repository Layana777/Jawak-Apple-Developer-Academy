🏃‍♂️ Activity – Personalized Onboarding & Discovery App (SwiftUI)

A SwiftUI-based iOS app that helps users discover activities they love through a smooth onboarding flow and clean, Arabic-localized UI.
The app includes a splash screen animation, personalized onboarding steps (name entry + interest selection), and a main tab view with categorized activities.

✨ Features

🟣 Animated Splash Screen – smooth fade-in logo transition.

🪪 Personalized Onboarding – save user name and favorite categories with UserDefaults.

🏷️ Category Selection UI – visually appealing pill-style buttons for interests.

🏠 Main Tab View – displays ActivityHomeView and future app sections.

🌐 RTL Arabic Support – full localization and layout direction handling.

💾 State Persistence – onboarding progress saved automatically.

🧱 Tech Stack

SwiftUI

MVVM-style structure

SwiftData (for persistence setup)

UserDefaults (lightweight storage)

Animations with withAnimation and task APIs

## ⚙️ Setup

### Configuration

This project requires an OpenAI API key to function. Follow these steps:

1. Copy the template config file:
   ```bash
   cp activity/Config.swift.template activity/Config.swift
   ```

2. Open `activity/Config.swift` and replace `YOUR_OPENAI_API_KEY` with your actual OpenAI API key

3. The `Config.swift` file is gitignored and will not be committed to version control

**⚠️ Important:** Never commit your actual API keys to git. Always use the template file for sharing.
