# Testing Guide — How to Test Every Quality Gate

> Step-by-step instructions to manually verify that every tool in the project works correctly.
> Run these after a fresh `make dev` to confirm your setup is working.

---

## Prerequisites

Make sure you've run the initial setup:

```bash
make dev       # installs deps + pre-commit hooks
cp .env.example .env
```

---

## Test 1: Commitizen Rejects a Bad Commit Message

**What we're testing:** The `commitizen` hook on the `commit-msg` stage blocks commits that don't follow the Conventional Commits format.

### Steps

```bash
# 1. Create a small change (anything will do)
echo "# test" >> README.md

# 2. Stage it
git add README.md

# 3. Try to commit with a NON-conventional message
git commit -m "updated the readme"
```

### Expected Output

```
commitizen check ................................................. Failed
- hook id: commitizen
- exit code: 14

commit validation: failed!
please enter a commit message in the commitizen format.
pattern: (?s)(build|ci|docs|feat|fix|perf|refactor|style|test|chore|revert|bump)...
```

### What to look for

- The commit is **rejected** (exit code 1).
- Commitizen prints the expected pattern showing valid prefixes.
- Your change is still staged but **not committed** (verify with `git status`).

### Clean up

```bash
git checkout -- README.md
```

---

## Test 2: Commitizen Accepts a Good Commit Message

**What we're testing:** A properly formatted Conventional Commit message passes the hook.

### Steps

```bash
# 1. Create a small change
echo "# test" >> README.md

# 2. Stage it
git add README.md

# 3. Commit with a valid conventional message
git commit -m "docs: add test comment to readme"
```

### Expected Output

```
trim trailing whitespace ............................................. Passed
fix end of files ..................................................... Passed
...
commitizen check ..................................................... Passed
[main abc1234] docs: add test comment to readme
 1 file changed, 1 insertion(+)
```

### What to look for

- Every hook shows **Passed**.
- The commit is **created** successfully.
- `git log --oneline -1` shows your message.

### Clean up

```bash
# Undo the test commit (keeps working tree clean)
git reset --hard HEAD~1
```

---

## Test 3: Interactive Commitizen Commit (`make cz`)

**What we're testing:** The interactive `cz commit` tool builds a valid commit message for you.

### Steps

```bash
# 1. Create a small change
echo "# test" >> README.md

# 2. Stage it
git add README.md

# 3. Launch the interactive commit tool
make cz
```

### Expected Output

An interactive prompt appears:

```
? Select the type of change you are committing: (Use arrow keys)
 » fix: A bug fix. Correlates with PATCH in SemVer
   feat: A new feature. Correlates with MINOR in SemVer
   docs: Documentation only changes
   style: Changes that do not affect the meaning of the code
   refactor: A code change that neither fixes a bug nor adds a feature
   perf: A code change that improves performance
   test: Adding missing or correcting existing tests
   ...
```

### What to look for

- Arrow keys let you select a commit type.
- It asks for scope (optional), description, body (optional), and breaking change (optional).
- After you fill in the prompts, it creates a properly formatted commit.
- The commit passes the commitizen hook automatically since the tool builds a valid message.

### Clean up

```bash
git reset --hard HEAD~1
```

---

## Test 4: Ruff Catches Lint Errors

**What we're testing:** Ruff detects unused imports, print statements, unsorted imports, deprecated syntax, and unused variables.

### Steps

```bash
# 1. Create a file with intentional problems
cat > src/app/api/demo_lint.py << 'EOF'
import os
import sys
import json
from typing import List

def say_hello(name):
    print("hello " + name)
    x = 42
    return None
EOF

# 2. Run Ruff lint on it
uv run ruff check src/app/api/demo_lint.py
```

### Expected Output

```
I001  Import block is un-sorted or un-formatted
F401  `os` imported but unused
F401  `sys` imported but unused
F401  `json` imported but unused
UP035 `typing.List` is deprecated, use `list` instead
F401  `typing.List` imported but unused
T201  `print` found
F841  Local variable `x` is assigned to but never used
Found 8 errors.
```

### What to look for

Each rule code means something specific:

| Code | Meaning |
|---|---|
| `I001` | Imports not sorted (isort) |
| `F401` | Imported but never used (pyflakes) |
| `UP035` | Deprecated typing syntax — use `list` not `List` (pyupgrade) |
| `T201` | `print()` call found (flake8-print) |
| `F841` | Variable assigned but never used (pyflakes) |

### Bonus: test auto-fix

```bash
# Run with --fix to see Ruff auto-fix what it can
uv run ruff check --fix src/app/api/demo_lint.py

# Check what's left (print + unused var can't be auto-fixed safely)
uv run ruff check src/app/api/demo_lint.py
```

### Clean up

```bash
rm src/app/api/demo_lint.py
```

---

## Test 5: Ruff Formats Ugly Code

**What we're testing:** Ruff formatter enforces consistent style — spacing, quotes, indentation, line wrapping.

### Steps

