#!/bin/bash
set -e

# Rustygram Installation Script
echo "🦀 Installing Rustygram - Ultra-compact Telegram MCP Server"
echo ""

# Check if running as root for system installation
if [ "$EUID" -eq 0 ]; then
    PREFIX="/usr/local"
    echo "📁 Installing system-wide to $PREFIX/bin"
else
    PREFIX="$HOME/.local"
    echo "📁 Installing user-only to $PREFIX/bin"
    echo "   Add $PREFIX/bin to your PATH if not already done"
fi

# Create bin directory if it doesn't exist
mkdir -p "$PREFIX/bin"

# Build and install
echo "🔨 Building release binary..."
cargo build --release

echo "📦 Installing binary..."
install -m 755 target/release/rustygram "$PREFIX/bin/rustygram"

echo ""
echo "✅ Rustygram installed successfully!"
echo ""
echo "📝 Next steps:"
echo "1. Create config file:"
echo "   mkdir -p ~/.rustygram"
echo "   echo '{\"bot_token\": \"YOUR_TOKEN\", \"chat_id\": \"YOUR_CHAT_ID\"}' > ~/.rustygram/config.json"
echo ""
echo "2. Test installation:"
echo "   echo '{\"jsonrpc\": \"2.0\", \"id\": 1, \"method\": \"tools/list\"}' | rustygram"
echo ""
echo "3. Get your bot token from @BotFather on Telegram"
echo "4. Get your chat ID from https://api.telegram.org/bot<TOKEN>/getUpdates"
echo ""
echo "🚀 Ready to use rustygram in your MCP workflows!"