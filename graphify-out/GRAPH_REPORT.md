# Graph Report - .  (2026-06-19)

## Corpus Check
- Corpus is ~23,285 words - fits in a single context window. You may not need a graph.

## Summary
- 557 nodes · 750 edges · 40 communities (35 shown, 5 thin omitted)
- Extraction: 92% EXTRACTED · 8% INFERRED · 0% AMBIGUOUS · INFERRED: 61 edges (avg confidence: 0.91)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- [[_COMMUNITY_Dart Core & Async Primitives|Dart Core & Async Primitives]]
- [[_COMMUNITY_iOSmacOS Plugin Registration|iOS/macOS Plugin Registration]]
- [[_COMMUNITY_Windows C++ Plugin Registry|Windows C++ Plugin Registry]]
- [[_COMMUNITY_Timer Provider & State|Timer Provider & State]]
- [[_COMMUNITY_Session Record Model|Session Record Model]]
- [[_COMMUNITY_App Constants & Theming|App Constants & Theming]]
- [[_COMMUNITY_SwiftJava Flutter Bridge|Swift/Java Flutter Bridge]]
- [[_COMMUNITY_Linux GTK Plugin Layer|Linux GTK Plugin Layer]]
- [[_COMMUNITY_Flutter Cross-Platform Build|Flutter Cross-Platform Build]]
- [[_COMMUNITY_Navigation & UI Screens|Navigation & UI Screens]]
- [[_COMMUNITY_Local Storage Service|Local Storage Service]]
- [[_COMMUNITY_Audio Service|Audio Service]]
- [[_COMMUNITY_App Entry Point|App Entry Point]]
- [[_COMMUNITY_Settings UI Screen|Settings UI Screen]]
- [[_COMMUNITY_iOS App Icon Set|iOS App Icon Set]]
- [[_COMMUNITY_Root Widget Tree|Root Widget Tree]]
- [[_COMMUNITY_History Provider|History Provider]]
- [[_COMMUNITY_Windows Win32 Entry|Windows Win32 Entry]]
- [[_COMMUNITY_Web PWA Manifest|Web PWA Manifest]]
- [[_COMMUNITY_macOS App Icons|macOS App Icons]]
- [[_COMMUNITY_Windows Flutter Window|Windows Flutter Window]]
- [[_COMMUNITY_App Settings Model|App Settings Model]]
- [[_COMMUNITY_Android Launcher Icons|Android Launcher Icons]]
- [[_COMMUNITY_Core App Widgets|Core App Widgets]]
- [[_COMMUNITY_PWA Web Icons|PWA Web Icons]]
- [[_COMMUNITY_Android Plugin Registrant|Android Plugin Registrant]]
- [[_COMMUNITY_Widget Tests|Widget Tests]]
- [[_COMMUNITY_Windows Window Class|Windows Window Class]]
- [[_COMMUNITY_iOS Plugin Registrant|iOS Plugin Registrant]]
- [[_COMMUNITY_Multi-Platform Build System|Multi-Platform Build System]]
- [[_COMMUNITY_iOS Launch Image README|iOS Launch Image README]]

## God Nodes (most connected - your core abstractions)
1. `App Icon 1024x1024 @1x` - 16 edges
2. `SettingsProvider` - 15 edges
3. `Flutter Logo Brand Identity` - 15 edges
4. `iOS App Icon Set` - 15 edges
5. `HistoryProvider` - 11 edges
6. `Create()` - 10 edges
7. `MessageHandler()` - 10 edges
8. `TimerDisplayService` - 9 edges
9. `TimerProvider` - 9 edges
10. `WndProc()` - 9 edges

## Surprising Connections (you probably didn't know these)
- `Linux Top-Level CMakeLists.txt` --semantically_similar_to--> `Windows Top-Level CMakeLists.txt`  [INFERRED] [semantically similar]
  linux/CMakeLists.txt → windows/CMakeLists.txt
- `Linux Flutter CMakeLists.txt` --semantically_similar_to--> `Windows Flutter CMakeLists.txt`  [INFERRED] [semantically similar]
  linux/flutter/CMakeLists.txt → windows/flutter/CMakeLists.txt
- `Linux Runner CMakeLists.txt` --semantically_similar_to--> `Windows Runner CMakeLists.txt`  [INFERRED] [semantically similar]
  linux/runner/CMakeLists.txt → windows/runner/CMakeLists.txt
- `macOS App Icon 1024px (Flutter Logo)` --semantically_similar_to--> `iOS Launch Image (1x)`  [INFERRED] [semantically similar]
  macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_1024.png → ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage.png
