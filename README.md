# ⚡ OmniShell (AegisFlow)

<div align="center">
  <img src="https://img.shields.io/badge/Lua-2C2D72?style=for-the-badge&logo=lua&logoColor=white" />
  <img src="https://img.shields.io/badge/Node.js-339933?style=for-the-badge&logo=nodedotjs&logoColor=white" />
  <img src="https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white" />
  <img src="https://img.shields.io/badge/PowerShell-5391FE?style=for-the-badge&logo=powershell&logoColor=white" />
  <img src="https://img.shields.io/badge/Windows_Terminal-4D4D4D?style=for-the-badge&logo=windows-terminal&logoColor=white" />
</div>

---

### **The Intelligent Polyglot Orchestration Engine**

OmniShell is a cross-platform orchestration engine that unifies multiple scripting languages, shells, and execution environments into a single terminal-native workflow system. Unlike traditional task runners, it acts as a **neutral control plane**, coordinating complex pipelines across Lua, Bash, PowerShell, Python, and Node.js with systems-level precision.

---

## 🚀 Key Features

| Feature | Description |
| :--- | :--- |
| **DAG-Based Scheduling** | Intelligent dependency resolution using Directed Acyclic Graphs. |
| **Multi-Shell Abstraction** | Seamless execution across PowerShell, Bash, CMD, and direct runtimes. |
| **Fault Tolerance (v2.0)** | Automatic retries with backoff, timeouts, and structured error propagation. |
| **Security First** | Built-in secret masking for logs and per-task working directory isolation. |
| **Observability** | Execution duration tracing, telemetry, and structured JSON logging. |
| **Intelligent Caching** | Deterministic task hashing to skip unchanged steps and boost performance. |

---

## 🏗️ Architecture & Workflow

OmniShell uses a **decoupled architecture** where a Node.js CLI interacts with a high-performance Lua-based execution core.

### **System Architecture**

```mermaid
graph TD
    User([User]) --> CLI[Node.js CLI]
    CLI --> YAML[Pipeline Parser]
    YAML --> Lua[Lua Orchestration Core]
    
    subgraph Core ["Lua Core (AegisFlow)"]
        Scheduler[DAG Scheduler]
        Executor[Multi-Shell Executor]
        State[State & Cache Manager]
        Logger[Masked Logger]
    end
    
    Lua --> Scheduler
    Scheduler --> Executor
    Executor --> State
    Executor --> Logger
    
    Executor --> PS[PowerShell]
    Executor --> B[Bash / WSL]
    Executor --> PY[Python]
    Executor --> JS[Node.js]
```

### **Task Lifecycle Workflow**

1.  **Validation**: CLI parses the `workflow.yaml` and validates task schemas.
2.  **Resolution**: The Scheduler resolves dependencies and generates the execution order (Topological Sort).
3.  **Hashing**: The engine hashes task commands and environments. If the hash matches the cache, the task is skipped.
4.  **Isolation**: The Executor sets up the context (CWD, Env Vars) and invokes the target shell.
5.  **Telemetry**: Duration and outcomes are tracked, and secrets are masked in the structured logs.

---

## 🛠️ Installation & Usage

### **Prerequisites**
- **Node.js**: v16+
- **Lua**: v5.1+ (Engine Core)
- **Python**: v3.x (For Analysis Plugins)

### **Execution**
```bash
# Run a pipeline
node cli/aegisflow.js run pipelines/workflow.yaml

# Run with Explain Mode (Show DAG)
node cli/aegisflow.js run --explain

# Run with JSON logging (Observability)
node cli/aegisflow.js run --json
```

---

## 📊 Professional Hardening (v2.0)

> [!IMPORTANT]
> **Production Mindset**: OmniShell isn't just a script runner; it's built with reliability in mind.

- **Retries**: Configurable `retry` and `retry_delay` metrics per task.
- **Secret Masking**: Automatically detects and redacts sensitive keys in logs.
- **Dry-Run Mode**: Validate your logic before touching the system.
- **Telemetric Logs**: Every task execution is timed and tracked with precision.

---

## 📝 Directory Structure

```text
OmniShell/
├── core/           # Lua-based Orchestration Core
├── cli/            # Node.js Interactive CLI
├── shells/         # Shell Adapters (PS, Bash, Batch)
├── plugins/        # Extensible Python & Node Plugins
├── pipelines/      # YAML Pipeline Definitions
├── state/          # Task Cache & Persistence
└── terminal/       # Windows Terminal Profiles
```

---

<p align="center">
  Built with ❤️ for High-Performance Systems Engineering
</p>
