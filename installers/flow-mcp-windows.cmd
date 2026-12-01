@echo off
rem Flow MCP: one-click setup for Windows 10/11. Installs everything, connects it to Claude, then opens Chrome for the Google sign-in.
title Flow MCP setup
echo === Flow MCP setup ===
where winget >nul 2>nul || (echo winget is missing: install "App Installer" from the Microsoft Store, then run this again. & pause & exit /b 1)
winget install -e --id OpenJS.NodeJS.LTS --accept-source-agreements --accept-package-agreements
winget install -e --id Git.Git --accept-source-agreements --accept-package-agreements
winget install -e --id Google.Chrome --accept-source-agreements --accept-package-agreements
winget install -e --id Gyan.FFmpeg --accept-source-agreements --accept-package-agreements
set "PATH=%ProgramFiles%\nodejs;%ProgramFiles%\Git\cmd;%APPDATA%\npm;%PATH%"
where node >nul 2>nul || (echo Node.js is not visible yet: close this window and run the file again. & pause & exit /b 1)
where git >nul 2>nul || (echo Git is not visible yet: close this window and run the file again. & pause & exit /b 1)
cd /d "%USERPROFILE%"
if exist "flow-mcp\.git" (git -C flow-mcp pull --ff-only) else (git clone https://github.com/GTAI-1/flow-mcp.git)
if errorlevel 1 goto fail
cd flow-mcp
call npm install
if errorlevel 1 goto fail
call npm run build
if errorlevel 1 goto fail
node -e "const fs=require('fs'),path=require('path'),os=require('os');const dir=process.platform==='win32'?path.join(process.env.APPDATA,'Claude'):path.join(os.homedir(),'Library','Application Support','Claude');fs.mkdirSync(dir,{recursive:true});const f=path.join(dir,'claude_desktop_config.json');let c={};if(fs.existsSync(f)){try{c=JSON.parse(fs.readFileSync(f,'utf8')||'{}')}catch(e){console.error('Could not read '+f+' - left it unchanged. Add flow-mcp to it by hand.');process.exit(1)}}c.mcpServers=c.mcpServers||{};c.mcpServers.flow={command:process.execPath,args:[path.join(os.homedir(),'flow-mcp','dist','index.js')]};fs.writeFileSync(f,JSON.stringify(c,null,2));console.log('Connected to the Claude app: '+f);"
if errorlevel 1 goto fail
where claude >nul 2>nul && call claude mcp add --scope user flow -- node "%USERPROFILE%\flow-mcp\dist\index.js"
echo.
echo Opening Chrome. Sign in to Google there BY HAND, open or create a Flow project, and leave the window open.
call npm run login
echo.
echo Done. Quit the Claude app completely (also from the tray), reopen it, and ask: check my Flow session
pause
exit /b 0
:fail
echo.
echo Setup stopped on an error (see above). Run this file again after fixing it.
pause
exit /b 1
