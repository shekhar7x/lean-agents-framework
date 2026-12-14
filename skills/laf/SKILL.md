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

Models, Chrome and other settings live in `~/.config/laf/config`; don't change them for other agents. Give workers that edit code their own folder or branch.
