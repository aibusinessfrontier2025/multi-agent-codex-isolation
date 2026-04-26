# Multi-Agent Docker Example

This example demonstrates two isolated agent sandboxes running in Docker.

Agents:

- OpenClaw
- Hermes

Each agent gets its own workspace mounted at `/workspace` inside its container.

## Start the example

```bash
docker compose up -d
```

## Verify containers

```bash
docker ps
```

You should see two containers running.

## Enter the Hermes sandbox

```bash
docker exec -it example-hermes-agent-1 bash
```

Inside the container:

```bash
ls /
```

You should see the container filesystem instead of the host machine.

## Stop the example

```bash
docker compose down
```
