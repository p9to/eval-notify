# eval-notify

A small bash wrapper that sends a desktop notification when an evaluation run finishes. It is meant for cron jobs, batch scripts, and late-night training runs where you want one clear signal instead of checking a terminal every few minutes.

## Quick start

Run a command and notify when it exits:

```bash
bin/eval-done --label nightly-eval -- ./run-eval.sh
```

A successful run prints something like:

```text
[Eval finished: nightly-eval] Status 0 after 12m 04s
```

If the command fails, the wrapper returns the same exit code and sends a critical notification when `notify-send` is available.

## What it does

- Runs the command after `--` and records how long it took.
- Reads the exit status from that command.
- Writes a small JSON state file under `~/.local/state/eval-notify` by default.
- Sends a desktop notification with `notify-send` on Linux.
- Falls back to a terminal line when desktop notifications are not available.
- Keeps working when the state directory cannot be written; the warning goes to stderr.

## Options

| Flag | Default | Purpose |
| --- | --- | --- |
| `--label NAME` | `eval` | Name shown in the notification and state file. |
| `--status CODE` | `0` | Report an existing exit code instead of wrapping a command. |
| `--duration SECONDS` | `0` | Report an existing duration in seconds. |
| `--state-dir DIR` | `$XDG_STATE_HOME/eval-notify` or `~/.local/state/eval-notify` | Where `last-run.json` is written. |
| `--no-desktop` | off | Skip `notify-send` and use terminal output only. |
| `--quiet` | off | Suppress the terminal line. |
| `--help` | | Show usage. |

Use status mode when another job already knows the result:

```bash
bin/eval-done --label weekly --status 1 --duration 840 --no-desktop
```

## Cron example

Cron has a small environment, so use absolute paths and keep the notification call quiet when no desktop session is present.

```cron
15 2 * * * /home/me/projects/eval-notify/bin/eval-done --label nightly --state-dir /home/me/.local/state/eval-notify -- /home/me/bin/run-eval.sh >> /home/me/eval.log 2>&1
```

The wrapper does not install anything and does not call the network. It only uses commands already on the machine.

## State file

After a run, `last-run.json` contains the label, exit status, duration in seconds, and a UTC finish timestamp. The file is overwritten on each run. It is useful for a status page or a quick `cat` after a cron job.

## Development and tests

The project is plain bash. Check syntax and run the test script:

```bash
bash -n bin/eval-done
bash -n lib/notify.sh
bash -n lib/state.sh
tests/run-tests.sh
```

The tests use temporary directories and do not touch your real state directory.

## Limitations and license

Desktop notifications depend on `notify-send` and a running notification daemon. macOS and Windows fall back to terminal output. Licensed under MIT.