- `TimerDisplayService` --inherits--> `_service`  [EXTRACTED]
  android/app/src/main/kotlin/com/example/pomodoro_timer/TimerDisplayService.kt → lib/services/background_timer_service.dart

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Flutter Multi-Platform CMake Build System** — linux_cmakelists, linux_flutter_cmakelists, linux_runner_cmakelists, windows_cmakelists, windows_flutter_cmakelists, windows_runner_cmakelists, concept_flutter_assemble [EXTRACTED 0.95]
- **Background Timer with Notifications and Wakelock Pattern** — dep_flutter_background_service, dep_flutter_local_notifications, dep_wakelock_plus, dep_audioplayers [INFERRED 0.85]
- **Flutter Dart Static Analysis and Lint Pipeline** — pomodoro_timer_analysis_options, dep_flutter_lints, pomodoro_timer_pubspec [EXTRACTED 0.95]

## Communities (40 total, 5 thin omitted)

### Community 0 - "Dart Core & Async Primitives"
Cohesion: 0.04
Nodes (46): @pragma, ../constants.dart, dart:async, dart:ui, Future, package:flutter_background_service/flutter_background_service.dart, package:flutter_local_notifications/flutter_local_notifications.dart, package:flutter/services.dart (+38 more)

### Community 1 - "iOS/macOS Plugin Registration"
Cohesion: 0.05
Nodes (30): Any, audioplayers_darwin, Cocoa, Flutter, RegisterGeneratedPlugins(), flutter_local_notifications, FlutterAppDelegate, FlutterImplicitEngineBridge (+22 more)

### Community 2 - "Windows C++ Plugin Registry"
Cohesion: 0.09
Nodes (34): RegisterPlugins(), PluginRegistry, Point, RECT, OnCreate(), Create(), Destroy(), EnableFullDpiSupportIfAvailable() (+26 more)

### Community 3 - "Timer Provider & State"
Cohesion: 0.05
Nodes (37): bool get, double get, package:flutter/widgets.dart, package:wakelock_plus/wakelock_plus.dart, _applyWakelock, _bgCompleteSub, _bgTickSub, _completedPomodoros (+29 more)

### Community 4 - "Session Record Model"
Cohesion: 0.06
Nodes (32): dart:convert, DateTime?, Duration get, TimerMode, Map, autoStart, copyWith, dailyGoal (+24 more)

### Community 5 - "App Constants & Theming"
Cohesion: 0.06
Nodes (30): AppThemePreset, colorFor, kDefaultDailyGoal, kDefaultDurations, kModeEmoji, kModeLabels, kNotifBgServiceId, kNotifChannelBgHidden (+22 more)

### Community 6 - "Swift/Java Flutter Bridge"
Cohesion: 0.10
Nodes (16): FlutterEngine, Int, String, Int, SharedPreferences, Bitmap, Float, FlutterActivity (+8 more)

### Community 7 - "Linux GTK Plugin Layer"
Cohesion: 0.11
Nodes (22): FlPluginRegistry, fl_register_plugins(), FlView, GApplication, gboolean, gchar, GObject, GtkApplication (+14 more)

### Community 8 - "Flutter Cross-Platform Build"
Cohesion: 0.13
Nodes (24): flutter_assemble Build Target, Flutter Linux GTK Shared Library (libflutter_linux_gtk.so), Flutter Windows DLL (flutter_windows.dll), Flutter C++ Wrapper App Library, Flutter C++ Wrapper Plugin Library, GTK+ 3.0 System Dependency, Pomodoro Timer Flutter Application, audioplayers Flutter Package (+16 more)

### Community 9 - "Navigation & UI Screens"
Cohesion: 0.10
Nodes (20): Animation, AnimationController, history_screen.dart, IconData, color, completed, count, createState (+12 more)

### Community 10 - "Local Storage Service"
Cohesion: 0.10
Nodes (20): package:shared_preferences/shared_preferences.dart, clearBgTimerState, clearHistory, getBgEndTime, getBgMode, getBgRunning, getBgTask, init (+12 more)

### Community 11 - "Audio Service"
Cohesion: 0.11
Nodes (18): AudioPlayer, dart:math, dart:typed_data, package:audioplayers/audioplayers.dart, _alert, AudioService, _bell, _chime (+10 more)

### Community 12 - "App Entry Point"
Cohesion: 0.12
Nodes (17): main, ../models/session_record.dart, package:flutter/material.dart, package:provider/provider.dart, ../providers/history_provider.dart, ../providers/settings_provider.dart, ../providers/timer_provider.dart, _buildDaySection (+9 more)

