# Multi-Agent Setup with ChatGPT Codex OAuth
### Run OpenClaw, Hermes, and other AI agents safely on one machine

![License](https://img.shields.io/badge/license-MIT-blue)
![Platform](https://img.shields.io/badge/platform-macOS%20%7C%20Linux-lightgrey)
![Docker](https://img.shields.io/badge/runtime-Docker-blue)
![Agents](https://img.shields.io/badge/agents-OpenClaw%20%7C%20Hermes-green)
![Isolation](https://img.shields.io/badge/security-sandboxed-brightgreen)

A practical guide for running **multiple AI agents** on one computer using **ChatGPT Codex OAuth**, **separate agent workspaces**, and **Docker sandbox isolation**.

Use this architecture for:

- OpenClaw
- Hermes
- custom Codex-based agents
- AI agent frameworks
- local multi-agent automation systems

The goal is simple: let multiple autonomous agents run on the same machine without sharing credentials, overwriting each other's files, or accessing the host filesystem unintentionally.

---

## Quick Start

```bash
git clone https://github.com/YOUR_USERNAME/multi-agent-codex-isolation.git
cd multi-agent-codex-isolation
./scripts/setup-example.sh
```

This starts a runnable Docker example with two isolated agent environments.

Manual workflow:

1. Create separate OS users for each agent
2. Create dedicated agent workspaces
3. Configure separate ChatGPT Codex OAuth homes
4. Install Docker
5. Run each agent inside a Docker sandbox

A runnable example is included in the [`example/`](example/) directory.

---

## Repository Topics

Suggested GitHub topics:

```text
ai-agents
multi-agent
codex
openclaw
hermes
docker
sandbox
agent-framework
```

Suggested repository description:

```text
Guide for safely running multiple AI agents such as OpenClaw and Hermes using ChatGPT Codex OAuth, isolated workspaces, and Docker sandboxing.
```

---

## Contents

- [Why Isolation Matters](#why-isolation-matters)
- [Architecture Overview](#architecture-overview)
- [System Architecture](#system-architecture)
- [Isolation Layers](#isolation-layers)
- [Setup Guide](#setup-guide)
- [Shared Agent Registry](#shared-agent-registry)
- [Execution Flow](#execution-flow)
- [Runnable Example](#runnable-example)
- [Best Practices](#best-practices)
- [Sharing the Project](#sharing-the-project)

---

## Why Isolation Matters

Running multiple AI agents on the same machine can create conflicts.

| Risk | Example |
|---|---|
| Shared authentication | Agents overwrite each other's Codex OAuth tokens |
| Shared filesystem | One agent modifies another agent's project |
| Host shell execution | Agent commands can access the entire machine |
| Tool conflicts | Different environments break dependencies |

Without isolation, a command like:

```bash
rm -rf *
```

could destroy unrelated projects.

Isolation ensures each agent only touches **its own workspace**.

---

## Architecture Overview

Recommended structure:

```text
Machine
│
├─ agent-openclaw
│   ├─ ~/.openclaw/workspace
│   └─ ~/.codex-openclaw
│
└─ agent-hermes
    ├─ ~/.hermes/workspace
    └─ ~/.codex-hermes
```

Commands run inside containers:

```text
Docker Container
│
├─ bin
├─ etc
├─ usr
└─ workspace
```

Agents cannot access host files outside `/workspace`.

---

## System Architecture

```mermaid
flowchart TB

Machine["Developer Machine"]

subgraph OpenClawUser["User: agent-openclaw"]
    OCWorkspace["~/.openclaw/workspace"]
    OCCodex["~/.codex-openclaw"]
    OCDocker["Docker Sandbox"]
end

subgraph HermesUser["User: agent-hermes"]
    HWorkspace["~/.hermes/workspace"]
    HCodex["~/.codex-hermes"]
    HDocker["Docker Sandbox"]
end

Machine --> OpenClawUser
Machine --> HermesUser

OCWorkspace --> OCDocker
HWorkspace --> HDocker
```

---

## Isolation Layers

A secure multi-agent system uses **four layers of isolation**.

| Layer | Purpose |
|---|---|
| OS user | separates files and configuration |
| workspace | isolates project data |
| Codex OAuth home | separates authentication |
| Docker sandbox | isolates command execution |

---

## Setup Guide

### Step 1 — Create Separate System Users

Create one OS user per agent.

macOS:

```text
System Settings → Users & Groups → Add User
```

Example users:

```text
agent-openclaw
agent-hermes
```

Verify environment:

```bash
whoami
echo $HOME
```

Example output:

```text
agent-hermes
/Users/agent-hermes
```

---

### Step 2 — Create Agent Workspaces

Each agent should operate inside a dedicated workspace.

```bash
mkdir -p ~/.agent/workspace
```

Recommended layout:

```text
workspace
├─ projects
├─ logs
├─ tmp
└─ outputs
```

Agents should **never operate directly in the system home directory**.

---

### Step 3 — Separate Codex OAuth Credentials

Codex CLI credentials commonly live under:

```text
~/.codex
```

Separate them per agent:

```text
~/.codex-openclaw
~/.codex-hermes
```

Example:

```bash
export CODEX_HOME="$HOME/.codex-hermes"
codex login
```

Verify:

```bash
codex login status
```

Each agent now uses independent authentication.

---

### Step 4 — Configure Agent Terminal Execution

Unsafe configuration:

```yaml
terminal:
  backend: local
```

This runs commands directly on the host.

Recommended configuration:

```yaml
terminal:
  backend: docker
  cwd: /home/agent/workspace
  docker_image: nikolaik/python-nodejs:python3.11-nodejs20
```

Commands now execute inside containers.

---

### Step 5 — Install Docker

Install Docker Desktop:

```text
https://www.docker.com/products/docker-desktop/
```

Verify:

```bash
docker --version
```

Test:

```bash
docker run hello-world
```

Expected output:

```text
Hello from Docker!
```

---

### Step 6 — Restart the Agent Runtime

Restart the agent gateway.

Example:

```bash
pkill -f agent
agent gateway run --replace
```

---

### Step 7 — Verify Container Isolation

Run a test command through the agent:

```text
run ls /
```

Expected output:

```text
bin
etc
usr
workspace
```

If you see:

```text
Users
Applications
System
```

the agent is still executing on the host.

---

## Shared Agent Registry

For larger multi-agent systems, maintain a registry describing each agent.

Example:

```yaml
agents:
  openclaw:
    owner_user: agent-openclaw
    workspace: /Users/agent-openclaw/.openclaw/workspace
    codex_home: /Users/agent-openclaw/.codex-openclaw
    terminal_backend: docker
    role: code execution

  hermes:
    owner_user: agent-hermes
    workspace: /Users/agent-hermes/.hermes/workspace
    codex_home: /Users/agent-hermes/.codex-hermes
    terminal_backend: docker
    role: messaging copilot
```

Recommended location:

```text
/etc/ai-agents/registry.yaml
```

or:

```text
~/.ai-agents/registry.yaml
```

Agents should treat the registry as **read-only operational metadata** unless explicitly authorized to modify it.

---

## Execution Flow

```mermaid
flowchart LR

Agent["AI Agent"]
Gateway["Agent Gateway"]
Docker["Docker Sandbox"]
Workspace["Agent Workspace"]

Agent --> Gateway
Gateway --> Docker
Docker --> Workspace
```

Commands flow through the sandbox before reaching the workspace.

---

## Runnable Example

This repository includes a minimal Docker-based example.

```bash
cd example
docker compose up -d
```

Or use the helper script from the repo root:

```bash
./scripts/setup-example.sh
```

The example launches two isolated sandbox containers:

- `openclaw-agent`
- `hermes-agent`

Verify:

```bash
docker ps
```

Enter one sandbox:

```bash
docker exec -it example-hermes-agent-1 bash
ls /
```

---

## Final Multi-Agent Layout

```text
AI Server
│
├─ OpenClaw
│   user: agent-openclaw
│   workspace: ~/.openclaw/workspace
│   codex auth: ~/.codex-openclaw
│
└─ Hermes
    user: agent-hermes
    workspace: ~/.hermes/workspace
    codex auth: ~/.codex-hermes
```

Agents run independently and safely.

---

## Benefits

This architecture provides:

- filesystem isolation
- authentication separation
- safer autonomous tool execution
- predictable environments
- stable multi-agent development
- cleaner debugging for multiple AI agents

---

## Best Practices

- One system user per agent
- One workspace per agent
- One Codex OAuth home per agent
- Docker sandbox for tool execution
- Never run agents in your main user environment
- Verify the sandbox with `run ls /`
- Treat agent registries as operational metadata

---

## Sharing the Project

Example announcement:

```text
I wrote a practical guide for safely running multiple AI agents such as OpenClaw and Hermes on one machine using ChatGPT Codex OAuth, isolated workspaces, and Docker sandboxing.

Repo: https://github.com/YOUR_USERNAME/multi-agent-codex-isolation
```

Suggested places to share:

- GitHub profile pinned repositories
- Hacker News
- Reddit communities for AI agents and local AI workflows
- X / Twitter AI community
- AI Discord or Slack communities

---

## License

MIT
