# Workflow: Optimize FCG Code

Use this workflow to optimize performance, memory efficiency, and maintainability in Craftland FCG scripts without breaking gameplay behavior.

---

## 1. Performance Bottlenecks & Audit Checklist

### 1.1 Redundant CSV / Data Queries
- **Anti-pattern**: Calling `ReadCSVCellByName` inside an event loop, frame update, or repeated trigger.
- **Optimization**: Read CSV values once inside `event OnAwake()` or singleton initialization and cache in graph fields.

### 1.2 Unbounded Map & List Growth (Memory Leaks)
- **Anti-pattern**: Inserting player entries into tracking maps (`_PlayerState[uid] = state`) without cleaning up on disconnect.
- **Optimization**: Listen for `event OnPlayerQuit(player entity<Player>)` and remove disconnected player keys using `Map.Remove()`.

### 1.3 Asynchronous Overlap & Stale Routine Leaks
- **Anti-pattern**: Multiple triggers invoking `start AsyncRoutine()` concurrently, causing multiple timer loops fighting over the same entity state.
- **Optimization**: Introduce an incrementing `_TimerKey int` debounce check:
  ```fcg
  _TimerKey++
  var currentKey = _TimerKey
  start Routine(currentKey)
  // Inside Routine:
  wait WaitForMillisecond(delay)
  if _TimerKey != currentKey { return } // drop stale
  ```

### 1.4 Raycast & Overlap Frequency
- **Anti-pattern**: Running expensive `MultiRaycast` or `SphereOverlap` calls every tick with large radii.
- **Optimization**: Narrow the layer mask (`layerMask List<int>`), reduce query frequency, and rely on passive trigger volumes (`OnTriggerEnter`) wherever possible.

---

## 2. Refactoring Guidelines
1. **Never change game behavior**: Changes must be semantically identical.
2. **Preserve naming conventions**: Keep uppercase constants and descriptive variable names.
3. **Verify compilation**: Run `fccompile.exe -i Assets -agent <model> -session <id>` after any optimization.

