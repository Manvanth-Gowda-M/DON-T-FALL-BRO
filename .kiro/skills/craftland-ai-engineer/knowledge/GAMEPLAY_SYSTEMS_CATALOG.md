# Craftland Gameplay Systems Catalog

Comprehensive mapping of Free Fire Craftland game systems, categorized by development domain and verified against installed toolchain headers and compiler diagnostics.

---

## Status Legend
- **[VERIFIED]**: Tested against official `.fcc` interfaces, verified compiler syntax, or production codebase implementations. Fully supported in FCG.
- **[PARTIALLY VERIFIED]**: Supported in the platform, but requires external editor setup (e.g. Craftland Studio visual tools, asset registration, scene mounting, or behavior tree authoring).
- **[UNKNOWN / UNSUPPORTED]**: Not supported or proprietary internal implementation; must not be claimed by AI agents.

---

## 1. Map & Spatial Systems

| System / Feature | Status | Details & Governing APIs |
|---|---|---|
| Trigger Zones & Colliders | **[VERIFIED]** | `Physics.fcc`: `OnTriggerEnter`, `OnTriggerLeave`, `OnCollisionEnter`, `OnCollisionExit`. |
| Raycasting (Single & Multi) | **[VERIFIED]** | `Physics.fcc`: `SingleRaycast`, `MultiRaycast`. Supports layer masks and trigger filtering. |
| Volume Queries | **[VERIFIED]** | `Physics.fcc`: `BoxCast`, `SphereCast`, `CapsuleCast`, `BoxOverlap`, `SphereOverlap`. |
| Scene Switching | **[VERIFIED]** | `EditorGenLib.fcc`: `SwitchScene(EResScene.TargetScene)`. Must use registered scene enum. |
| Scene Entity Access | **[VERIFIED]** | Registered scene entities exposed as `EResScene<SceneName>.<EntityName>`. |
| Dynamic Procedural Map Generation | **[PARTIALLY VERIFIED]** | Dynamic prefab instantiation is supported via `Items.fcc` / `LevelObject.fcc`, but requires registered prefabs. |

---

## 2. Player & Character Systems

| System / Feature | Status | Details & Governing APIs |
|---|---|---|
| Player Lifecycle & Discovery | **[VERIFIED]** | `Player.fcc`: `GetAllPlayers()`, `GetPlayerByUID(UUID)`, `event OnPlayerJoin`, `event OnPlayerQuit`. |
| Character Movement & Teleport | **[VERIFIED]** | `Player.fcc`: `TeleportPlayer()`, `Physics.fcc`: `TeleportCCT()`, `AddMovementEffect()`. |
| Character Pose & Movement Events | **[VERIFIED]** | `Player.fcc`: `event OnJump()`, `event OnCrouch()`, `event OnSprint()`, `event OnMove(pose)`. |
| Camera Configuration | **[VERIFIED]** | `Camera.fcc`: `SetCameraFieldOfView()`, `SetCameraFollowTarget()`, `SetCameraOffset()`. |
| Avatar & Pet Skills | **[VERIFIED]** | `Player.fcc`: `event OnUseAvatarSkill(skill SkillID)`, `event OnUsePetSkill(petID int)`. |
| Custom Skeletal Rigs | **[PARTIALLY VERIFIED]** | Handled in Craftland Studio editor (`UGC_Cos_Artist_Rig`); scripts control animations via `Animation.fcc`. |

---

## 3. Combat & Health Systems

| System / Feature | Status | Details & Governing APIs |
|---|---|---|
| Damage Dealing & Receiving | **[VERIFIED]** | `Combat.fcc`: `DealDamage()`, `event OnTakeDamage()`, `event OnDealDamage()`. |
| Knockdown & Elimination Flow | **[VERIFIED]** | `Combat.fcc`: `event OnPlayerBeKnockedDown()`, `event OnPlayerDead()`, `event OnEliminated()`. |
| Assist Tracking | **[VERIFIED]** | `Combat.fcc`: `event OnPlayerAssist()`, `event OnAssist()`. |
| Spawn & Revival Mechanics | **[VERIFIED]** | `Combat.fcc`: `event OnPlayerRevivedInSpawnPos()`, `Player.fcc`: `event OnPlayerRevived()`. |
| Weapon Damage Interception | **[VERIFIED]** | `Combat.fcc`: `event OnWeaponDealDamage()`, `event OnWeaponTakeDamage()`. |

