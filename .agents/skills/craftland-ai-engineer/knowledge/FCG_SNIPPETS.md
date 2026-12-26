# FCG Code Snippets Reference

Snippets provided by the `craftLandstudio.ffugclanguage` extension and standard UGC development patterns.

---

## 1. Extension Built-in Snippets

The official VS Code extension (`craftLandstudio.ffugclanguage`) contributes standard snippet triggers:

### 1.1 Bezier Curve Easing Snippets

These snippets construct a cubic Bezier curve object using 4 control points: `[x1, y1, x2, y2]`.

#### `bezierLinear`
Linear constant-speed curve (no acceleration/deceleration).
```fcg
var curve = CreateCurve(List<float>{0.0, 0.0, 1.0, 1.0})
```

#### `bezierEase`
Standard smooth start and smooth end.
```fcg
var curve = CreateCurve(List<float>{0.25, 0.1, 0.25, 1.0})
```

#### `bezierEaseIn`
Slow start, accelerating towards the end.
```fcg
var curve = CreateCurve(List<float>{0.42, 0.0, 1.0, 1.0})
```

#### `bezierEaseOut`
Fast start, decelerating towards the end.
```fcg
var curve = CreateCurve(List<float>{0.0, 0.0, 0.58, 1.0})
```

#### `bezierEaseBoth` (EaseInOut)
Gradual acceleration and deceleration at both boundaries.
```fcg
var curve = CreateCurve(List<float>{0.42, 0.0, 0.58, 1.0})
```

---

### 1.2 Vector & Quaternion Snippets

#### `vector2Value`
```fcg
Vector2{${1:0.0}, ${2:0.0}}
```

#### `vector3Value`
```fcg
Vector3{${1:0.0}, ${2:0.0}, ${3:0.0}}
```

#### `quaternionValue`
Identity rotation or specified orientation:
```fcg
Quaternion{${1:0.0}, ${2:0.0}, ${3:0.0}, ${4:1.0}}
```

---

## 2. Common Gameplay Idiom Snippets

### 2.1 Standard Script Skeleton
```fcg
import "StdLibrary.fcc" as StdLib
import "EditorGenLib.fcc" as EditorLib

graph ${1:MyGameplayGraph} {
    _Owner entity<Player>

    event OnAwake() {
        // Initialization
    }
}
```

### 2.2 Trigger Zone Handler
```fcg
import "Physics.fcc" as Physics
import "Player.fcc" as Player
import "StdLibrary.fcc" as StdLib
import "EditorGenLib.fcc" as EditorLib

graph ${1:ZoneTrigger} {
    event OnTriggerEnter(target entity<Entity>) {
        if HasComponent<Player>(target) {
            var player = target as entity<Player>
            // Player entered trigger
        }
    }

    event OnTriggerLeave(target entity<Entity>) {
        if HasComponent<Player>(target) {
            var player = target as entity<Player>
            // Player left trigger
        }
    }
}
```

### 2.3 UI Button Click Handler
```fcg
import "Hud.fcc" as Hud
import "Player.fcc" as Player
import "StdLibrary.fcc" as StdLib
import "EditorGenLib.fcc" as EditorLib

[platform_client]
graph ${1:UIButtonController} {
    func OnButtonClicked(button entity<UIWidgetButton>, player entity<Player>) {
        // Handle UI interaction
    }
}
```

### 2.4 Property Tween Runner
```fcg
import "Playable.fcc" as Playable
import "StdLibrary.fcc" as StdLib

func StartMovementTween(target entity<Entity>, destination Vector3, duration float) {
    var curve = CreateCurve(List<float>{0.25, 0.1, 0.25, 1.0})
    var startPos = target<Transform>.Position
    CreateTween(target, typeof(Transform).Position, startPos, destination, TweenStyle.Once, curve, duration, out var tweenEntity, true)
}
```

