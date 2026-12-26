# Compiler and Diagnostics Reference

Authoritative reference for `fccompile.exe`, `fc.exe`, and static analysis.

---

## 1. Compiler Executable Discovery & Path Resolution

The FCG compiler is located at:
`C:\Users\appum\AppData\Local\Programs\Craftland Studio\resources\LocalData\Utilities\UGCLanguage\release\fccompile.exe`

In project configurations, it is defined in `fcconfig.json`:
- `CompilerExecutable`: Path to `fccompile.exe`
- `CorePath`: Path to directory containing standard library `.fcc` files (`UGCLanguage/release`)
- `EditorGenLibPath`: Path to `Temp/UGCLanguage/editorGen/EditorGenLib.fcc`

### Version Information
- Verified Version: `1.13.1` (query via `fccompile.exe -ver`)

---

## 2. Command Line Arguments (`fccompile.exe`)

| Flag | Type | Description |
|---|---|---|
| `-i <paths>` | string | **Required**. Source roots joined by semicolon, e.g. `-i Assets` or `-i ./Assets` |
| `-m` | flag | Fast metadata-only precheck. Performs lexing, parsing, and type checking, but skips bytecode emission |
| `-e <path>` | string | Path to editorGen directory (default: `./Temp/UGCLanguage/editorGen`) |
| `-s <path>` | string | Symbol file path (default: `./Temp/UGCLanguage/editorGen/EditorGenSymbol.json`) |
| `-o <path>` | string | Output directory for compiled bytecode (default: `./Temp/UGCLanguage/compiled`) |
| `-agent <name>` | string | Caller model marker (e.g. `-agent antigravity` or `-agent kiro_gemini-3.8-flash`) |
| `-session <id>` | string | Session ID marker for telemetry aggregation (reuse same ID throughout conversation) |
| `-d` | flag | Compile in debug mode |
| `-c` | flag | Collect strings |
| `-g` | flag | Generate additional compilation data |
| `-ver` | flag | Display compiler version code |

---

## 3. Recommended Validation Invocations

### 3.1 Fast Precheck (Metadata-only)
```powershell
& "C:\Users\appum\AppData\Local\Programs\Craftland Studio\resources\LocalData\Utilities\UGCLanguage\release\fccompile.exe" -i Assets -m -agent antigravity -session <session-id>
```
*Use case:* Quick syntax and symbol check while editing.

### 3.2 Full Compile Validation (Authoritative)
```powershell
& "C:\Users\appum\AppData\Local\Programs\Craftland Studio\resources\LocalData\Utilities\UGCLanguage\release\fccompile.exe" -i Assets -agent antigravity -session <session-id>
```
*Use case:* Final delivery validation before reporting task completion to user.

### 3.3 Automated Test Runner (`fc.exe test`)
```powershell
& "C:\Users\appum\AppData\Local\Programs\Craftland Studio\resources\LocalData\Utilities\UGCLanguage\release\fc.exe" test -i ./Assets -e ./Temp/UGCLanguage/editorGen/EditorGenLib.fcc -s ./Temp/UGCLanguage/editorGen/EditorGenSymbol.json -o ./Temp/UGCLanguage/compiled
```

---

## 4. Diagnostics Format & Error Resolution

Compiler diagnostics follow standard compiler format:
```
<file_path>:<line>:<column>: <error_message>
```

### Common Diagnostic Examples & Fixes

1. **Undefined Symbol / Missing Import**
   - *Diagnostic:* `Assets/Scripts/MyScript.fcg:12:15: undefined: Vector3Distance`
   - *Cause:* `Math.fcc` not imported or wrong namespace alias.
   - *Fix:* Add `import "Math.fcc" as Math` at the top of the file.

2. **Var Keyword in Graph Body**
   - *Diagnostic:* `Assets/Scripts/MyScript.fcg:7:5: unexpected var in graph declaration`
   - *Cause:* Writing `var speed float = 5.0` in graph scope instead of `speed float = 5.0`.
   - *Fix:* Remove `var` keyword from all graph-level field definitions.

3. **Platform Decorator on Event Listener**
   - *Diagnostic:* `Assets/Scripts/MyScript.fcg:15:5: decorator platform_client cannot be applied to event listener`
   - *Cause:* Putting `[platform_client]` directly above `event OnButtonClicked(...)`.
   - *Fix:* Move `[platform_client]` to the top of the `graph` definition.

4. **Invalid Vector Literal**
   - *Diagnostic:* `Assets/Scripts/MyScript.fcg:20:25: function-style vector constructor not supported`
   - *Cause:* Writing `Vector3(0, 0, 0)` instead of `Vector3{0, 0, 0}`.
   - *Fix:* Use curly braces `{}` for vector instantiation.

5. **Registration Bypass**
   - *Diagnostic:* `Assets/Scripts/MyScript.fcg:18:20: cannot convert string to SceneID`
   - *Cause:* Passing `"MainScene"` string instead of `EResScene.MainScene`.
   - *Fix:* Register asset in Craftland Studio and use the generated `ERes*` enum member.

