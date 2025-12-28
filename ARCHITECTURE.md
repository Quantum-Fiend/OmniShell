# 🏗️ OmniShell Architecture

OmniShell (AegisFlow) is a distributed orchestration system designed to coordinate high-complexity workflows across multiple execution environments.

## 🧩 System Components

### 1. Control Plane (Node.js CLI)
- **Role**: Entry point and user interface.
- **Responsibilities**:
  - Command-line argument parsing.
  - Pipeline YAML validation.
  - Lua core invocation.
  - Progress visualization and interactive feedback.

### 2. Execution Engine (Lua Core)
- **Role**: The "Brain" of the system.
- **Components**:
  - **Scheduler**: Resolves dependencies using a Directed Acyclic Graph (DAG) and determines the optimal execution order.
  - **Executor**: Normalizes shell-specific commands and handles the process lifecycle (fork/exec, exit codes, retries).
  - **State Manager**: Persists task results and hashes to a SQLite/JSON cache for idempotent execution.
  - **Logger**: Provides structured, telemetric logging with security-conscious secret masking.

### 3. Abstraction Layer (Shell Adapters)
- **Role**: Normalizes OS differences.
- **Supported Shells**: PowerShell (Windows), Bash (Unix/WSL), CMD (Legacy Windows), Python/Node (Direct execution).

## 🔄 Execution Flow
```mermaid
sequenceDiagram
    participant User
    participant CLI
    participant Scheduler
    participant Executor
    participant Shell

    User->>CLI: omnishell run workflow.yaml
    CLI->>CLI: Parse & Validate YAML
    CLI->>Scheduler: Load Pipeline Definition
    Scheduler->>Scheduler: Resolve DAG
    Loop per Task
        Scheduler->>Executor: Execute Task (Config)
        Executor->>Shell: Run Normalized Command
        Shell-->>Executor: Exit Code & Output
        Executor-->>Scheduler: Task Result
        Scheduler->>State: Persist Result & Hash
    End
    Scheduler-->>CLI: Pipeline Status
    CLI-->>User: Visual Completion Report
```

## 🛡️ Security Model
- **Secret Masking**: The engine automatically detects keys like `TOKEN` or `SECRET` in environment variables and masks them in all logs.
- **Isolation**: Each task can define its own working directory (`cwd`) to prevent stale state bleed-over.

## 📈 Scalability & Performance
- **Deterministic Hashing**: Task inputs (command + shell + env) are hashed. If the hash matches the cache, execution is skipped.
- **Low Footprint**: The Lua core provides high-performance orchestration with minimal overhead, suitable for even constrained environments.
