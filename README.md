# dotnet-clean-architecture

A **one-command bootstrapper** for creating production-ready  
**Clean Architecture / DDD** solutions in **.NET**.

Built for developers who want:
- correct architectural boundaries
- testable codebases
- zero bikeshedding at project start

---

## 🚀 Quick Start

### Linux / macOS

```bash
curl -fsSL https://raw.githubusercontent.com/intjiraya/dotnet-clean-architecture/main/create-clean-architecture.sh \
| bash -s MyAwesomeApp
```

**Specify .NET version:**

```bash
./create-clean-architecture.sh MyApp --net 9
./create-clean-architecture.sh MyApp --net net8.0
```

### Windows (PowerShell)

```powershell
Invoke-RestMethod https://raw.githubusercontent.com/intjiraya/dotnet-clean-architecture/main/create-clean-architecture.ps1 `
| Invoke-Expression; Create-CleanArchitecture MyAwesomeApp
```

Or download and run locally:

```powershell
.\create-clean-architecture.ps1 MyAwesomeApp
```

**Specify .NET version:**

```powershell
.\create-clean-architecture.ps1 MyApp -Net 9
.\create-clean-architecture.ps1 MyApp -Net net8.0
```

> If you get an execution policy error, run:
> `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`

(Default: **.NET 10**)

---

## 🧱 Architecture

```
MyApp
├── src
│   ├── MyApp.Domain
│   ├── MyApp.Application
│   ├── MyApp.Infrastructure
│   ├── MyApp.Contracts
│   └── MyApp.Api
└── tests
    ├── MyApp.Application.UnitTests
    └── MyApp.Application.IntegrationTests
```

### Dependency Rules

* `Domain` → no dependencies
* `Application` → depends on Domain
* `Contracts` → no dependencies
* `Infrastructure` → depends on Application
* `API` → depends on Application + Infrastructure

---

## ✨ Features

* Clean Architecture–compliant project layout
* `.slnx` solution format
* Unit & Integration test projects
* Git initialized with `main` / `develop`
* Shared `Directory.Build.props`
* Ready for CI/CD and Docker

---

## 🧭 Philosophy

This repository provides a **scaffold**, not a framework.

You get:

* structure
* boundaries
* conventions

You decide:

* business logic
* persistence
* messaging
* frameworks

