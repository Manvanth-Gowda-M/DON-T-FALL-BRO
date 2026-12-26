# FCG Language Reference (Free Fire Craftland Code)

## 1. Overview & Architecture
Free Fire Craftland Code (FCG) is a statically typed domain-specific scripting language engineered by Garena for user-generated content (UGC) game logic in Free Fire Craftland Studio.

### Core File Types
- **`.fcg` (FC Graph)**: Executable source script file containing graph definitions, event handlers, properties, and functions. Attached to entities or instantiated as singletons.
- **`.fcc` (FC Class/Header)**: Interface declaration file defining types, events, components, function signatures, and enums. Standard libraries and generated project symbols are distributed as `.fcc`.

### Architecture Model
- **Entity-Component System (ECS)**: Entities represent in-game objects (players, props, triggers, UI widgets). Logic manipulates components attached to entities.
- **Client/Server Execution Boundaries**: Logic is partitioned by execution platform (`[platform_client]` vs. `[platform_server]`).
- **Toolchain & Runtime**:
  - Compiler: `fccompile.exe` (Version 1.13.1 confirmed) compiles `.fcg` source into bytecode stored in `Temp/UGCLanguage/compiled/`.
  - Toolchain Config: `fcconfig.json` specifies `CompilerExecutable`, `CorePath`, and include paths.
  - Editor Generation: `Temp/UGCLanguage/editorGen/EditorGenLib.fcc` generates bindings for scenes, prefabs, UI widgets, CSVs, and custom components.

---

## 2. File Organization & Structure
Every `.fcg` file follows a strict top-down structure:

```fcg
// 1. Standard library imports
import "StdLibrary.fcc" as StdLib
import "Math.fcc" as Math
import "Player.fcc" as Player
import "EditorGenLib.fcc" as EditorLib

// 2. Relative script imports
import "../Utils/DataUtils.fcg" as DataUtils

// 3. Optional platform decorator (if client-only or server-only)
[platform_client]
graph PlayerController {
    // 4. Graph member properties (NO 'var' keyword!)
    _Speed float = 5.0
    _IsActive bool = true
    _Owner entity<Player>

    // 5. Lifecycle and Engine Event Handlers
    event OnAwake() {
        // Initialization logic
    }

    // 6. Functions (methods)
    func SetSpeed(newSpeed float) {
        _Speed = newSpeed
    }

    func GetSpeed() float {
        return _Speed
    }
}
```

### Static Graph (Singleton)
Used for managers, configs, and global utility state:

```fcg
import "CSVData.fcc" as CSVData
import "EditorGenLib.fcc" as EditorLib

static graph GlobalConfigManager {
    _SpawnRate float = 1.0

    event OnAwake() {
        _SpawnRate = ReadCSVCellByName(EResCSV.GlobalConfig, 1, "SpawnRate") as float
    }

    func GetSpawnRate() float {
        return _SpawnRate
    }
}
```

---

## 3. Data Types System

### 3.1 Primitive Types
- `bool`: `true`, `false`
- `int`: 32-bit signed integer (e.g. `10`, `-5`, `0xFF`)
- `int64`: 64-bit integer
- `float`: 32-bit floating point (e.g. `1.5`, `-0.25`)
- `string`: String literal enclosed in `""` or raw string in backticks ``` `` ```
- `LocString`: Localized string object `LocString{"key", List<object>{param1}}`
- `UUID`: Unique identifier string for players and assets

### 3.2 Geometric & Math Types
- `Vector2`: 2D vector `Vector2{X, Y}` (e.g., `Vector2{0, 1}`)
- `Vector3`: 3D vector `Vector3{X, Y, Z}` (e.g., `Vector3{0, 5, 0}`)
- `Quaternion`: Rotation quaternion `Quaternion{X, Y, Z, W}` (e.g., `Quaternion{0, 0, 0, 1}`)
- `BezierCurve`: Bezier curve object defined in `StdLibrary.fcc`

### 3.3 Generic & Container Types
- `entity<T>`: Handle to a game entity typed with a primary component:
  - `entity<Entity>`: Generic entity
  - `entity<Player>`: Player entity
  - `entity<UIWidgetButton>`: Button UI entity
  - `entity<Transform>`: Entity with transform
- `List<T>`: Ordered list (e.g. `List<int>{1, 2, 3}`, `List<entity<Player>>`)
- `Map<K, V>`: Key-value map (e.g. `Map<string, int>{"score": 100}`)

### 3.4 Custom Types
- `enum`: Strongly typed enumeration
- `tuple`: Fixed record structure
- `component`: ECS component declaration
- `define`: Type alias / definition (e.g. `define Health: int`)
- `alias`: Union or intersection type alias (e.g. `alias NumberLike = int | float`)

---

## 4. Entity-Component System (ECS) Operations

### Current Attached Entity
```fcg
var currentPos Vector3 = thisEntity<Transform>.Position
```

### Component Access on Entities
```fcg
var playerName string = player<Player>.Name
var playerUID UUID = player<Player>.UserUID
```

### Checking Component Existence
```fcg
if HasComponent<Combatable>(targetEntity) {
    // Target can receive damage
}
```

---

## 5. Asset Registration Model (`ERes*` and `Res`)
Craftland Studio enforces a strict registration-first architecture:
- Static Access: Enums prefixed with `ERes` (e.g. `EResScene`, `EResPrefab`, `EResUI`, `EResCSV`, `EResSound`, `EResSprite`). The member itself **is** the asset ID.
  ```fcg
  import "EditorGenLib.fcc" as EditorLib

  SwitchScene(EResScene.MainScene)
  CreateCustomUI(out var ui, player, EResUI.Wallet)
  ```
- Dynamic Access: Enums prefixed with `EResKey` and the `Res` declare graph:
  ```fcg
  import "EditorGenLib.fcc" as EditorLib
  import Res from "EditorGenLib.fcc"

  var spriteID = Res.Sprite[csvKey as EResKeySprite]
  ```
- Forbidden Patterns:
  - Never pass hardcoded string names to APIs expecting asset IDs.
  - Never cast hardcoded strings to asset IDs.

