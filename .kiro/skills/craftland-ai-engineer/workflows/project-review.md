# Workflow: Craftland Project Review

Use this workflow to perform an architectural review of a Free Fire Craftland project.

---

## 1. Project Health & Architecture Review Checklist

### 1.1 Directory Structure & Organization
- Are scripts organized logically under `Assets/Scripts/` (`Configs/`, `Manager/`, `HUDs/`, `Player/`, `Utils/`)?
- Are singletons declared as `static graph`?
- Are entity scripts declared as `graph`?

### 1.2 Asset Registration Compliance
- Check for "registration smells": Any raw string literal used to reference an asset or scene.
- Ensure all prefabs, scenes, HUDs, and CSVs use `ERes*` enums generated in `Temp/UGCLanguage/editorGen/EditorGenLib.fcc`.

### 1.3 Client / Server Isolation
- Verify that UI widget operations are marked `[platform_client]` or executed on client entity handlers.
- Verify that core economy, combat damage, and database operations are authoritative on the server.

### 1.4 Code Cleanliness & Compilation
- Run full compiler validation across the project:
  ```powershell
  fccompile.exe -i Assets -agent <model> -session <session-id>
  ```
- Verify 0 errors and 0 warnings.
- Report project summary, health score, and actionable recommendations.

