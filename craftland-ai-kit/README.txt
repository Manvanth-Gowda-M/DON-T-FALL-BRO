CRAFTLAND AI KIT
================
Lets you use Kiro CLI and Google Antigravity on any Craftland Studio project.

ONE-TIME, FOR EACH NEW PROJECT
  1. Open the project in Craftland Studio (this creates .vscode\mcp.json).
  2. Copy this whole "craftland-ai-kit" folder into the project folder,
     next to main.gproj. Example:
        Desktop\My project (1)\craftland-ai-kit\
  3. Double-click craftland-ai-kit\SETUP.bat
     It should end with "READY".

EVERY TIME YOU WORK
  1. Open the project in Craftland Studio and keep it open.
  2. Double-click SETUP.bat again if you switched projects or your Wi-Fi/IP changed.
     (Running it more times is safe.)
  3. Start the AI:
       Kiro CLI   : open a terminal in the project folder, run  kiro-cli chat
       Antigravity: open the project folder, restart Antigravity
  4. Ask normally, e.g. "add a key pickup that opens the gate".

WHAT IS INSIDE
  SETUP.bat                 double-click this
  setup.ps1                 the real setup script
  skill\craftland-ai-engineer\   the AI skill (edit HERE to improve it, then copy
                                 the kit to your projects and run SETUP again)
  files\kiro-steering.md    rules Kiro always follows
  files\agents-md-section.md   section added to the project's AGENTS.md

NOTES
  - Antigravity has one global MCP config, so it always points at the last
    project you ran SETUP in.
  - Do not let Kiro/Antigravity and the built-in AI Smith edit the same
    project at the same time.
  - SETUP backs up the Antigravity config before changing it
    (~\.gemini\antigravity\mcp_config.json.bak-<date>).
