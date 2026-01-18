# DISCIPLINE-FIRST MOBILE APP

## Architecture & System Design Document

---

## 1. PRODUCT OVERVIEW

### Purpose

A cross-platform mobile app that helps users control screen time and build spiritual discipline by enforcing Bible reading and prayer before allowing device usage.

### Core Principles

* Discipline before distraction
* User-controlled strictness
* Offline-first
* Minimal UI
* No dopamine-based gamification
* Respect platform limitations

---

## 2. TARGET PLATFORMS

### Platforms

* Android (Full control)
* iOS (Restricted but supported)

### Framework

* Flutter (single codebase)

### State Management

* Riverpod

---

## 3. KEY FEATURES

### Mandatory

* Screen time tracking
* Rule-based app restriction
* Bible reading timer
* Prayer timer
* Focus mode
* Cooldown system
* Offline support

### Optional

* Cloud sync
* User login
* Gamification
* Analytics dashboard

---

## 4. SYSTEM ARCHITECTURE

### High-Level Architecture

```
UI Layer
↓
State Management (Riverpod)
↓
Rules Engine
↓
Focus Controller
↓
Platform Services
↓
Local Storage / Cloud Sync
```

---

## 5. CORE MODULES

---

### 5.1 Auth & User Profile

#### Responsibilities

* Guest mode
* Optional sign-in
* Sync preferences
* Store discipline settings

#### Data

```
User {
  id
  isGuest
  strictModeEnabled
  cooldownActive
  preferences
}
```

---

### 5.2 Screen Time Monitor

#### Android

* UsageStatsManager
* Accessibility Service

#### iOS

* Screen Time API
* DeviceActivity
* FamilyControls

#### Tracks

* App usage time
* Total screen time
* Foreground activity

---

### 5.3 Rules Engine (Core Logic)

#### Purpose

Evaluates user behavior and decides enforcement actions.

#### Rule Structure

```
Rule {
  trigger
  condition
  action
}
```

#### Example

```
Trigger: SCREEN_TIME_EXCEEDED
Condition: bible_minutes < 15
Action: LOCK_APPS
```

#### Triggers

* App opened
* Screen unlocked
* Time threshold reached
* Session completed

#### Actions

* Lock apps
* Start focus session
* Start cooldown
* Show reminder

---

### 5.4 Focus & Lock System

#### Android

* Accessibility overlay
* Blocks app switching
* Prevents exit
* Disables notifications

#### iOS

* Screen Time restrictions
* Downtime enforcement
* User-approved app limits

#### Behavior

* Always allow emergency calls
* Always allow exit with cooldown
* No permanent lockouts

---

### 5.5 Bible & Prayer Module

#### Bible

* Built-in Bible (KJV – public domain)
* Offline storage
* Chapter-based navigation

#### Prayer

* Timer-based
* Silent focus mode
* Optional prompts

#### Completion Rules

* Timer must finish
* App must remain in foreground
* No skipping allowed

---

### 5.6 Cooldown System

Used when:

* Strict mode is disabled
* User attempts bypass
* App is force-closed

#### Rules

* Cooldown duration configurable
* Cannot be skipped
* No access to restricted apps
* Prevents re-enabling strict mode

---

### 5.7 Gamification System

#### Metrics

* Daily streak
* Weekly consistency
* Focus time
* Completion rate

#### Rewards

* Visual progress
* Milestones
* Stats summaries

No:

* Points
* Leaderboards
* Addictive mechanics

---

## 6. DATA STORAGE

### Local (Offline First)

* Hive or Isar

### Cloud (Optional)

* Firebase or Supabase

### Data Models

```
UserSettings
- strictMode
- dailyLimits
- cooldownEnabled

Session
- type (bible | prayer)
- duration
- completed
- timestamp

UsageLog
- appName
- duration
- date

Rule
- trigger
- condition
- action

Stats
- streak
- focusMinutes
```

---

## 7. APP FLOW

### App Launch

1. Load rules
2. Check screen usage
3. Evaluate restrictions
4. Apply lock if needed

---

### Focus Session

1. Lock distractions
2. Start timer
3. Monitor activity
4. Mark completion
5. Unlock access

---

### Overuse Scenario

1. Screen time exceeded
2. Lock apps
3. Require Bible or prayer
4. Apply cooldown if bypassed

---

## 8. OFFLINE BEHAVIOR

* All rules run locally
* No internet required
* Bible stored offline
* Sync only when online

---

## 9. SECURITY & ANTI-BYPASS

* Accessibility lock
* Detect force close
* Prevent quick toggles
* Cooldown on abuse
* Optional PIN for settings

---

## 10. DEVELOPMENT PHASES

### Phase 1 – MVP

* Flutter app
* Rule engine
* Bible + prayer
* Android enforcement

### Phase 2 – Control

* iOS Screen Time
* App blocking
* Cooldown system

### Phase 3 – Growth

* Cloud sync
* Gamification
* Analytics
* UI polish

---

## 11. DESIGN PRINCIPLES

* Calm UI
* No distractions
* Neutral colors
* Clear feedback
* No guilt language

---

## 12. FUTURE EXTENSIONS

* Custom routines
* Accountability partner
* Exportable reports
* Family mode
* AI habit insights

---

## 13. NON-GOALS

* No social feed
* No ads
* No dopamine loops
* No content manipulation


always commit your code as you go and push to github
---

## END OF SPEC
