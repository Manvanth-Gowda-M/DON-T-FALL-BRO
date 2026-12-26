# Craftland Game Architecture & Design Patterns

Extracted from thorough analysis of over 40 production `.fcg` scripts from the Free Fire Craftland engine.

---

## 1. Architectural Philosophy
Free Fire Craftland Code (FCG) architecture follows an **Entity-Component-System (ECS) with Event-Driven Services** architecture:
- **State** lives in components attached to entities, or within singleton `static graph` instances.
- **Logic** is executed in reaction to engine lifecycle events, trigger volumes, UI interactions, or inter-script RPC events.
- **Client/Server Partitioning** guarantees authoritative game state on the server while offloading UI rendering and local VFX/SFX to clients.

---

## 2. Core Architectural Patterns

### 2.1 The Singleton Config Pattern (`static graph`)
Data-driven games store balancing parameters in CSV sheets. Singletons load and cache these at startup.

**Pattern Template:**
```fcg
import "CSVData.fcc" as CSVData
import "EditorGenLib.fcc" as EditorLib

static graph GameBalanceConfig {
    HEADER_ROW int = 1
    DATA_ROW int = 2

    _PlayerBaseSpeed float = 6.0
    _MaxHealth int = 100

    event OnAwake() {
        LoadConfigs()
    }

    func LoadConfigs() {
        // ReadCSVCellByName returns object; cast to concrete type
        _PlayerBaseSpeed = ReadCSVCellByName(EResCSV.GameBalance, DATA_ROW, "BaseSpeed") as float
        _MaxHealth = ReadCSVCellByName(EResCSV.GameBalance, DATA_ROW, "MaxHealth") as int
    }

    func GetPlayerBaseSpeed() float {
        return _PlayerBaseSpeed
    }

    func GetMaxHealth() int {
        return _MaxHealth
    }
}
```

---

### 2.2 The Action Controller / RPC Pattern (Client-to-Server)
To prevent cheating and race conditions, client requests route through a central `ActionController` that validates cooldowns, database readiness, and dispatches server-side events.

**Pattern Template:**
```fcg
import "Map.fcc" as Map
import "StdLibrary.fcc" as StdLib
import "EditorGenLib.fcc" as EditorLib

static graph ActionController {
    ACTION_COOLDOWN_MS int = 500
    _RegisteredActions Map<string, bool> = Map<string, bool>{}
    _LastActionTimestamp Map<UUID, int> = Map<UUID, int>{}

    func RegisterAction(actionType string) {
        _RegisteredActions[actionType] = true
    }

    func RequestAction(playerUID UUID, actionType string, payload Map<object, object>) {
        if !_RegisteredActions[actionType] {
            return
        }

        var now = GetServerTimestamp()
        if Map.ContainKey(_LastActionTimestamp, playerUID) && (now - _LastActionTimestamp[playerUID] < ACTION_COOLDOWN_MS) {
            return // Rate limited
        }

        _LastActionTimestamp[playerUID] = now
        DispatchEventToEntity(OnExecuteAction, globalEntity, PlatformType.Server, List<object>{playerUID, actionType, payload})
    }
}
```

---

### 2.3 The State Machine Pattern (FSM)
Used for tracking state transitions (e.g. `Idle`, `InCombat`, `Stunned`, `Reviving`) with transition validation and timer debouncing.

**Pattern Template:**
```fcg
import "Map.fcc" as Map
import "StdLibrary.fcc" as StdLib

enum CharacterState {
    Idle = 0
    Moving = 1
    Stunned = 2
    Invulnerable = 3
}

static graph CharacterStateManager {
    _States Map<UUID, CharacterState> = Map<UUID, CharacterState>{}

    func GetState(playerUID UUID) CharacterState {
        if !Map.ContainKey(_States, playerUID) {
            _States[playerUID] = CharacterState.Idle
        }
        return _States[playerUID]
    }

    async func ApplyStun(playerUID UUID, durationMs int) {
        var previousState = GetState(playerUID)
        if previousState == CharacterState.Invulnerable {
            return // Cannot stun invulnerable character
        }

        _States[playerUID] = CharacterState.Stunned
        wait WaitForMillisecond(durationMs)
        
        // Return to Idle if still stunned
        if _States[playerUID] == CharacterState.Stunned {
            _States[playerUID] = CharacterState.Idle
        }
    }
}
```

