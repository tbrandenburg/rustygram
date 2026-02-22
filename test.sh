#!/bin/bash
# Test script for Rustygram MCP server

echo "Testing Rustygram MCP server..."

# Initialize the MCP connection
echo '{"jsonrpc": "2.0", "id": 1, "method": "initialize", "params": {"protocolVersion": "2024-11-05", "capabilities": {}}}' | \
timeout 5 ./target/release/rustygram

echo ""
echo "To use with MCP client:"
echo "1. Build: cargo build --release"
echo "2. Configure .rustygram/config.json with your bot token and chat ID"
echo "3. Run the server and send JSON-RPC messages via stdin"
echo ""
echo "Example tool call:"
echo '{"jsonrpc": "2.0", "id": 2, "method": "tools/call", "params": {"name": "send_message", "arguments": {"msg": "Hello from rustygram!"}}}'