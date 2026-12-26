<!-- BEGIN craftland-ai-engineer -->
# Craftland AI Engineer Cross-Agent Integration

For any FCG scripting, generation, debugging, optimization, review, or game-mode architecture task:
- Activate the `craftland-ai-engineer` skill located at `.agents/skills/craftland-ai-engineer/SKILL.md` (and mirrored in `.kiro/skills/craftland-ai-engineer/SKILL.md` for Kiro CLI).
- Treat the verified language references under `craftland-ai-engineer/knowledge/` as authoritative.
- Never invent FCG syntax, keywords, component types, or APIs from memory.
- Strictly adhere to the registration-first policy: reference registered `ERes*` enums, never hardcoded asset strings.
- Use the `craftland-studio` MCP server for editor-owned assets (scenes, entities, `.eca`, UI, asset registration). If it is not connected, ask the user to open the project in Craftland Studio and run `craftland-ai-kit\SETUP.bat`.
- Preserve existing project architecture and do not make destructive changes to working scripts under `Assets/` without an explicit request.
- Validate all code changes using the actual compiler (`fccompile.exe -i Assets -agent <model> -session <session-id>`).
<!-- END craftland-ai-engineer -->
