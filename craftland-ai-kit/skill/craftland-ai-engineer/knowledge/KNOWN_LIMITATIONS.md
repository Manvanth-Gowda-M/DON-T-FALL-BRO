# Known Limitations and Boundaries

Authoritative list of constraints, unsupported patterns, and unverified areas in Free Fire Craftland Code (FCG).

---

## 1. Toolchain & Compiler Limitations

1. **No Hot-Reloading from Standalone CLI**:
   While `fccompile.exe` compiles bytecode directly into `Temp/UGCLanguage/compiled/`, hot-reloading inside the running Free Fire game client requires the Craftland Studio editor process.
2. **EditorGen Independence**:
   The compiler relies on `Temp/UGCLanguage/editorGen/EditorGenLib.fcc` and `EditorGenSymbol.json` for custom components and registered assets. If new assets are added in the editor without refreshing EditorGen, `fccompile.exe` cannot resolve their symbols.
3. **No Direct Execution Binary**:
   FCG compiles into UGC bytecode (`.bytes` in `Temp/UGCLanguage/compiled/`). It cannot be run as a standalone Windows executable outside the Free Fire Craftland engine or test harness (`fctest.exe` / `fc.exe test`).

---

## 2. Language & Syntax Limitations

1. **No Class Inheritance**:
   FCG uses graphs, tuples, and components. There is no traditional object-oriented `class` or `extends` syntax in `.fcg` files.
2. **Strict Graph Scoping**:
   Local variables in function bodies require `var`. Graph-level properties in graph bodies must **never** use `var`.
3. **Limited Operator Overloading**:
   Vector addition/multiplication directly with operators (`v1 + v2`) must strictly follow supported grammar; where ambiguous, explicit `Math.fcc` functions (e.g. `Vector3Lerp`, `MultiplyQuaternion`) should be preferred.
4. **No Generics Definition in FCG**:
   While FCG consumes generic types like `List<T>`, `Map<K, V>`, and `entity<T>`, user scripts cannot declare new generic type templates.

---

## 3. Explicit UNKNOWNs (Marked per Protocol)

1. **Bytecode Instruction Set**:
   - Status: **UNKNOWN**
   - Details: The exact internal virtual machine opcode format emitted into `Temp/UGCLanguage/compiled/` is proprietary to Garena and not documented publicly. Agents must not attempt to generate or patch compiled binary bytes directly.
2. **Low-Level Native Memory Access**:
   - Status: **UNKNOWN / UNSUPPORTED**
   - Details: FCG is a sandboxed language with garbage collection / managed memory. Pointer arithmetic and unmanaged memory allocations do not exist.
3. **External Network Sockets in Gameplay Code**:
   - Status: **UNKNOWN / RESTRICTED**
   - Details: FCG gameplay scripts have no raw TCP/UDP socket APIs. Networking is abstracted completely through engine RPCs (`DispatchEventToEntity`, client/server event syncing).