```bash
# 1. Create a file with terrible formatting
cat > src/app/api/demo_format.py << 'EOF'
from pydantic import BaseModel


class UserResponse(   BaseModel ):
    name:str
    age :    int
    email:          str

def build_user(name:str,age:int,email:str)->UserResponse:
    return UserResponse(name=name,age=age,email=email)

ITEMS = [  "apple",   "banana",
    "cherry","date","elderberry",
       "fig",          "grape"   ]
EOF

# 2. Check if formatting is needed (dry run)
uv run ruff format --check src/app/api/demo_format.py
```

### Expected Output (check)

```
Would reformat: src/app/api/demo_format.py
1 file would be reformatted
```

### Steps (continued)

```bash
# 3. Actually format the file
uv run ruff format src/app/api/demo_format.py

# 4. View the result
cat src/app/api/demo_format.py
```

### Expected Output (after formatting)

```python
from pydantic import BaseModel


class UserResponse(BaseModel):
    name: str
    age: int
    email: str


def build_user(name: str, age: int, email: str) -> UserResponse:
    return UserResponse(name=name, age=age, email=email)


ITEMS = ["apple", "banana", "cherry", "date", "elderberry", "fig", "grape"]
```

### What to look for

- Extra spaces around `:` and `->` are fixed.
- Cramped arguments get proper spacing.
- Multi-line list collapsed to one line (fits in 100 chars).
- Consistent double quotes.
- Two blank lines between top-level definitions.

### Clean up

```bash
rm src/app/api/demo_format.py
```

---

## Test 6: MyPy Catches Type Errors

**What we're testing:** MyPy detects type mismatches at static analysis time — wrong assignments, wrong argument types, wrong return types.

### Steps

```bash
# 1. Create a file with type errors
cat > src/app/api/demo_types.py << 'EOF'
def add_numbers(a: int, b: int) -> int:
    return a + b


# ERROR 1: assigning int to a str variable
result: str = add_numbers(1, 2)

# ERROR 2: appending int to a list[str]
names: list[str] = ["alice", "bob"]
names.append(42)


def greet(name: str) -> str:
    return "hello " + name


# ERROR 3: passing int where str is expected
greet(123)
EOF

# 2. Run MyPy on the file
uv run mypy src/app/api/demo_types.py
```

### Expected Output

```
src/app/api/demo_types.py:6: error: Incompatible types in assignment
    (expression has type "int", variable has type "str")  [assignment]
src/app/api/demo_types.py:10: error: Argument 1 to "append" of "list"
    has incompatible type "int"; expected "str"  [arg-type]
src/app/api/demo_types.py:18: error: Argument 1 to "greet"
    has incompatible type "int"; expected "str"  [arg-type]
Found 3 errors in 1 file (checked 1 source file)
```

### What to look for

| Error | What MyPy caught |
|---|---|
| `[assignment]` | `add_numbers` returns `int`, but you declared `result: str` |
| `[arg-type]` on line 10 | `names` is `list[str]`, you can't `.append(42)` |
| `[arg-type]` on line 18 | `greet` expects `str`, you passed `123` (int) |

### Bonus: test that clean code passes

```bash
uv run mypy src/app/core/config.py
# Expected: Success: no issues found in 1 source file
```

### Clean up

```bash
rm src/app/api/demo_types.py
```

---

## Test 7: MyPy Enforces Type Annotations on Functions

**What we're testing:** The `disallow_untyped_defs = true` setting rejects functions without type hints.

### Steps

```bash
# 1. Create a file with missing type annotations
cat > src/app/api/demo_untyped.py << 'EOF'
def calculate_total(items, tax_rate):
    subtotal = sum(items)
    return subtotal * (1 + tax_rate)
EOF

# 2. Run MyPy
uv run mypy src/app/api/demo_untyped.py
```

### Expected Output

```
src/app/api/demo_untyped.py:1: error: Function is missing a type annotation  [no-untyped-def]
Found 1 error in 1 file (checked 1 source file)
```

### What to look for

- MyPy refuses functions without annotations in `src/`.
- This forces you to write: `def calculate_total(items: list[float], tax_rate: float) -> float:`

### Clean up

```bash
rm src/app/api/demo_untyped.py
```

---

## Test 8: Pre-commit Safety Hooks

**What we're testing:** The standard safety hooks catch trailing whitespace, missing newlines, large files, merge conflicts, and private keys.

### Test 8a: Trailing whitespace

```bash
# 1. Create a file with trailing spaces (the dots represent spaces)
printf "hello   \nworld  \n" > src/app/api/demo_ws.py

# 2. Stage and commit
git add src/app/api/demo_ws.py
git commit -m "test: check trailing whitespace hook"
```

**Expected:** `trim trailing whitespace ... Failed` — the hook removes trailing spaces and the commit is blocked. Run `git diff` to see the fix, then `git add . && git commit -m "test: check trailing whitespace hook"` to commit the cleaned version.

### Test 8b: Missing newline at end of file

