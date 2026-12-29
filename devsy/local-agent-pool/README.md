# Run a disposable job in a local pool

Try [Devsy agent pools](https://devsy.sh/docs/coding-agents/agent-pools) with two ordinary commands. One counts words. The other holds a slot so you can see the queue. Neither needs an AI account, an API key or a network connection during the job.

Use Linux with a native Docker Engine, Git and Devsy 1.38.0-beta.2 or later. Pools are experimental. Run as a non-root user with Docker access. The first build may download `debian:bookworm-slim`. Builds have normal network access, so inspect the files and use a checkout you trust.

## Start the pool

From the root of your local clone of `devsy-org/examples`:

```sh
cd devsy/local-agent-pool
devsy pool validate -f pool.yaml
devsy pool up -f pool.yaml --local-checkout ../..
```

Leave that terminal open. The pool uses the checked-out commit, without uncommitted changes. Wait until it says the workspace is ready. If you already have a pool called `word-check`, choose another name in `pool.yaml` and use it in the commands below.

## Run a job twice

In another terminal, from the same `devsy/local-agent-pool` directory:

```sh
devsy pool run word-check --agent count --prompt-file input.txt
devsy pool run word-check --agent count --prompt-file input.txt
```

Both print `Words: 6`. Each job creates `.word-check` inside its workspace. If the first job's directory were still there, the second job would fail.

Now omit the input:

```sh
devsy pool run word-check --agent count
echo "$?"
```

Expect `Send some text with --prompt-file.` and exit code `2`. The program finished, but it did not succeed. `devsy pool list word-check --result-format json` shows `end_reason` as `completed` and `exit_code` as `2`. The workspace can already be `deleted`.

## Free a slot for a waiting job

Start the two-minute job in the second terminal:

```sh
devsy pool run word-check --agent hold
```

In a third terminal, in the same directory, list the sessions. Copy the ID of the `busy` session, then start a count:

```sh
devsy pool list word-check
devsy pool run word-check --agent count --prompt-file input.txt
```

There is only one slot, so the count waits. Before the two minutes are up, open a fourth terminal, set `session` to the busy ID you copied and run:

```sh
devsy pool list word-check
devsy pool status word-check "$session"
devsy pool cancel word-check "$session"
```

The list should show a queued session and a busy one. Cancelling the busy session interrupts `hold` and the count prints `Words: 6`. If the hold finishes first, the count runs anyway. An interrupted session may have no stored program exit code.

When the jobs finish, press Ctrl+C in the first terminal to stop the pool. Devsy keeps the session history and built images for reuse. The session commands need a running pool.