---

## 4. UI & HUD Systems

| System / Feature | Status | Details & Governing APIs |
|---|---|---|
| Custom UI Creation & Stacking | **[VERIFIED]** | `Hud.fcc`: `CreateCustomUI()`, `CreateCustomUIClient()`, `DestroyCustomUI()`, `HudDepth`. |
| Widget Property Modification | **[VERIFIED]** | `Hud.fcc`: `SetWidgetText()`, `SetWidgetVisible()`, `SetWidgetColor()`, `SetWidgetImage()`. |
| Button Click Binding | **[VERIFIED]** | `UIWidgetButton`: callback `func OnButtonClicked(button entity<UIWidgetButton>, player entity<Player>)`. |
| Dynamic Registration Key Access | **[VERIFIED]** | `Res.<UIName>[EResKey<UIName>.<WidgetName>]` dynamic widget mapping. |
| Custom HTML / CSS WebViews in UGC | **[UNKNOWN / UNSUPPORTED]** | Free Fire Craftland HUDs are native UI widgets; web browser views are unsupported. |

---

## 5. Animation & Motion Systems

| System / Feature | Status | Details & Governing APIs |
|---|---|---|
| Bezier Curve Easing | **[VERIFIED]** | `Playable.fcc`: `CreateCurve(List<float>{x1,y1,x2,y2})`, `SampleOnCurve()`. |
| Property Tweens | **[VERIFIED]** | `Playable.fcc`: `CreateTween()`, `CreateSelfRelative()`, `TweenStyle` (`Once`, `Loop`, `PingPong`). |
| Waypoint Path Motion | **[VERIFIED]** | `Playable.fcc`: `CreateAlongPathMotion()`. |
| Skeletal Clip Animation | **[VERIFIED]** | `Animation.fcc`: `PlayAnimation()`, `StopAnimation()`, `PauseAnimation()`, `ResumeAnimation()`. |
| Timeline Sequences (.pfm) | **[PARTIALLY VERIFIED]** | Performance / Timeline tracks are authored in Craftland Studio editor and triggered via FCG. |

---

## 6. Game Mode & Round Management Systems

| System / Feature | Status | Details & Governing APIs |
|---|---|---|
| Scoreboards & Leaderboards | **[VERIFIED]** | Supported through `GlobalLeaderboard.fcg` custom manager pattern or `GameResult.fcc`. |
| Round Timers & Countdowns | **[VERIFIED]** | Handled via asynchronous loops (`wait WaitForMillisecond()`, `GetServerTimestamp()`). |
| Custom Win/Loss Evaluation | **[VERIFIED]** | `GameResult.fcc`: `SetGameResult()`, custom win condition triggers. |
| Behavior Trees (.xbt) | **[PARTIALLY VERIFIED]** | `BehaviourTree.fcc`: Nodes authored in editor; execution hooked into FCG scripts. |
| Offline / Save Game Persistence | **[VERIFIED]** | `Database.fcc`: `SetPlayerData()`, `GetPlayerData()`, `ReadFromDataStoreSteady()`. |

---

## 7. Unsupported / Prohibited Capabilities

| Feature | Status | Reason & Guardrail |
|---|---|---|
| Raw TCP / UDP Sockets | **[UNKNOWN / UNSUPPORTED]** | FCG is a secure, sandboxed scripting language. All communication is via RPC events. |
| Direct Windows File System Access | **[UNKNOWN / UNSUPPORTED]** | FCG runs inside the Free Fire game engine; file I/O is restricted to CSV tables and Database APIs. |
| Unmanaged Pointers & C Foreign Calls | **[UNKNOWN / UNSUPPORTED]** | Memory is managed by the UGC engine. No unsafe code or pointer arithmetic exists. |
| Hardcoded Asset String Bypasses | **[PROHIBITED]** | Passing display names as strings directly to asset parameters bypasses the compiler registry and is rejected. |

