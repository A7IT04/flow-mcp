#!/bin/bash
# Flow MCP: one-click setup for Mac. Installs everything, connects it to Claude, then opens Chrome for the Google sign-in.
set -e
trap 'echo; echo "Setup stopped on an error (see above). Run this file again after fixing it."; read -r -p "Press Enter to close."' ERR
echo "=== Flow MCP setup ==="
for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do [ -x "$b" ] && eval "$("$b" shellenv)"; done
if ! command -v brew >/dev/null; then
  echo "Installing Homebrew (it asks for your Mac password)..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do [ -x "$b" ] && eval "$("$b" shellenv)"; done
fi
brew install node git ffmpeg whisper-cpp
[ -d "/Applications/Google Chrome.app" ] || brew install --cask google-chrome
cd ~
if [ -d flow-mcp/.git ]; then git -C flow-mcp pull --ff-only; else git clone https://github.com/A7IT04/flow-mcp.git; fi
cd flow-mcp
npm install
npm run build
node -e "const fs=require('fs'),path=require('path'),os=require('os');const dir=process.platform==='win32'?path.join(process.env.APPDATA,'Claude'):path.join(os.homedir(),'Library','Application Support','Claude');fs.mkdirSync(dir,{recursive:true});const f=path.join(dir,'claude_desktop_config.json');let c={};if(fs.existsSync(f)){try{c=JSON.parse(fs.readFileSync(f,'utf8')||'{}')}catch(e){console.error('Could not read '+f+' - left it unchanged. Add flow-mcp to it by hand.');process.exit(1)}}c.mcpServers=c.mcpServers||{};c.mcpServers.flow={command:process.execPath,args:[path.join(os.homedir(),'flow-mcp','dist','index.js')]};fs.writeFileSync(f,JSON.stringify(c,null,2));console.log('Connected to the Claude app: '+f);"
if command -v claude >/dev/null; then claude mcp add --scope user flow -- "$(command -v node)" ~/flow-mcp/dist/index.js || true; fi
echo
echo "Opening Chrome. Sign in to Google there BY HAND, open or create a Flow project, and leave the window open."
npm run login
echo
echo "Done. Quit the Claude app completely, reopen it, and ask: check my Flow session"
read -r -p "Press Enter to close."
