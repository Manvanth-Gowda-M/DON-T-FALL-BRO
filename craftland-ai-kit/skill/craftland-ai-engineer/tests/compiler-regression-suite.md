# Compiler Regression Suite

Authoritative automated regression suite testing `fccompile.exe` and static analysis rules.

---

## 1. Test Invocations

### Test 1: Baseline Project Compilation
Tests the existing production codebase:
```powershell
& "C:\Users\appum\AppData\Local\Programs\Craftland Studio\resources\LocalData\Utilities\UGCLanguage\release\fccompile.exe" -i Assets -m -agent antigravity -session test-baseline
```
Expected: Exit code `0` (Success).

### Test 2: Isolated Valid Test Case
Tests an isolated script in `craftland-ai-engineer/tests/compiler-tests/valid/`:
```powershell
& "C:\Users\appum\AppData\Local\Programs\Craftland Studio\resources\LocalData\Utilities\UGCLanguage\release\fccompile.exe" -i "craftland-ai-engineer/tests/compiler-tests/valid" -m -agent antigravity -session test-valid
```
Expected: Exit code `0` (Success).

### Test 3: Deliberate Syntax Error Diagnosis
Tests a script with an illegal `var` in graph body and constructor vector syntax:
```powershell
& "C:\Users\appum\AppData\Local\Programs\Craftland Studio\resources\LocalData\Utilities\UGCLanguage\release\fccompile.exe" -i "craftland-ai-engineer/tests/compiler-tests/invalid" -m -agent antigravity -session test-invalid
```
Expected: Exit code `1` (Failure) with diagnostic locations.

