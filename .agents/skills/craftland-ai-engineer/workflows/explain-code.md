# Workflow: Explain FCG Code

Use this workflow whenever the user provides an existing `.fcg` script or code snippet and asks to understand, analyze, or document it.

---

## Step 1: File & Scope Classification
1. Identify script type:
   - `graph` (Instance script attached to an entity, e.g. player, trigger, interactive prop).
   - `static graph` (Singleton manager or config provider).
2. Check platform decorators:
   - `[platform_client]`: Client-side only (UI rendering, local inputs, camera, client effects).
   - `[platform_server]`: Server authoritative (combat, money, database, scores).
   - None: Dual-platform or platform determined by entity attachment.

---

## Step 2: Line-by-Line & Structural Decomposition
Break down the script into standard sections:
1. **Imports Analysis**:
   - List standard library dependencies (`StdLibrary.fcc`, `Physics.fcc`, etc.) and what functions they provide.
   - List project-relative script imports and identify inter-script communication.
   - Note `EditorGenLib.fcc` usage (registered enums, `Res` lookups).
2. **Properties & Member State**:
   - Explain each field in the graph header: type, default value, and purpose.
   - Clarify that graph properties maintain state across event executions.
3. **Event Listeners**:
   - Identify engine lifecycle hooks (`event OnAwake()`).
   - Identify spatial/collision events (`event OnTriggerEnter()`).
   - Identify player/combat events (`event OnPlayerJoin()`, `event OnTakeDamage()`).
   - Trace what state updates occur when the event fires.
4. **Functions & Helper Methods**:
   - Detail parameter types, return values, and out parameters.
   - Trace asynchronous routines (`async func`, `wait`, `start`).

---

## Step 3: Execution Flow & Gameplay Mechanics
Describe the overall player experience and gameplay loop:
- How does a player trigger this script?
- What server or client state changes happen?
- How are other managers or entities notified?

---

## Step 4: Improvement Opportunities (Safe Refactoring)
Without altering gameplay behavior:
- Flag any registration bypass smells (e.g. string literals where `ERes*` should be used).
- Point out potential race conditions or unhandled nil values.
- Suggest missing debounce or cancellation keys on async routines.

