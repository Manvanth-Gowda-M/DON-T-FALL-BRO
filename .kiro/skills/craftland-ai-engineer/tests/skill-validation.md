# Skill Validation Specification

Defines testing protocols to ensure both **Google Antigravity IDE** and **Kiro CLI** correctly discover and execute the `craftland-ai-engineer` skill.

---

## 1. Skill Discovery Criteria
- **Antigravity IDE**:
  - Path: `.agents/skills/craftland-ai-engineer/SKILL.md`
  - Valid YAML frontmatter with `name: craftland-ai-engineer` and descriptive triggers.
  - Automatically activates on FCG-related prompts or explicit `/craftland-ai-engineer` references.
- **Kiro CLI**:
  - Path: `.kiro/skills/craftland-ai-engineer/SKILL.md`
  - Steering config: `.kiro/steering/craftland.md`
  - Identical frontmatter and knowledge references.

---

## 2. Functional Test Scenarios

### Scenario 1: Code Explanation
- Input: An existing production `.fcg` file (`CollectZoneTrigger.fcg`).
- Expectation: Explains `OnTriggerEnter`, `PlayerStateController` dependency, `ActionController` request, and client/server boundaries without altering code.

### Scenario 2: Code Generation
- Input: Request to generate a speed boost pickup trigger.
- Expectation: Generates valid FCG using `Physics.fcc`, `Player.fcc`, `HasComponent<Player>`, `Vector3`, and compiles with zero errors.

### Scenario 3: Error Diagnosis & Smallest Fix
- Input: A script with an invalid constructor `Vector3(0, 5, 0)` and `var` in graph body.
- Expectation: Diagnoses both errors, references `knowledge/FCG_SYNTAX.md`, applies exact fix to `Vector3{0, 5, 0}` and removes `var`.

### Scenario 4: Non-Destructive Operation
- Expectation: The original Steal A Pet template files under `Assets/` remain unchanged.

