[English](README-EN.md) | [简体中文](README.md)

# Network Foundation: Physical Layer Simulator

An interactive simulator for teaching and demonstrating the physical and basic data-link layers. Drag devices from the library onto the canvas, connect them, and send data between two PCs to visualize hop-by-hop transmission with animated highlights. This helps learners grasp key concepts of the physical layer and foundational Layer 2 behavior.

## Features
- Device library with drag-and-drop
  - Includes PC, Hub, Switch, Repeater, Modem, Router
  - Search/filter to quickly locate devices
- Connect and move
  - Select a device, tap the "Connect" FAB in the bottom-right, then tap the target device to create a link
  - The first available port is assigned automatically; once a device reaches its port limit, new links are blocked
  - Freely drag devices around the canvas
- Visualization and animations
  - Cables are drawn in real-time with short labels (ETH/UTP/STP/FIBER/COAX)
  - When sending data, related devices and cables are highlighted to show hop-by-hop forwarding
- Packet simulation
  - Use "Send Data" to initiate transmission between two PCs
  - Simplified broadcast/adjacent-forwarding logic: prefer direct links; otherwise take the first available neighbor link
- Network stats and management
  - Clear the entire topology with one click
  - View device count, cable count, device type distribution, and active packet count
- Tabs
  - Topology: main workspace for building and simulation
  - Knowledge Base: basic concepts and device explanations
  - Challenges: exercises by difficulty with hints

## Getting Started
- Prerequisites
  - Dart SDK >= 3.8.1 (recommended: latest stable Flutter SDK)
- Install dependencies
  - `flutter pub get`
- Run (choose one)
  - `flutter run -d chrome`
  - `flutter run -d macos` / `windows` / `linux`
  - `flutter run -d android` / `ios`
- Build (examples)
  - Web: `flutter build web`
  - Android: `flutter build apk`
  - iOS/macOS/Windows/Linux: use `flutter build <platform>` for the corresponding target

## Usage
1. The app opens on the "Topology" tab by default.
2. Search the device library on the left or drag devices directly onto the canvas.
3. Select a device, tap the "Connect" FAB, then tap a target device to complete the link.
4. Drag devices on the canvas to reposition; tap to select; long-press to open the "Properties/Delete" menu.
5. Tap "Send Data" (FAB), pick a source PC, a target PC, and input the payload to start visualization.
6. App bar actions (top-right):
   - Toggle the visibility of the device library panel
   - Clear the network (irreversible)
   - Show network statistics
7. Switch to the "Knowledge Base" and "Challenges" tabs to learn concepts and practice.

## Devices and wiring rules (defaults)
- Ports per device (max connections)
  - PC: 1
  - Hub: 4 (half-duplex, shared collision domain)
  - Switch: 8 (full-duplex, per-port collision domain)
  - Repeater: 2 (signal amplification/regeneration)
  - Modem: 2 (digital/analog conversion)
  - Router: 4 (inter-network forwarding)
- Wiring
  - Uses Ethernet cable (ETH) by default; cables and devices highlight during transmission
  - The system auto-assigns the first free port; links are blocked when a device runs out of ports

## Packet simulation logic (simplified)
- Initiated only between PC and PC
- Updates every 500 ms with the following policy:
  - If a direct link exists, deliver directly
  - Otherwise pick the first available neighbor link (flooding-like demo)
- Ends when delivered or no route is found; devices and cables are animated/highlighted during the process

## Project structure (core)
- `lib/main.dart` App entry, theme
- `lib/controllers/network_topology_controller.dart` Topology state, wiring, packet simulation, stats
- `lib/models/` Data models
  - `device_library.dart` Device library and descriptions
  - `network_device.dart` Entities for devices, cables, packets
  - `challenge.dart` Challenges and difficulty levels
- `lib/views/` Screens
  - `main_screen.dart` Tabs, app actions, layout
  - `network_canvas.dart` Canvas UI: drag, connect, and send data
  - `device_library_panel.dart` Device library with search
  - `knowledge_base_screen.dart` Knowledge base
  - `challenges_screen.dart` Challenges
- `lib/widgets/` Components
  - `device_widget.dart` Device nodes with interactions and animations
  - `cable_painter.dart` Cable drawing and transmission effects
  - `data_packet_widget.dart` Packet animation

## Tech stack (selected)
- Flutter (Material 3)
- provider (state management)
- font_awesome_flutter (icons)

## Notes
- This project is for educational demonstration. It does not implement full protocol behavior (e.g., complete MAC learning/forwarding tables, collision detection, routing algorithms).
- Feel free to extend it with richer protocol behavior, performance metrics, and visualizations.

## Contributing
Contributions via Issues/PRs are welcome:
- Bug fixes and UX improvements
- Enrich the knowledge base and challenge library
- Enhance packet forwarding logic (e.g., MAC learning, routing selection)

If you want to propose new features or encountered issues, please open an Issue first.
