# Craftland AI Engineer

A cross-agent development skill for Garena Free Fire Craftland FCG scripting, engineered for **Google Antigravity IDE** and **Kiro CLI**.

## Structure
```
craftland-ai-engineer/
├── SKILL.md                               # Primary Agent Skill specification
├── README.md                              # Skill overview and developer documentation
├── knowledge/                             # Authoritative language & architecture knowledge base
│   ├── FCG_LANGUAGE_REFERENCE.md          # Formal FCG language guide & ECS model
│   ├── FCG_SYNTAX.md                      # Syntax, keywords, decorators, anti-patterns
│   ├── FCG_API_REFERENCE.md               # Standard library APIs (Math, Physics, Combat, HUD, etc.)
│   ├── FCG_SNIPPETS.md                    # Official Bezier and vector snippet definitions
│   ├── COMPILER_AND_DIAGNOSTICS.md        # fccompile.exe flags & error handling
│   ├── KNOWN_LIMITATIONS.md               # Engine boundaries & explicit UNKNOWN items
│   ├── CRAFTLAND_GAME_ARCHITECTURE.md     # Production architectural design patterns
│   └── GAMEPLAY_SYSTEMS_CATALOG.md        # Comprehensive game mode systems catalog
├── workflows/                             # Actionable developer & agent workflows
│   ├── explain-code.md                    # Explaining existing scripts line-by-line
│   ├── generate-code.md                   # Safe code generation pipeline
│   ├── debug-code.md                      # Compiler diagnostic debugging loop
│   ├── optimize-code.md                   # Performance & memory optimization
│   ├── project-review.md                  # Whole-project architecture audit
│   └── game-mode-development.md           # End-to-end 7-layer game mode development
├── templates/                             # Verified compile-tested example scripts
│   └── verified-examples/
│       ├── basic-trigger.fcg              # Spatial trigger zone template
│       ├── singleton-config.fcg           # CSV-driven singleton config template
│       ├── player-movement-mechanic.fcg   # Impulse & Bezier curve motion template
│       ├── hud-controller.fcg             # Custom UI & button binding template
│       └── round-objective-manager.fcg    # Match timer & scoring manager template
└── tests/                                 # Regression testing and verification suites
    ├── knowledge-validation.md            # Knowledge base audit protocol
    ├── skill-validation.md                # Agent discovery verification protocol
    ├── compiler-regression-suite.md       # fccompile.exe automated test runner
    └── compiler-tests/                    # Isolated compile test cases
        ├── valid/SampleValid.fcg          # 0-error test case
        └── invalid/SampleInvalid.fcg      # Intentional syntax failure test case
```

## Integration Paths
- **Google Antigravity IDE**: `.agents/skills/craftland-ai-engineer/`
- **Kiro CLI**: `.kiro/skills/craftland-ai-engineer/`
- **Steering**: `.kiro/steering/craftland.md`
- **Project Rules**: Managed section in `AGENTS.md`

