# Python Template

Additional CLAUDE.md sections for Python projects. Applied when `/sync-config` detects `pyproject.toml`, `setup.py`, or `requirements.txt`.

---

## Detection signals

- `pyproject.toml` exists
- `setup.py` or `setup.cfg` exists
- `requirements.txt` or `Pipfile` exists
- `uv.lock` or `poetry.lock` exists

## Additional sections

### [REQUIRED] Environment

```markdown
## Environment

- Python version: [3.x]
- Package manager: [pip | poetry | uv | pipenv]
- Virtual env: `[activation command]`
- Install: `[install command]`
```

### [REQUIRED] Build and test

```markdown
## Build and test

- Test: `[pytest | python -m unittest | etc.]`
- Lint: `[ruff | flake8 | pylint | etc.]`
- Format: `[ruff format | black | etc.]`
- Type check: `[mypy | pyright | etc.]`
```

### [RECOMMENDED] Python conventions

```markdown
## Python conventions

- Type hints: [required/optional]
- Docstrings: [Google style | NumPy style | reStructuredText]
- Import sorting: [isort / ruff]
- Max line length: [88 / 120 / etc.]
```
