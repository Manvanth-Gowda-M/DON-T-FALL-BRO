# FCG API Reference (Standard Libraries)

Extracted and verified directly from the authoritative `.fcc` interface headers in `UGCLanguage/release`.

---

## 1. Math, Vector & Quaternion APIs (`Math.fcc`)

Import: `import "Math.fcc" as Math`

### Vector2 Functions
- `Vector2Distance(valueA Vector2, valueB Vector2) float`: Distance between two 2D points.
- `Vector2Magnitude(value Vector2) float`: Length/magnitude of a 2D vector.
- `Vector2Normalize(value Vector2) Vector2`: Unit vector in the same direction.
- `Vector2Dot(valueA Vector2, valueB Vector2) float`: Dot product.
- `Vector2Angle(valueA Vector2, valueB Vector2) float`: Angle between two vectors (0 to 180 deg).
- `Vector2Reflect(direction Vector2, normal Vector2) Vector2`: Reflect 2D vector across normal.

### Vector3 Functions
- `Vector3Distance(valueA Vector3, valueB Vector3) float`: Distance between two 3D points.
- `Vector3Magnitude(value Vector3) float`: Length of 3D vector.
- `Vector3Normalize(value Vector3) Vector3`: Unit vector in the same direction.
- `Vector3Dot(valueA Vector3, valueB Vector3) float`: Dot product.
- `Vector3Cross(valueA Vector3, valueB Vector3) Vector3`: Cross product.
- `Vector3Angle(valueA Vector3, valueB Vector3) float`: Angle between two 3D vectors.
- `Vector3Reflect(direction Vector3, normal Vector3) Vector3`: Reflect 3D vector across surface normal.
- `Vector3Lerp(valueA Vector3, valueB Vector3, valueT float) Vector3`: Linear interpolation.
- `SetXClient(vector Vector3, x float) Vector3`: Returns vector with X modified.
- `SetYClient(vector Vector3, y float) Vector3`: Returns vector with Y modified.
- `SetZClient(vector Vector3, z float) Vector3`: Returns vector with Z modified.

### Quaternion Functions
- `EulerAngleToQuaternion(value Vector3) Quaternion`: Convert Euler rotation (YXZ order) to quaternion.
- `QuaternionToEulerAngle(value Quaternion) Vector3`: Convert quaternion to Euler angles.
- `AxisAngleToQuaternion(axis Vector3, angle float) Quaternion`: Rotation around an axis.
- `QuaternionToAxisAngle(value Quaternion, out var axis Vector3, out var angle float)`: Extract axis and angle.
- `MultiplyQuaternion(valueA Quaternion, valueB Quaternion) Quaternion`: Combine two rotations (A then B).
- `LookRotation(forward Vector3, upward Vector3) Quaternion`: Rotation facing forward with upward alignment.
- `SlerpQuaternion(valueA Quaternion, valueB Quaternion, valueT float) Quaternion`: Spherical interpolation.

---

## 2. Bezier Curves & Tweening (`Playable.fcc`, `StdLibrary.fcc`)

Imports:
```fcg
import "StdLibrary.fcc" as StdLib
import "Playable.fcc" as Playable
```

### Types & Enums
- `BezierCurve`: Curve object holding control points.
- `enum TweenStyle`:
  - `Once = 1`
  - `Loop = 2`
  - `PingPong = 3`

### Curve Creation & Sampling
- `CreateCurve(curve List<float>) BezierCurve`: Creates a Bezier curve from 4 control point values `[x1, y1, x2, y2]`. Replaces deprecated `CreateTweenCurve`.
- `SampleOnCurve(curve BezierCurve, samplePoint float) float`: Evaluates curve at normalized time `t` (0.0 to 1.0).
- `GetResultFromCurve(valueType Type, srcValue object, destVal object, curve BezierCurve, samplePoint float) object`: Interpolates a value between src and dest along curve.

### Tweens & Motion
- `CreateTween(target entity<Entity>, property Property, srcVal object, destVal object, style TweenStyle, curve BezierCurve, duration float, out var createdEntity entity<Tween>, autoPlay bool)`: Creates property tween.
- `CreateSelfRelative(target entity<Entity>, property Property, delta object, curve BezierCurve, style TweenStyle, duration float, out var createdEntity entity<SelfRelative>, autoPlay bool)`: Relative delta tween.
- `CreateAlongPathMotion(targetEntity entity<Entity>, path entity<CustomCurvePath>, style TweenStyle, speed float, tangentFacing bool, out var createdEntity entity<AlongPathMotion>, autoPlay bool)`: Path motion along a curve waypoint path.

---

## 3. Animation APIs (`Animation.fcc`)

Import: `import "Animation.fcc" as Animation`

### Functions
- `PlayAnimation(target entity<AnimationControllerAttachable>, state string, playSpeed float, loopType LoopType)`
- `StopAnimation(target entity<AnimationControllerAttachable>, state string)`
- `PauseAnimation(target entity<AnimationControllerAttachable>, bodyIndexes List<int>)`
- `ResumeAnimation(target entity<AnimationControllerAttachable>, bodyIndexes List<int>)`
- `ResetAnimation(target entity<AnimationControllerAttachable>, bodyIndexes List<int>)`
- `PlayPlayerdataAnimationByController(player entity<Player>, state string, playSpeed float, loopType LoopType)`
- `StopPlayerdataAnimationByController(player entity<Player>, bodyIndexes List<int>)`

---

## 4. Physics, Collision & Movement (`Physics.fcc`)

