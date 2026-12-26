# Workflow: Debug FCG Code

Use this workflow whenever the compiler reports errors, a script fails to execute, or the user asks to debug broken code.

---

## Step 1: Capture Compiler Diagnostics
1. Execute the compiler command against the target script:
   ```powershell
   & "<CompilerPath>" -i Assets -agent <model> -session <session-id>
   ```
2. Extract the diagnostic lines:
   ```
   <file_path>:<line>:<column>: <error_message>
   ```
3. If no compiler executable is accessible, perform static analysis against `knowledge/FCG_SYNTAX.md` and explicitly label findings as STATIC ANALYSIS ONLY.

---

## Step 2: Categorize Error Root Cause

### Category A: Syntax & Grammar Errors
- `unexpected var in graph declaration`: Remove `var` from graph field.
- `missing '{'`: Check loop, conditional, or function body delimiters.
- `invalid vector constructor`: Replace `Vector3(x, y, z)` with `Vector3{x, y, z}`.
- `decorator cannot be applied to event`: Move `[platform_client]` to graph header.

### Category B: Type & Symbol Errors
- `undefined symbol`: Check imports. Verify if symbol belongs to `Math.fcc`, `Physics.fcc`, `Player.fcc`, etc.
- `cannot convert string to asset ID`: Replace string literal with `ERes*` enum member from `EditorGenLib.fcc`.
- `type mismatch`: Check function parameter types and explicitly cast where needed (`expr as int`, `expr as float`).

### Category C: Asynchronous & Control Flow Errors
- `await is not recognized`: Replace `await Func()` or `Func().wait()` with `wait Func()`.
- `start on non-async function`: Verify that functions invoked with `start` or `wait` have `async func` in their signature.

---

## Step 3: Apply the Smallest Possible Fix
1. Modify only the lines directly causing the diagnostic failure.
2. Do not rewrite working sections or change gameplay behavior.
3. Re-run compiler validation.
4. Repeat up to 3 iterations until all compiler errors are resolved.

---

## Step 4: Final Validation Report
State clearly:
- Root cause of the error.
- Exact fix applied.
- Actual compiler exit status and command used.

