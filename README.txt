# BlackJack+

A feature-rich blackjack game built with Godot 4.5, featuring multiple game modes, power-ups, quests, and a store system.

![Game Banner]<img width="1470" height="878" alt="Screenshot 2025-12-05 at 1 42 13 PM" src="https://github.com/user-attachments/assets/47309d95-b33e-4ee1-9aad-e28e13bd2e32" />
) <!-- Add a banner image if you have one -->

---

## 📌 Overview

**BlackJack+** is a modern take on traditional blackjack, offering expanded gameplay mechanics, power-ups, quests, polished UI/UX, and a fully functional store system. This repository serves as the final implementation for our team project and is structured to be easily browsable, buildable, and usable by instructors, teammates, and recruiters.

Anyone cloning this repository should be able to build, install, and run the game without any guesswork.

![Main Menu]<img width="1470" height="868" alt="Screenshot 2025-12-05 at 1 43 45 PM" src="https://github.com/user-attachments/assets/e11219e9-d185-4e93-8059-49e8c807d8cf" />
)
---

## 🎮 Features

### Core Gameplay
- **Classic Blackjack Mode** – Traditional rules and gameplay
- **Blackjack+ Mode** – Enhanced mechanics with special power-ups
- **Betting System** – Manage your balance, place bets, and grow your bankroll
- **Advanced Actions** – Hit, Stand, Double Down, and Split

### Extended Systems
- **Quest System** – Complete daily and weekly challenges to earn rewards
- **Power-Up Store** – Purchase and equip power-ups including:
  - 💰 Double Rewards
  - 🛡️ Insurance Boosts
  - 👀 Peek at Dealer Cards
  - 🃏 Extra Draw Card
  - 🍀 Lucky Card
- **Audio Controls** – Adjustable music and SFX volumes
- **Fullscreen Support** – Toggle between windowed and fullscreen modes
- **Modern UI** – Clean, pixel-art–inspired visuals with smooth animations

---

## 🖥️ Requirements

- **Godot Engine:** Version 4.5 or newer
- **Operating System:** Windows, macOS, or Linux
- **GPU:** Any GPU supporting Godot 4 (GL Compatibility mode supported)
- **Storage:** ~100 MB free space

---

## 📦 Installation & Setup

### 1. Clone the Repository
```bash
git clone https://github.com/NMSU-CS-CS371/team-project-blackjack.git
cd team-project-blackjack
```

### 2. Open in Godot

1. Launch **Godot Engine 4.5**
2. Click **Import**
3. Navigate to and select the folder containing `project.godot`
4. Click **Import & Edit**

### 3. Run the Project

**Option A: Run in Editor**
- Click the **Play** button (▶️) in the Godot editor

**Option B: Export for Production**
- Go to **Project → Export**
- Select your target platform (Windows/macOS/Linux)
- Export using Godot's export templates

---

## 🕹️ How to Play

### Starting the Game

1. Launch the game
2. From the main menu, choose:
   - **Blackjack** – Classic mode with traditional rules
   - **Blackjack+** – Enhanced mode with power-ups
   - **Quests** – View and complete challenges
   - **Store** – Purchase power-ups with earned currency

### Game Actions

| Action | Description |
|--------|-------------|
| **Hit** | Draw an additional card |
| **Stand** | Hold your current hand |
| **Double Down** | Double your bet and receive one final card |
| **Split** | Split identical pairs into two separate hands |
| **Betting** | Use UI buttons to adjust your wager (5, 10, 25 chips) |

### Power-Ups (Blackjack+ Mode Only)

Purchase power-ups from the store to gain strategic advantages:

- **Double Rewards** – Earn 2x payout on wins
- **Insurance** – Protect against dealer blackjack
- **Peek Dealer** – See one of the dealer's hidden cards
- **Extra Card** – Draw an additional card beyond normal limits
- **Lucky Card** – Increase your odds of drawing favorable cards

### Quests

Complete challenges to earn bonus chips and rewards:
- Win 3 consecutive hands
- Get a blackjack (21 with first two cards)
- Use a power-up successfully
- Win without hitting
- Reach specific bankroll milestones

---

## 📁 Project Structure
```
team-project-blackjack/
├── scripts/            # All GDScript source code (game logic, UI, systems)
├── scenes/             # Godot scene files (.tscn)
├── assets/             # Images, icons, sprites, card graphics
├── StartGameFiles/     # Fonts, music, backgrounds, and misc resources
│   └── resources/      # Audio files, additional assets
├── project.godot       # Main Godot project configuration
└── README.md           # This file
```

All folders follow Godot best practices for clear organization and maintainability.

---

## ⌨️ Controls

- **Mouse:** Primary control method for all gameplay and menu interactions
- **Keyboard:** 
  - Navigate menus with arrow keys
  - `F11` or `Alt+Enter` to toggle fullscreen
  - `Esc` to return to main menu

---

## ⚙️ Settings

Access the **Options** menu to customize your experience:

- 🎵 **Music Volume** – Adjust background music level
- 🔊 **Sound Effects Volume** – Control SFX loudness
- 🖥️ **Fullscreen Mode** – Toggle between windowed and fullscreen

---

## 🛠️ Development Notes

### Technology Stack
- **Engine:** Godot Engine 4.5
- **Language:** GDScript (all game logic, UI, and systems)
- **Rendering:** GL Compatibility mode supported
- **Version Control:** Git & GitHub

### Code Organization
- Modular design with separated scripts for game logic, UI, and card management
- Clear naming conventions for easy navigation
- Documented code with comments explaining key functions

### Future Enhancement Opportunities
- Multiplayer support
- Additional power-ups and quest types
- Statistics tracking and leaderboards
- Mobile platform support (iOS/Android)
- Cloud save synchronization

---

## 📜 License & Assets

### Asset Credits
- **Card Graphics:** "Playing Cards Pixelart Asset Pack"
- **Music & Fonts:** Located in `StartGameFiles/resources/` with individual licenses
- **Sound Effects:** Custom and royalty-free sources

### Project License
[Specify your license here, e.g., MIT, GPL, or proprietary]

**Note:** No Nintendo assets are used in this project. 🎮

---

## 👥 Credits

**Developed by the BlackJack+ Team:**
- **Ezra Lujan** – Project Management & Documentation
- **Rodrigo Macias** – Core Game Logic & Systems
- **Sebastian Marquez** – UI Integration & Functionality
- **Eric Vilchiz** – UI Design & Asset Management
- **Aldo Mata** – Sound Design & Audio

**Built entirely with [Godot Engine](https://godotengine.org/)**

---

## 🐛 Known Issues

- Minor animation sync issues on slower machines
- Occasional UI overlap when window is resized rapidly

---

## 📞 Support & Feedback

For questions, bug reports, or feature requests:
- Open an issue on [GitHub Issues](https://github.com/NMSU-CS-CS371/team-project-blackjack/issues)
- Contact the development team through the repository

---

## 🎓 Academic Context

This project was developed as part of CS 3710 (Software Development) at New Mexico State University.

**Course:** CS 3710  
**Institution:** New Mexico State University  
**Semester:** Fall 2025

---
