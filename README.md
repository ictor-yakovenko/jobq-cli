# jobq-cli

File-backed job queue for small shell jobs. Jobs sit in `.jobq/pending`, move to `.jobq/claimed` on claim, and land in `.jobq/done` when finished. No daemon, no database.

## Quick start

```sh
git clone https://github.com/ictor-yakovenko/jobq-cli
cd jobq-cli
export JOBQ_HOME="$PWD/.jobq"
bin/jobq init
bin/jobq add backup "nightly snapshot"
bin/jobq claim worker-1
bin/jobq done worker-1--job.1720000000.1234.5678
```

## Commands

| Command | What it does |
| --- | --- |
| `init [dir]` | Create pending, claimed, and done directories. |
| `add <name> [payload]` | Write a job file to pending. Prints the job id. |
| `claim [worker]` | Move the oldest pending job to claimed. Prints the claimed id. |
| `done <claimed-id>` | Move a claimed job to done. |
| `list` | Print counts plus pending job ids. |
| `help` | Print usage. |

## Environment

| Variable | Default | Purpose |
| --- | --- | --- |
| `JOBQ_HOME` | `$PWD/.jobq` | Queue root. All state lives below this path. |

`worker` defaults to `worker`. Worker names and job names may contain letters, digits, dot, underscore, and hyphen.

## Exit codes

| Code | Meaning |
| --- | --- |
| `0` | Command succeeded. |
| `1` | No pending job, or claimed job not found. |
| `2` | Bad arguments or unsafe identifier. |

## Sample

```sh
$ bin/jobq add audit env-audit
job.1770000000.4242.9182
$ bin/jobq claim w1
w1--job.1770000000.4242.9182
$ bin/jobq list
pending 0
claimed 1
done 0
$ bin/jobq done w1--job.1770000000.4242.9182
$ bin/jobq list
pending 0
claimed 0
done 1
```

## Tests

```sh
bash tests/run.sh
```

The suite uses a temporary `JOBQ_HOME` and checks add, claim, done, list, and empty-queue behaviour.