```bash
# 1. Create a file without a trailing newline
printf "hello" > src/app/api/demo_eof.py

# 2. Stage and commit
git add src/app/api/demo_eof.py
git commit -m "test: check end-of-file hook"
```

**Expected:** `fix end of files ... Failed` — the hook adds the newline. Re-stage and commit.

### Test 8c: Large file detection

```bash
# 1. Create a file larger than 500KB
dd if=/dev/zero of=big_file.bin bs=1024 count=600 2>/dev/null

# 2. Stage and commit
git add big_file.bin
git commit -m "test: check large file hook"
```

**Expected:** `check for added large files ... Failed` — blocks the 600KB file (limit is 500KB).

### Test 8d: Merge conflict markers

```bash
# 1. Create a file with conflict markers
cat > src/app/api/demo_conflict.py << 'EOF'
def hello():
<<<<<<< HEAD
    return "hello from main"
=======
    return "hello from feature"
>>>>>>> feature-branch
EOF

# 2. Stage and commit
git add src/app/api/demo_conflict.py
git commit -m "test: check merge conflict hook"
```

**Expected:** `check for merge conflicts ... Failed` — catches the `<<<<<<<` markers.

### Clean up all Test 8 files

```bash
rm -f src/app/api/demo_ws.py src/app/api/demo_eof.py big_file.bin src/app/api/demo_conflict.py
git checkout -- .
```

---

## Test 9: Full Pre-commit Pipeline (All Hooks Together)

**What we're testing:** Staging a dirty file and committing with a bad message triggers every hook in the pipeline at once.

### Steps

```bash
# 1. Create a file that violates MULTIPLE rules
cat > src/app/api/demo_all.py << 'EOF'
import os
import json

def bad_function(x,y):
    print( "result:"  +str(x+y) )
    unused = 42
    return None
EOF

# 2. Stage it
git add src/app/api/demo_all.py

# 3. Try committing with a bad message
git commit -m "added stuff"
```

### Expected Output

```
trim trailing whitespace ........... Passed
fix end of files ................... Passed
check yaml ......................... Skipped (no yaml changed)
check toml ......................... Skipped (no toml changed)
check for added large files ........ Passed
check for merge conflicts .......... Passed
detect private key ................. Passed
ruff ............................... Failed    ← lint errors
ruff-format ........................ Failed    ← formatting issues
mypy ............................... Failed    ← type errors
commitizen check ................... Failed    ← bad commit message
```

### What to look for

- **4 hooks fail**, commit is blocked.
- Ruff auto-fixed some issues (removed unused imports) but couldn't fix `print()` and unused variable.
- Ruff formatter cleaned up the spacing.
- MyPy flagged missing type annotations.
- Commitizen rejected `"added stuff"` as non-conventional.

### To make it pass

```bash
# 1. Fix the code
cat > src/app/api/demo_all.py << 'EOF'
import logging

logger = logging.getLogger(__name__)


def add_and_log(x: int, y: int) -> int:
    result = x + y
    logger.info("result: %d", result)
    return result
EOF

# 2. Stage the fixed version
git add src/app/api/demo_all.py

# 3. Commit with a valid message
git commit -m "feat: add demo utility function"
```

**Expected:** All hooks pass, commit is created.

### Clean up

```bash
git reset --hard HEAD~1
rm -f src/app/api/demo_all.py
```

---

## Test 10: Pytest — Unit Tests Pass

**What we're testing:** The health endpoint returns the correct response.

### Steps

```bash
# Run the test suite
make test
```

### Expected Output

```
tests/test_health.py::test_health_returns_ok PASSED           [100%]
============================== 1 passed in 0.01s ================
```

### What to look for

- The test creates an async HTTP client pointing at the FastAPI app.
- Sends `GET /health`.
- Asserts status code is `200`.
- Asserts response body has `status`, `app_name`, and `version` fields.

### Bonus: run with more detail

```bash
uv run pytest -v --tb=long
```

---

## Test 11: `make check` — Full Quality Gate

**What we're testing:** The combined lint + type-check command that runs everything except tests.

### Steps

```bash
make check
```

### Expected Output

```
All checks passed!
✅ All checks passed
```

### What it runs under the hood

1. `uv run ruff check src tests` — lint
2. `uv run mypy src` — type check

If either fails, `make check` exits with an error.

---

## Quick Reference: All Commands

| What to test | Command | Pass condition |
|---|---|---|
| Ruff lint | `uv run ruff check src tests` | `All checks passed!` |
| Ruff format | `uv run ruff format --check src tests` | `X files already formatted` |
| MyPy types | `uv run mypy src` | `Success: no issues found` |
| Pytest | `make test` | All tests pass |
| All quality | `make check` | No errors |
| Commit lint | `git commit -m "bad message"` | Rejected by commitizen |
| Interactive commit | `make cz` | Guided prompt creates valid message |
| All hooks | `git commit` (with staged changes) | All hooks show Passed |