Import: `import "Physics.fcc" as Physics`

### Raycasting & Volume Overlaps
- `SingleRaycast(startPosition Vector3, direction Vector3, distance float, layerMask List<int>, includeTrigger bool, out var hitEntity entity<Entity>, out var hitPosition Vector3, out var hitDistance float, out var hitNormal Vector3)`
- `MultiRaycast(startPosition Vector3, direction Vector3, distance float, layerMask List<int>, includeTrigger bool, out var hitEntities List<entity<Entity>>, out var hitPoints List<Vector3>, out var hitDistances List<float>, out var hitNormals List<Vector3>)`
- `BoxCast(halfExtents Vector3, center Vector3, rotation Vector3, direction Vector3, maxDistance float, layerMask List<int>, includeTrigger bool, out var hitEntities List<entity<Entity>>)`
- `SphereCast(radius float, center Vector3, direction Vector3, maxDistance float, layerMask List<int>, includeTrigger bool, out var hitEntities List<entity<Entity>>)`
- `BoxOverlap(halfExtents Vector3, center Vector3, rotation Vector3, layerMask List<int>, includeTrigger bool, out var hitEntities List<entity<Entity>>)`
- `SphereOverlap(radius float, center Vector3, layerMask List<int>, includeTrigger bool, out var hitEntities List<entity<Entity>>)`

### Rigidbody & Forces
- `AddForce(target PhysicalObject, force Vector3, forceMode ForceType)`
- `AddForceAtPosition(target entity<Rigidbody>, force Vector3, position Vector3, forceMode ForceType)`
- `AddTorque(target entity<Rigidbody>, torque Vector3, forceMode ForceType)`
- `MovePosition(target entity<Rigidbody>, position Vector3)`
- `MoveRotation(target entity<Rigidbody>, position Quaternion)`

### Character Controller
- `TeleportCCT(target entity<CharacterController>, position Vector3)`
- `AddMovementEffect(target entity<Entity>, velocity Vector3, acceleration Vector3, duration float, damping float, blendMode int, flags int) int`

### Collision Events
- `event OnCollisionEnter(collidedEntity entity<Entity>)`
- `event OnCollisionExit(collidedEntity entity<Entity>)`
- `event OnTriggerEnter(target entity<Entity>)`
- `event OnTriggerLeave(target entity<Entity>)`

---

## 5. Player & Gameplay (`Player.fcc`, `Combat.fcc`)

Imports:
```fcg
import "Player.fcc" as Player
import "Combat.fcc" as Combat
```

### Player Functions & Events
- `GetAllPlayers() List<entity<Player>>`: Returns list of all active players.
- `GetPlayerByUID(uid UUID) entity<Player>`: Looks up player by unique user ID.
- `TeleportPlayer(player entity<Player>, position Vector3, yaw float)`: Teleports player.
- `event OnPlayerJoin(player entity<Player>)`: Triggered when player connects.
- `event OnPlayerQuit(player entity<Player>)`: Triggered when player leaves.
- `event OnJump()`: Local player jump event.
- `event OnCrouch()`, `event OnSprint()`, `event OnMove(pose PlayerPoseType)`, `event OnIdle(pose PlayerPoseType)`

### Combat Functions & Events
- `DealDamage(attacker entity<Entity>, target entity<Entity>, damage int, damageType DamageType, damagedBodyPart DamagedBodyPartType)`
- `event OnTakeDamage(attacker entity<Entity>, damageType DamageType, damage int, damagedBodyPart DamagedBodyPartType)`
- `event OnDealDamage(target entity<Entity>, damageType DamageType, damage int, damagedBodyPart DamagedBodyPartType)`
- `event OnPlayerDead(player entity<Player>)`
- `event OnPlayerRevivedInSpawnPos(player entity<Player>)`

---

## 6. HUD & Custom UI APIs (`Hud.fcc`)

Import: `import "Hud.fcc" as Hud`

### UI Creation & Widgets
- `CreateCustomUI(out var uiEntity entity<Entity>, player entity<Player>, assetID CustomUIAssetID)`: Creates UI on server/client.
- `CreateCustomUIClient(out var uiEntity entity<Entity>, assetID CustomUIAssetID)`: Client-side UI creation.
- `DestroyCustomUI(player entity<Player>, uiEntity entity<Entity>)`
- `GetWidgetFromCustomUI(player entity<Player>, uiEntity entity<Entity>, widgetID CustomUIWidgetID) entity<UIWidget>`: Locates registered widget.
- `SetWidgetVisible(widget entity<UIWidget>, visible bool)`
- `SetWidgetText(widget entity<UIWidgetText>, text string)`
- `SetWidgetColor(widget entity<UIWidget>, color Color)`
- Button callback signature: `func OnButtonClicked(button entity<UIWidgetButton>, player entity<Player>)`

---

## 7. Data Storage & CSV Data (`CSVData.fcc`, `Database.fcc`)

Imports:
```fcg
import "CSVData.fcc" as CSVData
import "Database.fcc" as Database
```

### CSV Reading
- `ReadCSVCellByName(csvID CsvID, row int, columnName string) object`: Reads cell by row and column name. Must cast result (`as int`, `as float`, `as string`).
- `ReadCSVCellByIndex(csvID CsvID, row int, col int) object`: Reads cell by row and col index.
- `GetCSVRowCount(csvID CsvID) int`: Number of rows in table.

### Persistent Database
- `SetPlayerData(player entity<Player>, key string, value object)`
- `GetPlayerData(player entity<Player>, key string) object`

