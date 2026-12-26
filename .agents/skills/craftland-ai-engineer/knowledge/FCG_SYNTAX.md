# FCG Syntax & Grammar Reference

Derived from official compiler rules, `FCGLexer.g4`, and verified codebase implementations.

---

## 1. Lexical Conventions & Keywords

### Keywords
`import`, `as`, `from`, `graph`, `static`, `declare`, `define`, `alias`, `enum`, `tuple`, `component`, `partial`, `event`, `func`, `async`, `start`, `wait`, `out`, `var`, `if`, `else`, `for`, `in`, `while`, `return`, `break`, `continue`, `nil`, `true`, `false`, `typeof`.

### Decorators
- `[readonly]`: Readonly field marker in components / headers.
- `[deprecated]`: Deprecated symbol marker.
- `[platform_client]`: Graph-level decorator marking logic executing strictly on the client.
- `[platform_server]`: Graph-level decorator marking logic executing strictly on the server.
- `[combine BaseComponent]`: Component inheritance/composition marker.
- `[element Type]`: Defines the value type for an element-typed enum (e.g., `[element PrefabID] enum EResPrefab`).

> **CRITICAL RULE**: Platform decorators (`[platform_client]`, `[platform_server]`) MUST be applied to the `graph` header, NEVER directly onto an `event` handler inside the graph body!

---

## 2. File Organization & Declarations

### 2.1 File Scope Boundaries (.fcg vs .fcc)
- **`.fcg` Graph Files**: File scope permits ONLY `import`, `graph`, `static graph`, or bracketed decorators (`[platform_client]`, etc.).
  - **CRITICAL**: You CANNOT declare `enum`, `component`, `tuple`, `define`, or `alias` at file scope in `.fcg` files! Doing so produces a compiler syntax error: `extraneous input 'enum' expecting {'import', 'static', 'graph', '['}`.
  - Constants in `.fcg` graphs must be declared as graph properties: `STATUS_ACTIVE int = 1`.
- **`.fcc` Header Files**: Used specifically for declarations: `define`, `alias`, `enum`, `tuple`, `component`, `event`, and `func` signatures.

### 2.2 Graph Fields (Properties)
Graph fields are defined in the graph body **without** the `var` keyword:
```fcg
graph ScoreTracker {
    // Valid:
    score int
    maxScore int = 100
    targetPlayer entity<Player>
    isEnabled bool = true

    // INVALID:
    // var score int   <-- SYNTAX ERROR in graph body
}
```

### 2.2 Local Variables
Local variables inside functions use `var`:
```fcg
var count int = 0
var name string = "Runner"
var pos Vector3 = Vector3{0, 10, 0}
var inferred = 42
```

### 2.3 Functions
Function signatures place parameter names before types (`name Type`), and return types after the parameter list:
```fcg
// Basic function
func Add(a int, b int) int {
    return a + b
}

// Void function
func LogMessage(msg string) {
    // ...
}

// Out parameters
func TryGetValue(key string, out var value int) bool {
    value = 10
    return true
}

// Caller syntax for out parameters:
var myVal int
if TryGetValue("score", out var myVal) {
    // ...
}

// Async functions
async func FetchUserData(player entity<Player>) {
    // asynchronous operations
}

// Calling async functions:
wait FetchUserData(player)   // synchronous wait
start FetchUserData(player)  // non-blocking background execution
```

---

## 3. Control Flow

### 3.1 If - Else If - Else
Conditionals do not require parentheses around conditions:
```fcg
if health <= 0 {
    EliminatePlayer()
} else if health < 30 {
    PlayLowHealthWarning()
} else {
    // Healthy
}
```

### 3.2 Index For Loops
Three-parameter range: `start, end, step`:
```fcg
for i = 0, 10, 1 {
    // executes from 0 up to (and including) 10 with step 1
}
```

### 3.3 Iterator (Range) For Loops
Iterate over `List<T>` or `Map<K, V>`:
```fcg
// Over List
for index, player in playersList {
    // index is int, player is entity<Player>
}

// Over Map
for key, value in dataMap {
    // ...
}
```

### 3.4 While Loops
```fcg
while count > 0 {
    count--
}
```

---

## 4. Expressions & Operators

### Arithmetic & Assignment
`+`, `-`, `*`, `/`, `%`, `=`, `+=`, `-=`, `*=`, `/=`, `%=`, `++`, `--`

### Comparison & Logical
`==`, `!=`, `<`, `<=`, `>`, `>=`, `!`, `&&`, `||`

### Bitwise Operators
`&`, `|`, `^`, `~`, `<<`, `>>`

### Casting & Type Queries
```fcg
var intVal = floatVal as int
var typeObj = typeof(entity<Player>)
```

### Component Access
`<ComponentName>` on entity handles:
```fcg
var pos = thisEntity<Transform>.Position
var name = player<Player>.Name
```

---

## 5. Literal Syntax

| Type | Valid Literal Syntax | Invalid Anti-Patterns |
|---|---|---|
| Vector2 | `Vector2{1.0, 2.0}` | `Vector2(1.0, 2.0)` |
| Vector3 | `Vector3{0.0, 5.0, 10.0}` | `Vector3(0.0, 5.0, 10.0)`, `new Vector3(...)` |
| Quaternion | `Quaternion{0, 0, 0, 1}` | `Quaternion(0, 0, 0, 1)` |
| List | `List<int>{1, 2, 3}` | `[1, 2, 3]`, `new List<int>()` |
| Map | `Map<string, int>{"a": 1, "b": 2}` | `{"a": 1}`, `new Map()` |
| Color | `#FF0000`, `#00FF00FF` | `"red"`, `Color(255, 0, 0)` |
| Nil | `nil` | `null`, `None` |

---

## 6. Common Anti-Patterns vs. Verified Correct Code

### Parameter Typing
```fcg
// WRONG (TypeScript/C# style):
func Move(player: entity<Player>) { }

// CORRECT:
func Move(player entity<Player>) { }
```

### Return Type Placement
```fcg
// WRONG (C/C++/Java style):
int GetScore() { return 10 }

// CORRECT:
func GetScore() int { return 10 }
```

### Async Await Syntax
```fcg
// WRONG:
DoTask(player).wait()
await DoTask(player)

// CORRECT:
wait DoTask(player)
start DoTask(player)
```

### Asset Reference Passing
```fcg
// WRONG (Bypasses registration):
SwitchScene("MainLevel")

// CORRECT (Registered enum):
SwitchScene(EResScene.MainLevel)
```

