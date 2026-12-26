# Workflow: Complete Game Mode Development

A comprehensive architectural workflow for developing end-to-end Free Fire Craftland game modes (Deathmatch, Pet Stealing, Race, Survival, Objective Control, Tower Defense).

---

## 1. Game Mode Architecture Blueprint

Every complete Craftland game mode is composed of 7 standardized layers:

```
┌────────────────────────────────────────────────────────┐
│                   1. Config Layer                      │
│       (CSV Data, Global Settings, Static Singletons)   │
└───────────────────────────┬────────────────────────────┘
                            │
┌───────────────────────────▼────────────────────────────┐
│                2. Game State & Round Manager           │
│       (Round Flow, Timers, Win/Loss Conditions)        │
└───────────────────────────┬────────────────────────────┘
                            │
┌───────────────────────────▼────────────────────────────┐
│                3. Player Lifecycle Manager             │
│      (Spawning, Teams, Loadout, Respawn, Stats)        │
└───────────────────────────┬────────────────────────────┘
                            │
┌───────────────────────────▼────────────────────────────┐
│                4. Gameplay Mechanics Core              │
│       (Objectives, Combat, Scoring, Interactions)      │
└───────────────────────────┬────────────────────────────┘
                            │
┌───────────────────────────▼────────────────────────────┐
│             5. Spatial & Environmental World           │
│      (Trigger Zones, Laser Walls, Hazards, Waypoints)  │
└───────────────────────────┬────────────────────────────┘
                            │
┌───────────────────────────▼────────────────────────────┐
│                6. HUD & Client Presentation            │
│       (Scoreboards, Timers, Prompts, Buttons)          │
└───────────────────────────┬────────────────────────────┘
                            │
┌───────────────────────────▼────────────────────────────┐
│               7. Persistence & Progression             │
│       (Databases, Rebirths, Player Saved Data)         │
└────────────────────────────────────────────────────────┘
```

---

## 2. Step-by-Step Game Mode Implementation Guide

### Phase 1: Data Model & Configurations
1. Define game tuning parameters in a CSV file (`Assets/CSV/game_config.csv`).
2. Register the CSV in Craftland Studio to produce `EResCSV.<ConfigName>`.
3. Create a `static graph ConfigManager` to parse and cache table values at startup.

### Phase 2: Round & Match State Manager
1. Define match states: `WaitingForPlayers`, `Countdown`, `InRound`, `RoundEnd`, `MatchOver`.
2. Manage round countdowns with an asynchronous loop:
   ```fcg
   async func RunRoundTimer(durationSeconds int) {
       var remaining = durationSeconds
       while remaining > 0 && _MatchState == MatchState.InRound {
           wait WaitForMillisecond(1000)
           remaining--
           UpdateRoundTimerHUD(remaining)
       }
       if _MatchState == MatchState.InRound {
           OnRoundTimeExpired()
       }
   }
   ```
3. Evaluate score thresholds and win conditions.

### Phase 3: Player Management & Spawning
1. Listen to `event OnPlayerJoin(player entity<Player>)` and assign team/role.
2. Position players at registered spawn points via `TeleportPlayer()`.
3. Manage loadouts and initialize player health/speed states.

### Phase 4: Objectives & Interactive Triggers
1. Create trigger scripts implementing `event OnTriggerEnter(target entity<Entity>)`.
2. Check player affiliation and award objective points.
3. Use `DispatchEventToEntity()` to notify the central Game Manager.

### Phase 5: Client HUD Integration
1. Implement client-side `[platform_client]` HUD scripts.
2. Instantiate registered UI via `CreateCustomUIClient()`.
3. Bind button interactions to `func OnButtonClicked(button, player)`.
4. Refresh labels (timer, score, announcements) in response to server events.

### Phase 6: Full Compiler Validation
1. Compile the entire game mode using `fccompile.exe -i Assets -agent <model> -session <id>`.
2. Verify all references, enums, and types resolve cleanly.
3. Test in Craftland Studio editor.

