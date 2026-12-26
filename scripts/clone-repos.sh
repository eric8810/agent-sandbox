#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
MANIFEST="${REPO_ROOT}/repos-manifest.json"

TRACK="all"
DRY_RUN="0"
JOBS="8"

usage() {
  cat <<'EOF'
Usage: ./scripts/clone-repos.sh [OPTIONS]

Reproduce the 194 locally audited Git repositories listed in repos-manifest.json
using parallel shallow clones (git clone --depth 1) into ./repos/.

Options:
  --track <a1|a2|b1|b2|all>  Filter repositories by track (default: all)
  --jobs <N>                 Parallel clone workers (default: 8)
  --dry-run                  Print planned clone actions without cloning
  -h, --help                 Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --track)
      [[ $# -ge 2 ]] || { echo "Error: --track requires a value" >&2; exit 2; }
      TRACK="$2"
      shift 2
      ;;
    --jobs)
      [[ $# -ge 2 ]] || { echo "Error: --jobs requires a positive integer" >&2; exit 2; }
      JOBS="$2"
      shift 2
      ;;
    --dry-run)
      DRY_RUN="1"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: unknown argument: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

case "${TRACK}" in
  a1|a2|b1|b2|all) ;;
  *)
    echo "Error: invalid --track '${TRACK}' (expected a1|a2|b1|b2|all)" >&2
    exit 2
    ;;
esac

if ! [[ "${JOBS}" =~ ^[1-9][0-9]*$ ]]; then
  echo "Error: --jobs must be a positive integer, got '${JOBS}'" >&2
  exit 2
fi

if [[ ! -f "${MANIFEST}" ]]; then
  echo "Error: manifest not found at ${MANIFEST}" >&2
  exit 1
fi

command -v python3 >/dev/null 2>&1 || { echo "Error: python3 is required" >&2; exit 1; }
command -v git >/dev/null 2>&1 || { echo "Error: git is required" >&2; exit 1; }

python3 - "${MANIFEST}" "${REPO_ROOT}" "${TRACK}" "${JOBS}" "${DRY_RUN}" <<'PY'
import concurrent.futures
import json
import os
import pathlib
import subprocess
import sys

manifest_path = pathlib.Path(sys.argv[1])
repo_root = pathlib.Path(sys.argv[2])
track_filter = sys.argv[3]
jobs = int(sys.argv[4])
dry_run = sys.argv[5] == "1"

with manifest_path.open("r", encoding="utf-8") as fh:
    data = json.load(fh)

entries = data["repositories"] if isinstance(data, dict) else data
if track_filter != "all":
    entries = [e for e in entries if e["track"] == track_filter]

print(
    f"[clone-repos] manifest={manifest_path.name} track={track_filter} "
    f"selected={len(entries)} jobs={jobs} dry_run={dry_run}"
)

if dry_run:
    for entry in entries:
        dest = repo_root / entry["relative_path"]
        status = "SKIP (exists)" if (dest / ".git").exists() else "CLONE"
        print(
            f"[dry-run] {status} [{entry['track']}/{entry['bucket']}] "
            f"{entry['remote_url']} -> {entry['relative_path']} "
            f"(audited@{entry['commit_sha'][:12]} {entry['commit_date']})"
        )
    print(f"[clone-repos] dry-run complete: {len(entries)} repositories listed.")
    sys.exit(0)


def clone_one(entry):
    rel = entry["relative_path"]
    url = entry["remote_url"]
    dest = repo_root / rel
    if (dest / ".git").exists():
        return ("skipped", rel, "already exists")
    dest.parent.mkdir(parents=True, exist_ok=True)
    cmd = ["git", "clone", "--depth", "1", "--quiet", url, str(dest)]
    proc = subprocess.run(cmd, capture_output=True, text=True)
    if proc.returncode != 0:
        err = (proc.stderr or proc.stdout).strip().splitlines()
        msg = err[-1] if err else f"exit code {proc.returncode}"
        return ("failed", rel, msg)
    return ("cloned", rel, entry["commit_sha"][:12])


cloned = 0
skipped = 0
failed = []

with concurrent.futures.ThreadPoolExecutor(max_workers=jobs) as pool:
    futures = [pool.submit(clone_one, e) for e in entries]
    for fut in concurrent.futures.as_completed(futures):
        state, rel, info = fut.result()
        if state == "cloned":
            cloned += 1
            print(f"[cloned]  {rel} (audited@{info})")
        elif state == "skipped":
            skipped += 1
            print(f"[skipped] {rel} ({info})")
        else:
            failed.append((rel, info))
            print(f"[failed]  {rel}: {info}", file=sys.stderr)

print(
    f"[clone-repos] summary: total={len(entries)} cloned={cloned} "
    f"skipped={skipped} failed={len(failed)}"
)
if failed:
    sys.exit(1)
PY
