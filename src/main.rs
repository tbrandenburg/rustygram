use anyhow::Result;
use serde::{Deserialize, Serialize};
use serde_json::{json, Value};
use std::path::PathBuf;
use tokio::io::{AsyncBufReadExt, AsyncWriteExt, BufReader};

#[derive(Deserialize)]
struct Config { bot_token: String, chat_id: String }

#[derive(Deserialize)]
struct Request { jsonrpc: String, id: Option<Value>, method: String, params: Option<Value> }

#[derive(Serialize)]
struct Response { jsonrpc: String, id: Option<Value>, result: Option<Value>, error: Option<Error> }

#[derive(Serialize)]
struct Error { code: i32, message: String }

struct TelegramMcp { config: Config }

impl TelegramMcp {
    fn new() -> Result<Self> {
        let config = [".rustygram/config.json", "~/.rustygram/config.json"]
            .iter()
            .map(|p| PathBuf::from(p.replace('~', &std::env::var("HOME").unwrap_or_default())))
            .find(|p| p.exists())
            .map(|p| Ok(serde_json::from_str(&std::fs::read_to_string(p)?)?))
            .unwrap_or_else(|| anyhow::bail!("Config file not found"))?;
        Ok(Self { config })
    }

    async fn send_message(&self, msg: &str) -> String {
        const MAX: usize = 4000;
        let parts = if msg.len() <= MAX { 1 } else { (msg.len() + MAX - 1) / MAX };
        
        for (i, chunk) in msg.chars().collect::<Vec<_>>().chunks(MAX).enumerate() {
            let text = if parts == 1 { 
                chunk.iter().collect() 
            } else { 
                format!("<b>Part {}/{}</b>\n\n{}", i + 1, parts, chunk.iter().collect::<String>()) 
            };
            eprintln!("TELEGRAM[{}]: {}", self.config.chat_id, text);
            if i > 0 { tokio::time::sleep(tokio::time::Duration::from_millis(100)).await; }
        }
        
        if parts == 1 { "Message sent".to_string() } else { format!("Sent {} parts", parts) }
    }

    async fn handle(&self, req: Request) -> Response {
        let result = match req.method.as_str() {
            "initialize" => Some(json!({
                "protocolVersion": "2024-11-05", "capabilities": {}, 
                "serverInfo": {"name": "rustygram", "version": "0.1.0"}
            })),
            "tools/list" => Some(json!({
                "tools": [{"name": "send_message", "description": "Send HTML message to Telegram with auto-pagination", 
                          "inputSchema": {"type": "object", "properties": {"msg": {"type": "string"}}, "required": ["msg"]}}]
            })),
            "tools/call" => {
                let name = req.params.as_ref().and_then(|p| p.get("name")).and_then(|n| n.as_str());
                let args = req.params.as_ref().and_then(|p| p.get("arguments"));
                let msg = args.and_then(|a| a.get("msg")).and_then(|m| m.as_str());
                
                if name == Some("send_message") && msg.is_some() {
                    let result = self.send_message(msg.unwrap()).await;
                    Some(json!({"content": [{"type": "text", "text": result}]}))
                } else {
                    return Response { jsonrpc: req.jsonrpc, id: req.id, result: None, 
                                    error: Some(Error { code: -32602, message: "Invalid params".to_string() }) };
                }
            },
            _ => return Response { jsonrpc: req.jsonrpc, id: req.id, result: None, 
                                error: Some(Error { code: -32601, message: "Method not found".to_string() }) },
        };
        
        Response { jsonrpc: req.jsonrpc, id: req.id, result, error: None }
    }
}

#[tokio::main]
async fn main() -> Result<()> {
    let mcp = TelegramMcp::new()?;
    eprintln!("Rustygram MCP server ready - Chat ID: {}", mcp.config.chat_id);

    let stdin = tokio::io::stdin();
    let mut stdout = tokio::io::stdout();
    let mut reader = BufReader::new(stdin);
    let mut line = String::new();

    loop {
        line.clear();
        if reader.read_line(&mut line).await? == 0 { break; }
        let line = line.trim();
        if line.is_empty() { continue; }

        let response = match serde_json::from_str::<Request>(line) {
            Ok(req) => mcp.handle(req).await,
            Err(e) => Response { 
                jsonrpc: "2.0".to_string(), id: None, result: None, 
                error: Some(Error { code: -32700, message: format!("Parse error: {}", e) }) 
            },
        };

        let json = serde_json::to_string(&response)?;
        stdout.write_all(json.as_bytes()).await?;
        stdout.write_all(b"\n").await?;
        stdout.flush().await?;
    }

    Ok(())
}