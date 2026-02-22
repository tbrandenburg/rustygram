# Rustygram - Installation & Usage Summary

## 🚀 Quick Start Options

### 1. One-Line Install (Easiest)
```bash
./install.sh               # Install to ~/.local/bin
sudo ./install.sh          # Install to /usr/local/bin (system-wide)
```

### 2. Makefile (Most Features)
```bash
make help                  # Show all available targets
make config               # Create example config file
make build                # Build release binary
make test-mcp            # Test MCP protocol
sudo make install        # Install to /usr/local/bin
```

### 3. Manual Build
```bash
cargo build --release
./target/release/rustygram
```

## 📝 Configuration

Create config file (automatic with `make config`):
```bash
mkdir -p ~/.rustygram
echo '{
  "bot_token": "1234567890:YOUR_BOT_TOKEN_HERE",
  "chat_id": "YOUR_CHAT_ID_HERE"  
}' > ~/.rustygram/config.json
```

## 🧪 Testing

```bash
# Test tools list
echo '{"jsonrpc": "2.0", "id": 1, "method": "tools/list"}' | rustygram

# Test send message  
echo '{"jsonrpc": "2.0", "id": 2, "method": "tools/call", "params": {"name": "send_message", "arguments": {"msg": "<b>Hello!</b>"}}}' | rustygram

# Automated tests (requires jq)
make test-mcp
```

## 🔧 Development

```bash
make dev                  # Build and run
make check               # Check code without building
make lint                # Run clippy linter  
make fmt                 # Format code
make clean               # Clean build artifacts
```

## 📦 Complete Makefile Targets

| Target | Description |
|--------|-------------|
| `build` | Build release binary |
| `install` | Install to `/usr/local/bin` (requires sudo) |  
| `uninstall` | Remove from `/usr/local/bin` (requires sudo) |
| `clean` | Clean build artifacts |
| `test` | Run tests |
| `check` | Check code without building |
| `fmt` | Format code |
| `lint` | Run clippy linter |
| `dev` | Build and run for development |
| `test-mcp` | Test MCP protocol (requires jq) |
| `config` | Create example config file |
| `help` | Show help |

## 🎯 What You Get

- ✅ **110-line ultra-compact Rust MCP server**
- ✅ **Complete Makefile with all essential targets**  
- ✅ **One-line install script**
- ✅ **System and user installation support**
- ✅ **Automated testing and development tools**
- ✅ **Clean uninstall functionality**
- ✅ **Zero external MCP library dependencies**