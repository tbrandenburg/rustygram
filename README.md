# rustygram

**Ultra-compact 110-line Rust Telegram MCP Server** - sends HTML messages with auto-pagination for AI agent workflows.

## Features

- ✅ **Ultra Compact**: Just 110 lines of pure Rust code
- ✅ **MCP Protocol**: JSON-RPC over stdio, MCP 2024-11-05 compliant  
- ✅ **Config Files**: `.rustygram/config.json` → `~/.rustygram/config.json` fallback
- ✅ **HTML Support**: Send HTML-formatted messages to Telegram
- ✅ **Auto Pagination**: Long messages (>4000 chars) split automatically
- ✅ **Zero Dependencies**: No external MCP library, just tokio + serde + anyhow
- ✅ **Human Readable**: Clean, functional code without macros or complex abstractions

## Quick Install

### Option 1: One-Line Install (Recommended)
```bash
# User installation (~/.local/bin)
./install.sh

# System installation (/usr/local/bin) 
sudo ./install.sh
```

### Option 2: Makefile
```bash
make help          # Show all targets
make config        # Create example config
make build         # Build release binary
sudo make install  # Install to /usr/local/bin
make test-mcp      # Test MCP protocol
```

### Option 3: Manual
```bash
cargo build --release
./target/release/rustygram
```

## Setup

**1. Create Telegram Bot:** Message @BotFather → `/newbot` → save token  
**2. Get Chat ID:** Send message to bot → visit `https://api.telegram.org/bot<TOKEN>/getUpdates`  
**3. Configure:**

```bash
# Quick config setup
make config
# Edit .rustygram/config.json with your real values

# Or manual:
mkdir -p ~/.rustygram
echo '{"bot_token": "1234567890:ABC...", "chat_id": "123456789"}' > ~/.rustygram/config.json
```

## Usage

**MCP Protocol:**
```json
{"jsonrpc": "2.0", "id": 1, "method": "tools/list"}
{"jsonrpc": "2.0", "id": 2, "method": "tools/call", "params": {"name": "send_message", "arguments": {"msg": "<b>Hello!</b>"}}}
```

**Tool:** `send_message(msg)` - HTML message with auto-pagination

**Development:**
```bash
make dev           # Build and run for testing  
make test-mcp      # Test MCP protocol
make lint          # Run clippy linter
make fmt           # Format code
```

**Production:** Replace mock `eprintln!` in `send_message()` with HTTPS POST to `https://api.telegram.org/bot{token}/sendMessage`

## Why This Approach?

- **Simplicity**: Direct JSON-RPC parsing beats complex macro-heavy MCP libraries
- **Reliability**: No dependency on rapidly changing external MCP crates  
- **Readability**: 110 lines anyone can understand and modify
- **Performance**: Minimal overhead, fast compilation