### Community 13 - "Settings UI Screen"
Cohesion: 0.11
Nodes (17): build, _card, createState, _divider, _draft, _durationTile, _fmtMins, initState (+9 more)

### Community 14 - "iOS App Icon Set"
Cohesion: 0.32
Nodes (17): App Icon 1024x1024 @1x, App Icon 20x20 @1x, App Icon 20x20 @2x, App Icon 20x20 @3x, App Icon 29x29 @1x, App Icon 29x29 @2x, App Icon 29x29 @3x, App Icon 40x40 @1x (+9 more)

### Community 15 - "Root Widget Tree"
Cohesion: 0.19
Nodes (17): ChangeNotifier, build, MaterialPageRoute, HistoryProvider, SettingsProvider, TimerProvider, build, build (+9 more)

### Community 16 - "History Provider"
Cohesion: 0.13
Nodes (14): int get, List, addSession, clearAll, _dailyCount, _dailyDate, _records, _streakBest (+6 more)

### Community 17 - "Windows Win32 Entry"
Cohesion: 0.23
Nodes (9): _In_, _In_opt_, wWinMain(), CreateAndAttachConsole(), GetCommandLineArguments(), Utf8FromUtf16(), vector, string (+1 more)

### Community 18 - "Web PWA Manifest"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 19 - "macOS App Icons"
Cohesion: 0.33
Nodes (10): macOS App Icon 1024px (Flutter Logo), macOS App Icon 128px (Flutter Logo), macOS App Icon 16px (Flutter Logo), macOS App Icon 256px (Flutter Logo), macOS App Icon 32px (Flutter Logo), macOS App Icon 512px (Flutter Logo), macOS App Icon 64px (Flutter Logo), iOS Launch Image (1x) (+2 more)

### Community 20 - "Windows Flutter Window"
Cohesion: 0.22
Nodes (8): DartProject, MessageHandler(), HWND, LPARAM, LRESULT, FlutterWindow(), UINT, WPARAM

### Community 21 - "App Settings Model"
Cohesion: 0.25
Nodes (7): AppSettings get, AppSettings, ../models/app_settings.dart, package:flutter/foundation.dart, _settings, update, ../services/storage_service.dart

### Community 22 - "Android Launcher Icons"
Cohesion: 1.00
Nodes (7): Flutter Logo Icon, App Launcher Icon (hdpi), App Launcher Icon (mdpi), App Launcher Icon (xhdpi), App Launcher Icon (xxhdpi), App Launcher Icon (xxxhdpi), Pomodoro Timer Android App

### Community 23 - "Core App Widgets"
Cohesion: 0.33
Nodes (6): PomodoroApp, HistoryScreen, _CircleBtn, _DailyGoalBar, _SessionDots, StatelessWidget

### Community 24 - "PWA Web Icons"
Cohesion: 1.00
Nodes (5): PWA Icon 192x192, PWA Icon 512x512, PWA Maskable Icon 192x192, PWA Maskable Icon 512x512, Pomodoro Timer Favicon

### Community 26 - "Widget Tests"
Cohesion: 0.50
Nodes (3): package:flutter_test/flutter_test.dart, package:pomodoro_timer/constants.dart, main

## Knowledge Gaps
- **268 isolated node(s):** `FlutterEngine`, `String`, `Float`, `Bitmap`, `SharedPreferences` (+263 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **5 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `_service` connect `Swift/Java Flutter Bridge` to `Dart Core & Async Primitives`?**
  _High betweenness centrality (0.056) - this node is a cross-community bridge._
- **Are the 15 inferred relationships involving `App Icon 1024x1024 @1x` (e.g. with `Flutter Logo Brand Identity` and `App Icon 20x20 @1x`) actually correct?**
  _`App Icon 1024x1024 @1x` has 15 INFERRED edges - model-reasoned connections that need verification._
- **Are the 15 inferred relationships involving `Flutter Logo Brand Identity` (e.g. with `App Icon 1024x1024 @1x` and `App Icon 20x20 @1x`) actually correct?**
  _`Flutter Logo Brand Identity` has 15 INFERRED edges - model-reasoned connections that need verification._
- **What connects `FlutterEngine`, `String`, `Float` to the rest of the system?**
  _268 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Dart Core & Async Primitives` be split into smaller, more focused modules?**
  _Cohesion score 0.04421768707482993 - nodes in this community are weakly interconnected._
- **Should `iOS/macOS Plugin Registration` be split into smaller, more focused modules?**
  _Cohesion score 0.05496828752642706 - nodes in this community are weakly interconnected._
- **Should `Windows C++ Plugin Registry` be split into smaller, more focused modules?**
  _Cohesion score 0.08658536585365853 - nodes in this community are weakly interconnected._