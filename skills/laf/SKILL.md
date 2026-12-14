---
name: laf
description: Start, watch and talk to other coding agents that run in tmux with the laf command (engines: claude, kilo, mcode via lafm). Use when asked to spin up, run in the background, split work across, or check on other agents (names like rs0..rs3, ml0..ml10).
---

# laf: agents in tmux

A plain word is an agent name; everything else is a flag.

**Names:** two-letter prefix for the kind of work + a number: `rs0 rs1 rs2` research, `ml0 ml1` mail. Letters, digits, `-` and `_` only. Run `laf` first (it lists agents) so you don't reuse a number that is taken. A name stays bound to its engine.

**Start workers** (in the background, in the current folder):
`laf rs1 -d -p "the task, one sentence, or: read tasks/rs1.md and do it"`
Several at once: `laf rs1 rs2 rs3 -d -p "task"`. Add `-e kilo` for cheap bulk work; keep claude (the default) for review and judgment. `-e mcode` runs MiniMax Code.
The task is delivered when the worker starts or restarts. If it is already running the task is NOT sent: message it instead.

**See who is running:** `laf` lists everything. `laf --list rs+ -v` shows one group (`+` means any characters) with each agent's last output line.

**Check progress:** `laf --read rs1` (last 20 lines; `laf --read rs1 50` for 50; `laf --read rs1 20 2` for the 20 before those). If it says the worker is not running, start it with `laf rs1 -d`.
For raw tmux commands use `-t "=rs1:"`: it means exactly rs1 (plain `rs1` could also match `rs10`).

**Send a message** (this interrupts whatever the worker is doing; run these in order):
```
tmux send-keys -t "=rs1:" Escape
sleep 0.3
tmux send-keys -t "=rs1:" -l "your message"
sleep 0.3
tmux send-keys -t "=rs1:" Enter Enter
```
Escape interrupts, a pause lets it register, the text goes in, then after 300 ms two Enters submit it. For anything longer than a sentence, write it to a file and send "read <path> and do it".

**Stop a worker:** `laf --stop rs1` (or several: `laf --stop rs1 rs2`). Only stop workers you started; `laf rs1 -d` restarts it in the same folder.

**MiniMax Code:** `lafm rs1 -d -p "task"` is `laf rs1 -e mcode -d -p "task"`. Pin a model with `LAF_MCODE_MODEL` in the config. laf never installs or signs in for you: run `mcode login` once, or `/login` in the TUI. A restarted mcode agent continues the latest session in its folder, so give each one its own folder.

## Get work delivered without burning the quota

Every call an agent makes re-reads its whole context, so tokens go up with agents × calls × context size, not with output. Idle checking costs as much as working.

- **Few at a time.** Run 3-4 workers at once, not a dozen. Queue the rest and start the next when one reports done.
- **One task, one fresh worker.** Give each task its own short-lived name. Don't reuse a worker across days or unrelated tasks; when its context passes about 70K tokens, have it finish and stop, then start a new one.
- **Write a contract, not a topic.** Put the task in `tasks/NAME.md` and send "read tasks/NAME.md and do it". It must hold:
  1. Deliverable: one sentence, a thing that exists when done.
  2. Files it owns (and files it must not touch).
  3. Done check: one command that passes or fails (test, build, curl).
  4. Budget: stop and report at about 150 tool calls, or when the check passes, whichever is first.
  5. On finish: commit its own files and send one line: commit hash, check result, what is left.
- **Verify by command, not by agent.** Run the done check yourself. Don't start a second agent to review what a command can confirm.
- **Don't poll.** Read a worker with `laf --read` only when it is due, not in a loop. A worker with no edit in its last 30 calls is stuck: read its pane once, then either send one correcting message or `laf --stop` it and restart with a sharper contract.
- **Split the roles.** The master writes contracts and reviews diffs; it does not watch panes or run the work itself. Use `-e kilo` for bulk edits and reading, claude for review and judgment.
- **Check the burn.** After each batch, compare calls and commits per worker. Many calls with no commit means the contract was vague: fix the contract, don't add workers.

Models, Chrome and other settings live in `~/.config/laf/config`; don't change them for other agents. Give workers that edit code their own folder or branch.