---

### 2.4 The Interactive World Trigger Pattern
Attached to world volumes (doors, collectibles, checkpoints, hazards).

**Pattern Template:**
```fcg
import "Physics.fcc" as Physics
import "Player.fcc" as Player
import "StdLibrary.fcc" as StdLib
import "EditorGenLib.fcc" as EditorLib

graph CheckpointTrigger {
    _ActivatedPlayers Map<UUID, bool> = Map<UUID, bool>{}

    event OnTriggerEnter(target entity<Entity>) {
        if !HasComponent<Player>(target) {
            return
        }

        var player = target as entity<Player>
        var uid = player<Player>.UserUID

        if !Map.ContainKey(_ActivatedPlayers, uid) || !_ActivatedPlayers[uid] {
            _ActivatedPlayers[uid] = true
            OnPlayerReachedCheckpoint(player)
        }
    }

    func OnPlayerReachedCheckpoint(player entity<Player>) {
        // Send checkpoint arrival notification or reward
    }
}
```

---

### 2.5 The HUD Controller Pattern
Manages custom UI creation, widget references via `Res`, depth stacking, and button callbacks.

**Pattern Template:**
```fcg
import "Hud.fcc" as Hud
import "Player.fcc" as Player
import "StdLibrary.fcc" as StdLib
import "EditorGenLib.fcc" as EditorLib
import Res from "EditorGenLib.fcc"

[platform_client]
graph PlayerHUDController {
    _UIEntity entity<CustomUI>
    _ScoreText entity<UIWidgetLabel>
    _ActionBtn entity<UIWidgetButton>

    event OnAwake() {
        InitHUD()
    }

    func InitHUD() {
        if _UIEntity != nil {
            return
        }

        CreateCustomUI(out var ui, thisEntity<Player>, EResUI.GameHUD)
        _UIEntity = ui
        _UIEntity<CustomUI>.Depth = HudDepth.Normal

        // Retrieve widgets using registered Res map
        _ScoreText = GetWidgetFromCustomUI(thisEntity<Player>, _UIEntity, Res.GameHUD[EResKeyGameHUD.ScoreText]) as entity<UIWidgetLabel>
        _ActionBtn = GetWidgetFromCustomUI(thisEntity<Player>, _UIEntity, Res.GameHUD[EResKeyGameHUD.ActionButton]) as entity<UIWidgetButton>
    }

    func UpdateScoreDisplay(score int) {
        if _ScoreText != nil {
            SetWidgetText(_ScoreText, "Score: " + (score as string))
        }
    }

    func OnActionButtonClicked(button entity<UIWidgetButton>, player entity<Player>) {
        // Handle button click
    }
}
```

---

### 2.6 The Timer Debounce / Cancellation Key Pattern
Asynchronous routines (like laser wall timers or countdowns) can overlap. An incrementing integer key (`_CurrentTimerKey`) detects and drops stale asynchronous executions.

**Pattern Template:**
```fcg
graph TimedGateHandler {
    _IsOpen bool = false
    _TimerKey int = 0

    func TriggerOpen(durationSeconds int) {
        _TimerKey++
        var localKey = _TimerKey
        start OpenRoutine(localKey, durationSeconds)
    }

    async func OpenRoutine(key int, durationSeconds int) {
        _IsOpen = true
        SetGateVisual(true)

        wait WaitForMillisecond(durationSeconds * 1000)

        // Stale check: if another call triggered since, drop execution
        if _TimerKey != key {
            return
        }

        _IsOpen = false
        SetGateVisual(false)
    }

    func SetGateVisual(isOpen bool) {
        // Visual updates
    }
}
```

