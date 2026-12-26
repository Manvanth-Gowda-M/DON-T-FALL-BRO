# Workflow: Generate FCG Code

Use this workflow whenever the user asks to implement a gameplay feature, create a new `.fcg` script, or generate code.

---

## Step 1: Requirements & System Mapping
1. Deconstruct the user's request into concrete gameplay mechanics:
   - What entities are involved (Player, Trigger, UI, Prop)?
   - Which execution boundary is required (`[platform_client]`, `[platform_server]`, or shared)?
   - Is a singleton `static graph` or an instance `graph` required?
2. Map mechanics to verified APIs from the knowledge base:
   - Refer to `knowledge/FCG_API_REFERENCE.md` and `knowledge/GAMEPLAY_SYSTEMS_CATALOG.md`.
   - Never invent APIs or parameters. If a capability is unverified, mark it as UNKNOWN and ask for clarification.

---

## Step 2: Source-of-Truth Symbol Check
1. For official standard library functions, verify the exact owning `.fcc` file.
2. For project assets (scenes, prefabs, UI widgets, CSVs), verify existing registrations in `Temp/UGCLanguage/editorGen/EditorGenLib.fcc` (`ERes*` enums).
3. If an asset is not registered, do not hardcode a string literal. Instruct how to register the asset or use dynamic `Res` lookup.

---

## Step 3: FCG Code Construction Rules
1. **Imports First**: Include only necessary `.fcc` and project `.fcg` files with explicit aliases.
2. **Graph Declaration**:
   - `graph Name` or `static graph Name`.
   - Add platform decorator (`[platform_client]` or `[platform_server]`) above the graph if needed.
3. **Graph Members**:
   - Declare properties directly: `_Speed float = 5.0` (NO `var` keyword).
4. **Function & Variable Formatting**:
   - Local variables in functions use `var`.
   - Parameters format: `paramName Type`.
   - Return types after parameters: `func GetSpeed() float`.
   - Vector literals: `Vector3{x, y, z}`.
   - Control points for curves: `CreateCurve(List<float>{x1, y1, x2, y2})`.
5. **Robust Error Handling**:
   - Check entity validity and component presence (`HasComponent<T>()`).
   - Validate map lookups with `Map.ContainKey()`.

---

## Step 4: Verification & Compiler Diagnostics
1. Never claim code compiles without running the compiler.
2. Run compiler precheck:
   ```powershell
   & "<CompilerPath>" -i Assets -m -agent antigravity -session <session-id>
   ```
3. If the compiler flags an error, follow `workflows/debug-code.md` to fix it before delivering code.
4. Deliver code with clean comments, explanation of mechanics, and any assumptions.

