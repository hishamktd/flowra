# 📄 PowerShell Module Project Requirements

## 1. Overview

This project is a **PowerShell module** designed to provide multiple scripts, functions, and custom predictors for enhanced command-line productivity.
The module will be published to the **PowerShell Gallery** and support cross-platform usage via **PowerShell 7+**.

---

## 2. Goals

* Modular, maintainable architecture.
* Standardized **kebab-case naming** for files and functions.
* Organized folder structure for easy navigation.
* Support for:

  * Cmdlets/Functions
  * Utility scripts
  * Predictors (for tab-completion)
  * Configurations and docs

---

## 3. Folder Structure

```plaintext
project-root/
│
├─ src/                               # Source files
│  ├─ functions/                      # All exported functions
│  │  ├─ git-helpers/                 # Grouped by domain
│  │  │  ├─ get-branch.ps1
│  │  │  ├─ switch-branch.ps1
│  │  │  └─ delete-branch.ps1
│  │  ├─ system-helpers/
│  │  │  ├─ get-disk-usage.ps1
│  │  │  └─ check-process.ps1
│  │  └─ ...more categories
│  │
│  ├─ scripts/                        # Utility scripts (not exported)
│  │  ├─ setup-env.ps1
│  │  └─ run-tests.ps1
│  │
│  ├─ predictors/                     # Custom Predictors
│  │  ├─ git-predictor.ps1
│  │  └─ branch-predictor.ps1
│  │
│  └─ private/                        # Private helper functions
│     └─ format-output.ps1
│
├─ tests/                             # Pester tests
│  ├─ git-helpers/
│  │  ├─ get-branch.Tests.ps1
│  │  └─ switch-branch.Tests.ps1
│  └─ system-helpers/
│     └─ get-disk-usage.Tests.ps1
│
├─ docs/                              # Documentation
│  ├─ usage.md
│  ├─ contributors.md
│  └─ changelog.md
│
├─ Project-Name.psd1                  # Module manifest
├─ Project-Name.psm1                  # Main module loader
├─ README.md                          # Overview
├─ LICENSE                            # License info
└─ .gitignore
```

---

## 4. Naming Conventions

### 4.1 File Naming

* Use **kebab-case** (lowercase, `-` separated).
* Examples:

  * `get-branch.ps1`
  * `setup-env.ps1`
  * `git-predictor.ps1`

### 4.2 Function Naming

* Use **PascalCase** with approved PowerShell verbs.
* Examples:

  * `Get-Branch`
  * `Switch-Branch`
  * `Start-EnvironmentSetup`

### 4.3 Predictor Naming

* Predictors follow the **<area>-predictor.ps1** naming convention.
* Example: `git-predictor.ps1` → registers `GitPredictor`.

---

## 5. Module Manifest (`.psd1`)

* Define:

  * Root module (`.psm1`)
  * Author, Description, Version
  * FunctionsToExport (explicit, not `*`)
  * Required modules (if any)

---

## 6. Module Loader (`.psm1`)

* Auto-imports functions from `src/functions/*/*.ps1`.
* Loads predictors from `src/predictors`.
* Does **not** load `private/` helpers directly (only internal).

---

## 7. Testing

* **Pester** framework for unit testing.
* Test files mirror function structure.
* Example: `src/functions/git-helpers/get-branch.ps1` → `tests/git-helpers/get-branch.Tests.ps1`.

---

## 8. Documentation

* `README.md` → Overview, Installation, Usage.
* `docs/usage.md` → Detailed function usage examples.
    (for every function have seperete docs)
    docs/usage-|
                |-> git-helpers.md
                |-> system-helpers.md
* `docs/changelog.md` → Release notes.

---

## 9. Versioning

* Semantic Versioning (`MAJOR.MINOR.PATCH`).
* Example: `1.0.0` → Initial release.

---

## 10. Distribution

* Published to **PowerShell Gallery**.
* Installable via:

```powershell
Install-Module Project-Name -Scope CurrentUser
```
# 11. Reference

Links

* [PowerShell Scripts](https://github.com/hishamktd/pwsh-scripts.git)