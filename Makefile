PREFIX ?= /usr/local
BINDIR = $(PREFIX)/bin
TARGET_DIR = target/release
BINARY_NAME = rustygram

# Default target
all: build

# Build the project in release mode
build:
	cargo build --release

# Install to system directory
install: build
	install -d $(BINDIR)
	install -m 755 $(TARGET_DIR)/$(BINARY_NAME) $(BINDIR)/$(BINARY_NAME)
	@echo "✅ Installed $(BINARY_NAME) to $(BINDIR)/$(BINARY_NAME)"

# Uninstall from system directory
uninstall:
	rm -f $(BINDIR)/$(BINARY_NAME)
	@echo "🗑️  Removed $(BINARY_NAME) from $(BINDIR)"

# Clean build artifacts
clean:
	cargo clean
	@echo "🧹 Cleaned build artifacts"

# Run tests
test:
	cargo test

# Check code without building
check:
	cargo check

# Format code
fmt:
	cargo fmt

# Run clippy linter
lint:
	cargo clippy -- -D warnings

# Development: build and run with sample config
dev: build
	@echo "🚀 Running rustygram (Ctrl+C to stop)..."
	@echo "Test with: echo '{\"jsonrpc\": \"2.0\", \"id\": 1, \"method\": \"tools/list\"}' | ./$(TARGET_DIR)/$(BINARY_NAME)"
	./$(TARGET_DIR)/$(BINARY_NAME)

# Quick test of MCP protocol
test-mcp: build
	@echo "📡 Testing MCP protocol..."
	@echo '{"jsonrpc": "2.0", "id": 1, "method": "tools/list"}' | timeout 5 ./$(TARGET_DIR)/$(BINARY_NAME) | jq .
	@echo ""
	@echo '{"jsonrpc": "2.0", "id": 2, "method": "tools/call", "params": {"name": "send_message", "arguments": {"msg": "<b>Test</b> message from Makefile!"}}}' | timeout 5 ./$(TARGET_DIR)/$(BINARY_NAME) | jq .

# Create example config if it doesn't exist
config:
	@if [ ! -f .rustygram/config.json ]; then \
		mkdir -p .rustygram; \
		echo '{\n  "bot_token": "YOUR_BOT_TOKEN_HERE",\n  "chat_id": "YOUR_CHAT_ID_HERE"\n}' > .rustygram/config.json; \
		echo "📝 Created example config at .rustygram/config.json"; \
		echo "   Edit this file with your actual bot token and chat ID"; \
	else \
		echo "⚠️  Config already exists at .rustygram/config.json"; \
	fi

# Show help
help:
	@echo "🦀 Rustygram - Ultra-compact Telegram MCP Server"
	@echo ""
	@echo "Usage: make [target]"
	@echo ""
	@echo "Targets:"
	@echo "  build      Build release binary"
	@echo "  install    Install to $(BINDIR) (requires sudo)"
	@echo "  uninstall  Remove from $(BINDIR) (requires sudo)"
	@echo "  clean      Clean build artifacts"
	@echo "  test       Run tests"
	@echo "  check      Check code without building"
	@echo "  fmt        Format code"
	@echo "  lint       Run clippy linter"
	@echo "  dev        Build and run for development"
	@echo "  test-mcp   Test MCP protocol (requires jq)"
	@echo "  config     Create example config file"
	@echo "  help       Show this help"
	@echo ""
	@echo "Examples:"
	@echo "  make build"
	@echo "  sudo make install"
	@echo "  make config"
	@echo "  make test-mcp"

.PHONY: all build install uninstall clean test check fmt lint dev test-mcp config help