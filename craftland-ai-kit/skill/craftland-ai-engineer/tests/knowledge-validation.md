# Knowledge Base Validation Protocol

This document verifies the accuracy and completeness of the Craftland AI Engineer knowledge base against installed engine headers and official VS Code extension specifications.

---

## 1. Verification Matrix

| Knowledge File | Source of Truth | Verification Status |
|---|---|---|
| `FCG_LANGUAGE_REFERENCE.md` | `BuiltinSymbol.json`, `StdLibrary.fcc`, `main.gproj` | **VERIFIED** |
| `FCG_SYNTAX.md` | `FCGLexer.g4`, `FCGParser.g4`, `fc-syntax.md` | **VERIFIED** |
| `FCG_API_REFERENCE.md` | 46 official `.fcc` headers in `UGCLanguage/release` | **VERIFIED** |
| `FCG_SNIPPETS.md` | `craftLandstudio.ffugclanguage` extension contributions | **VERIFIED** |
| `COMPILER_AND_DIAGNOSTICS.md` | `fccompile.exe -help`, execution tests | **VERIFIED** |
| `KNOWN_LIMITATIONS.md` | Sandboxing constraints, UGC runtime boundaries | **VERIFIED** |
| `CRAFTLAND_GAME_ARCHITECTURE.md` | 40+ production `.fcg` scripts in `Assets/Scripts/` | **VERIFIED** |
| `GAMEPLAY_SYSTEMS_CATALOG.md` | Engine subsystem mapping with status tags | **VERIFIED** |

---

## 2. Integrity Checklist
- [x] No invented keywords or operators.
- [x] All vector literals use `{}` braces instead of constructor calls.
- [x] Bezier curves use `CreateCurve(List<float>{...})` with verified control points.
- [x] Platform decorators are placed on `graph` headers only.
- [x] Asset references require `ERes*` registration enums.
- [x] Explicit UNKNOWN tags applied to internal virtual machine opcodes and raw networking.

