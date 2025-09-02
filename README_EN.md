# Sophon - HarmonyOS NEXT Application Development & Debugging Tool

[![License](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE Apache 2.0)
[![HarmonyOS](https://img.shields.io/badge/HarmonyOS-API_12+-green.svg)](HarmonyOS API 12+)

[中文](./README.md)  |  [English](./README_EN.md)

## 📖 Project Overview

Sophon is an in-app debugging tool developed by Huolala, specifically designed for HarmonyOS application development. By integrating this library, developers can quickly display a floating debugging window within the app, enabling real-time monitoring of app performance, user behavior, network requests, and other key information, significantly improving development and debugging efficiency.

## ✨ Core Features

![1](./docs/sophon_screenshot2.jpeg)
![2](./docs/sophon_screenshot1.jpeg)

### 🪐 Global Floating Window
- **Collapse/Expand Window**: One-click to collapse or expand the debugging window, allowing flexible display toggling.
- **Flexible Positioning**: Drag from the top to move, drag from the bottom to resize the window.

### 🔍 Application Information
- **Basic Info**: App package name, version, installation size, device details, etc.
- **Storage Analysis**: Statistics of app data size and cache usage.

### 🎯 User Behavior Tracking
- **Click Events**: Record click positions and target element information.
- **Page Navigation**: Track page transitions and route changes.
- **Scroll Behavior**: Monitor scroll events and offset.
- **Non-Intrusive**: Utilizes native ArkUI events without modifying business logic.

### 🌐 Network Request Monitoring
- **HTTP Interception**: Supports monitoring of Axios request and response.
- **Request Details**: Displays URL, method, parameters, and response content.
- **Mock Support**: Interception and mock responses (in development).

### 📊 System Event Listening
- **App Launch**: Monitor app launch events.
- **Crash Detection**: Capture app crashes in real time.
- **Performance Issues**: Detect main thread blocks and UI stutter.
- **Resource Monitoring**: Alerts for low memory and resource overuse.

### 📝 Log Management
- **Console Logs**: Intercepts console.log, error, debug, etc.
- **Real-Time Viewing**: View logs live within the app.
- **Log Categorization**: Organize logs by type and timestamp (in development).

### 📁 Sandbox File Browser
- **File System**: Display the full directory tree of the app’s private sandbox.
- **File Preview**: Supports preview of text, image, and other file types.

### 🛠️ External Menu Integration
- **Custom Menu Entries**: Developers can add external entries to integrate custom debugging tools or experimental switches into the menu.

## ⚠️ Production Risk Warning
- This tool is intended for development and testing only. **Do not integrate or enable in production environments**.
- If Sophon is accidentally released in production, it may result in serious risks such as sensitive data leakage and performance degradation.
- Be sure to remove the dependency or disable initialization before releasing to production to ensure safety.

## 📦 Quick Integration

### 1. Add Dependency

```bash
ohpm i @huolala/sophon
```

### 2. Enable Features
Enable early, such as in `EntryAbility.ets`:

```typescript
import Sophon from '@huolala/sophon'

export default class EntryAbility extends UIAbility {
  onWindowStageCreate(windowStage: window.WindowStage): void {
    // ...

    if (isDebugMode) { // Ensure you're in debug environment
      Sophon.hookHttp() // Hook Axios network library. Skip if not using Axios. Should be called as early as possible.
      Sophon.showFloatWindow(this.context) // Show the floating window. You can also call it later when needed.
    }
  })
}
}
```

### 3. Add Custom Menu (Optional)

```typescript
@Builder
function CustomMenuBuilder(content: string) {
  CustomMenuComponent({ text: content })   // content: optional initial content
}

// Custom menu content
@Component
struct CustomMenuComponent {
  @State text: string = ''
  build() {
    Text(this.text)
  }
}

// Add menu entry, UIContext is required
const cc = new ComponentContent(this.getUIContext(), wrapBuilder(CustomMenuBuilder), 'Custom Content')
Sophon.addMenu('Menu Entry Name', cc)

```

## 🤝 Contribution Guide

We welcome issues and pull requests!

### Development Environment
- Supports HarmonyOS API 12 and above

## 📄 License

This project is licensed under the [Apache 2.0](LICENSE) license.

## 👥 Author Information

**Contact**：haivo@foxmail.com

---