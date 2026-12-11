# Python Coding Guidelines

A practical checklist for writing clean, readable, and maintainable Python code.

---

## 1. Formatting & Layout
* **Indentation:** Use **4 spaces** per indentation level. Never mix tabs and spaces.
* **Line Length:** Keep lines under **79–88 characters** (88 is the modern standard used by formatters like `black`).
* **Blank Lines:**
  * Use **2 blank lines** before top-level functions and classes.
  * Use **1 blank line** between methods inside a class.
* **Whitespace:**
  * Put spaces around operators: `x = a + b` (not `x=a+b`).
  * Avoid spaces inside brackets: `my_list[0]` (not `my_list[ 0 ]`).

---

## 2. Naming Conventions

| Element | Convention | Example |
| :--- | :--- | :--- |
| **Variables & Functions** | `snake_case` | `user_count`, `calculate_total()` |
| **Constants** | `UPPER_SNAKE_CASE` | `MAX_RETRIES = 3`, `API_URL` |
| **Classes** | `PascalCase` | `UserProfile`, `LinkedListNode` |
| **Modules / Files** | `snake_case` | `data_loader.py`, `utils.py` |
| **Private / Internal** | `_leading_underscore` | `_helper_function()` |

---

## 3. Imports
* Place all imports at the **top of the file**.
* Put each import on its **own line**.
* Group imports in the following order, separated by a blank line:
  1. **Standard library** (`import os`, `import sys`)
  2. **Third-party packages** (`import numpy as np`, `import requests`)
  3. **Local application imports** (`from my_app import models`)
* Avoid wildcard imports (`from module import *`).

---

## 4. Functions & Scope
* **Single Responsibility:** Keep functions short and focused on doing one task well.
* **Avoid Global State:** Pass values as arguments and `return` results instead of mutating `global` variables.
* **Mutable Default Arguments:** Never use mutable objects (`[]`, `{}`) as default parameter values.
  ```python
  # Bad
  def add_item(item, target=[]):
      target.append(item)
      return target

  # Good
  def add_item(item, target=None):
      if target is None:
          target = []
      target.append(item)
      return target
  ```

---

## 5. Control Flow & Idioms ("Pythonic" Code)
* **Truthiness:** Check empty sequences directly instead of checking `len()`.
  ```python
  # Good
  if not items:
      return
  ```
* **Comparisons to `None`:** Always use `is` or `is not` instead of `==`.
  ```python
  # Good
  if value is None:
      pass
  ```
* **Iteration:** Use `enumerate()` when you need both the index and the item, and `zip()` to iterate over multiple sequences together.
* **Context Managers:** Always use `with` when working with files or network connections so resources close automatically.
  ```python
  with open("data.txt", "r", encoding="utf-8") as f:
      content = f.read()
  ```

---

## 6. Error Handling
* **Catch Specific Exceptions:** Never use a bare `except:`. Catch the exact error you expect.
  ```python
  # Good
  try:
      result = int(user_input)
  except ValueError:
      print("Please enter a valid integer.")
  ```
* **Keep `try` Blocks Small:** Wrap only the specific line(s) that might raise the exception.

---

## 7. Comments & Documentation
* **Docstrings:** Use triple double-quotes (`"""..."""`) to explain *what* a module, class, or public function does.
* **Comments:** Explain *why* something is done, not *what* the code literally says. Keep comments updated when code changes.
* **Type Hints:** Add type annotations to function signatures to improve readability and catch bugs early.
  ```python
  def greet(name: str, times: int = 1) -> str:
      return f"Hello, {name}! " * times
  ```

---

## 8. Recommended Tooling
* **Formatter:** `black` or `ruff format` (auto-formats code style)
* **Linter:** `ruff` or `flake8` (catches bugs and style violations)
* **Type Checker:** `mypy` or `pyright`
