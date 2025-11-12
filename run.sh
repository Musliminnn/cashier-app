#!/bin/bash

echo "🚀 Starting Cashier App..."
echo ""

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter is not installed or not in PATH"
    echo ""
    echo "Please install Flutter:"
    echo "  https://docs.flutter.dev/get-started/install"
    echo ""
    echo "Or add Flutter to PATH:"
    echo "  export PATH=\"\$PATH:\$HOME/flutter/bin\""
    exit 1
fi

echo "✅ Flutter found: $(flutter --version | head -n 1)"
echo ""

# Check if dependencies are installed
if [ ! -d ".dart_tool" ]; then
    echo "📦 Installing dependencies..."
    flutter pub get
    echo ""
fi

# Check for connected devices
echo "📱 Checking for devices..."
flutter devices
echo ""

# Check if emulator is running
DEVICE_COUNT=$(flutter devices | grep -c "•")
if [ "$DEVICE_COUNT" -lt 2 ]; then
    echo "⚠️  No device detected!"
    echo ""
    echo "Please start an emulator:"
    echo "  1. Open Android Studio"
    echo "  2. Open Device Manager"
    echo "  3. Start your emulator"
    echo ""
    echo "Then run this script again."
    exit 1
fi

echo "✅ Device detected!"
echo ""
echo "🎯 Running app..."
flutter run

