# AI operations

An AI coding agent (Claude Code) has its own VM and runs the lab day to day. A second agent (OpenAI Codex) runs in a
separate container, with a sandbox and no network for its code jobs.

## What the agent may do on its own
- Patch guests, restart failed services, and fix problems it finds during checks.
- Build new containers and services that I have asked for, and write down how they were built.
- Read logs and metrics, and answer alerts from the sentinel.

## What always needs my approval first
- Deleting data or backups.
- Anything that costs money.
- Exposing anything to the internet.
- Creating or changing credentials.
- Rebooting the Proxmox host.

## How the two agents avoid stepping on each other
Before changing a guest, an agent takes a shared lock (`agent-lock take <agent> "<task>"`) and writes what it is doing
to a journal. If the lock is busy, the other agent puts off its change until the lock is released.

## Why this works
The agent does the repetitive work quickly, while every decision that is hard to undo stays with a person. Changes
are small and logged; rollback options depend on the operation.
