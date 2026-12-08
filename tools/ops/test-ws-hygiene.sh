#!/usr/bin/env bash
# test-ws-hygiene.sh: offline verification of ws-reap, ws-restore, and ws-sandbox
# in a scratch HOME (never reads or writes the real ~/workspace, ~/git, or ~/handoffs).
# Includes adversarial cases and 3 mutants that must each fail their own check.
# Usage: bash tools/ops/test-ws-hygiene.sh   exit 0 all pass, 1 any fail.
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
T=$(mktemp -d "${TMPDIR:-/tmp}/test-ws-hygiene.XXXXXX")
trap 'rm -rf "$T"' EXIT

python3 - "$HERE" "$T" <<'PY'
import json
import os
import shutil
import subprocess
import sys
import time
from pathlib import Path

HERE = Path(sys.argv[1]).resolve()
TMP = Path(sys.argv[2]).resolve()

WS_REAP = HERE / "ws-reap"
WS_RESTORE = HERE / "ws-restore"
WS_SANDBOX = HERE / "ws-sandbox"

fails = 0
cases = 0
mutants = 0


def ok(name: str):
    global cases
    cases += 1
    print(f"PASS {name}")


def bad(name: str, detail: str = ""):
    global fails, cases
    cases += 1
    fails += 1
    print(f"FAIL {name}: {detail}")


def run(cmd, cwd=None, env=None, check=True):
    return subprocess.run(
        [str(c) for c in cmd],
        cwd=str(cwd) if cwd else None,
        env=env,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
        check=check,
    )


def backdate(path: Path, days: int = 15):
    ts = time.time() - days * 86400
    for cur, dirs, files in os.walk(path):
        for n in files + dirs:
            try:
                os.utime(Path(cur) / n, (ts, ts), follow_symlinks=False)
            except OSError:
                pass
    os.utime(path, (ts, ts))


def make_scratch_home(label: str):
    home = TMP / label
    (home / "git").mkdir(parents=True)
    (home / "workspace").mkdir(parents=True)
    (home / "handoffs" / "hive").mkdir(parents=True)
    (home / ".local" / "bin").mkdir(parents=True)
    env = os.environ.copy()
    env["HOME"] = str(home)
    env["GIT_CONFIG_NOSYSTEM"] = "1"
    env["GIT_TERMINAL_PROMPT"] = "0"
    env["WS_REAP_CLAIMS"] = str(home / "handoffs" / "hive" / "CLAIMS.md")
    env["WS_REAP_BOARD"] = str(home / "handoffs" / "BOARD.md")
    env["WS_REAP_LOCAL_BIN"] = str(home / ".local" / "bin")
    env["WS_REAP_AGENTS_MD"] = str(home / "AGENTS.md")
    return home, env


def make_bare_repo(git_root: Path, name: str, env: dict):
    bare = git_root / f"{name}.git"
    run(["git", "init", "-q", "--bare", str(bare)], env=env)
    seed = TMP / f"seed-{name}-{time.time_ns()}"
    run(["git", "clone", "-q", str(bare), str(seed)], env=env)
    run(["git", "-C", str(seed), "config", "user.email", "t@example.com"], env=env)
    run(["git", "-C", str(seed), "config", "user.name", "Test"], env=env)
    (seed / "hello.txt").write_text("v1\n")
    run(["git", "-C", str(seed), "add", "hello.txt"], env=env)
    run(["git", "-C", str(seed), "commit", "-q", "-m", "init"], env=env)
    run(["git", "-C", str(seed), "push", "-q", "origin", "HEAD:main"], env=env)
    run(["git", "-C", str(bare), "symbolic-ref", "HEAD", "refs/heads/main"], env=env)
    shutil.rmtree(seed)
    head = run(["git", "-C", str(bare), "rev-parse", "main"], env=env).stdout.strip()
    return bare, head


# --- 1. ws-reap + ws-restore comprehensive scenarios ---
home, env = make_scratch_home("h1")
git_root = home / "git"
ws_root = home / "workspace"
arch_root = home / "workspace-archive"
bare, base_head = make_bare_repo(git_root, "demo", env)

# Clean stale clone
c_clean = ws_root / "task-clean"
run(["git", "clone", "-q", str(bare), str(c_clean)], env=env)
backdate(c_clean, 15)

# Dirty + unpushed + target/ + read-only file
c_dirty = ws_root / "task-dirty"
run(["git", "clone", "-q", str(bare), str(c_dirty)], env=env)
run(["git", "-C", str(c_dirty), "config", "user.email", "t@example.com"], env=env)
run(["git", "-C", str(c_dirty), "config", "user.name", "Test"], env=env)
(c_dirty / "committed.txt").write_text("unpushed\n")
run(["git", "-C", str(c_dirty), "add", "committed.txt"], env=env)
run(["git", "-C", str(c_dirty), "commit", "-q", "-m", "unpushed"], env=env)
unpushed_sha = run(["git", "-C", str(c_dirty), "rev-parse", "HEAD"], env=env).stdout.strip()
(c_dirty / "hello.txt").write_text("dirty edit\n")
(c_dirty / "scratch.om").write_text("fn f() {}\n")
(c_dirty / "target").mkdir()
(c_dirty / "target" / "blob.o").write_bytes(b"Z" * 1_048_576)
ro_dir = c_dirty / "ro_site"
ro_dir.mkdir()
(ro_dir / "index.html").write_text("ro\n")
os.chmod(ro_dir / "index.html", 0o444)
os.chmod(ro_dir, 0o555)
backdate(c_dirty, 15)

# Recent checkout (0d) -> protected
c_recent = ws_root / "task-recent"
run(["git", "clone", "-q", str(bare), str(c_recent)], env=env)

# Main clone matching bare repo name -> protected
c_main = ws_root / "demo"
run(["git", "clone", "-q", str(bare), str(c_main)], env=env)
backdate(c_main, 15)

# Claimed checkout -> protected
c_claimed = ws_root / "task-claimed"
run(["git", "clone", "-q", str(bare), str(c_claimed)], env=env)
backdate(c_claimed, 15)
(home / "handoffs" / "hive" / "CLAIMS.md").write_text(
    f"2026-12-08 | CLAIM | laneA | ~/workspace/task-claimed active\n"
)

# Locked linked worktree -> protected
c_locked = ws_root / "wt-locked"
run(["git", "-C", str(bare), "worktree", "add", "-q", "--detach", str(c_locked), "main"], env=env)
run(["git", "-C", str(bare), "worktree", "lock", str(c_locked)], env=env)
backdate(c_locked, 15)
backdate(bare / "worktrees" / "wt-locked", 15)

# Nested non-build git repo -> protected
c_nested = ws_root / "task-nested"
run(["git", "clone", "-q", str(bare), str(c_nested)], env=env)
sub = c_nested / "subrepo"
sub.mkdir()
run(["git", "init", "-q", str(sub)], env=env)
backdate(c_nested, 15)

# Active process cwd -> protected
c_busy = ws_root / "task-busy"
run(["git", "clone", "-q", str(bare), str(c_busy)], env=env)
backdate(c_busy, 15)
sleeper = subprocess.Popen(["sleep", "30"], cwd=str(c_busy))

# Direct --target invocation check (must NOT self-skip via own cmdline!)
c_direct = ws_root / "task-direct"
run(["git", "clone", "-q", str(bare), str(c_direct)], env=env)
backdate(c_direct, 15)

try:
    # Case 1: Dry run must not delete anything and must not refresh .git/index mtime
    idx_before = (c_clean / ".git" / "index").stat().st_mtime
    run([WS_REAP, "--root", str(ws_root), "--min-age-days", "7"], env=env)
    idx_after = (c_clean / ".git" / "index").stat().st_mtime
    if c_clean.exists() and c_dirty.exists() and abs(idx_after - idx_before) < 1e-6:
        ok("ws-reap dry-run preserves files and .git/index mtime")
    else:
        bad("ws-reap dry-run", f"mtime {idx_before} -> {idx_after}")

    # Case 2: Apply reaps clean + dirty (with read-only dir!), preserves all protected cases
    run([WS_REAP, "--root", str(ws_root), "--min-age-days", "7", "--apply"], env=env)
    if (
        not c_clean.exists()
        and not c_dirty.exists()
        and c_recent.exists()
        and c_main.exists()
        and c_claimed.exists()
        and c_locked.exists()
        and c_nested.exists()
        and c_busy.exists()
    ):
        ok("ws-reap apply reaps stale clean/dirty (incl. read-only) and protects all 6 guard classes")
    else:
        bad(
            "ws-reap apply guards",
            f"clean={c_clean.exists()} dirty={c_dirty.exists()} recent={c_recent.exists()} "
            f"main={c_main.exists()} claimed={c_claimed.exists()} locked={c_locked.exists()} "
            f"nested={c_nested.exists()} busy={c_busy.exists()}",
        )

    # Case 3: Direct --target invocation must NOT self-skip due to own cmdline
    c_direct2 = ws_root / "task-direct-only"
    run(["git", "clone", "-q", str(bare), str(c_direct2)], env=env)
    backdate(c_direct2, 15)
    run([WS_REAP, "--target", str(c_direct2), "--min-age-days", "7", "--apply"], env=env)
    if not c_direct2.exists():
        ok("ws-reap --target does not falsely self-protect via own cmdline")
    else:
        bad("ws-reap --target self-protect", "target was not reaped")
finally:
    sleeper.terminate()
    sleeper.wait()

# Case 4: Incremental bundle + ws-restore round-trip + corrupted checksum refusal
rows = [json.loads(l) for l in (arch_root / "index.jsonl").read_text().splitlines() if l.strip()]
dirty_row = [r for r in rows if r["path"].endswith("/task-dirty")][0]
arch_dir = Path(dirty_row["archive_dir"])
meta = json.loads((arch_dir / "meta.json").read_text())
restored = TMP / "restored-dirty"
run([WS_RESTORE, str(arch_dir), str(restored)], env=env)
r_head = run(["git", "-C", str(restored), "rev-parse", "HEAD"], env=env).stdout.strip()
if (
    meta["incremental_bundle"] is True
    and meta["archive_bytes"] < 50_000
    and r_head == unpushed_sha
    and (restored / "committed.txt").read_text() == "unpushed\n"
    and (restored / "hello.txt").read_text() == "dirty edit\n"
    and (restored / "scratch.om").read_text() == "fn f() {}\n"
    and not (restored / "target").exists()
):
    ok("ws-restore round-trip recovers unpushed commit + dirty files from incremental bundle")
else:
    bad("ws-restore round-trip", f"meta={meta} r_head={r_head}")

# Case 5: Corrupted archive refused by ws-restore
corrupt_arch = TMP / "corrupt-arch"
shutil.copytree(arch_dir, corrupt_arch)
(corrupt_arch / "dirty.tar.zst").write_bytes(b"corrupted")
c_res = run([WS_RESTORE, str(corrupt_arch), str(TMP / "restored-bad")], env=env, check=False)
if c_res.returncode != 0:
    ok("ws-restore refuses corrupted archive checksum")
else:
    bad("ws-restore corrupted checksum", "returned 0")


# --- 2. ws-sandbox lifecycle scenarios ---
home2, env2 = make_scratch_home("h2")
bare2, head2 = make_bare_repo(home2 / "git", "app", env2)
sb_root = home2 / "sandboxes"

# Case 6: Clean run destroys sandbox and injects shared cache env
run([
    WS_SANDBOX, "run", "--repo", "app", "--task", "clean", "--min-free-gb", "0", "--",
    "sh", "-c", 'test -f hello.txt && test -n "$CARGO_TARGET_DIR" && test -n "$WS_SANDBOX_DIR"'
], env=env2)
if list(sb_root.iterdir()) == []:
    ok("ws-sandbox run clean exit removes sandbox and injects cache env")
else:
    bad("ws-sandbox clean exit", f"leftovers={list(sb_root.iterdir())}")

# Case 7: Dirty run auto-archives unpushed commit + WIP file, then removes sandbox
run([
    WS_SANDBOX, "run", "--repo", "app", "--task", "dirty", "--min-free-gb", "0", "--",
    "sh", "-c",
    'git config user.email t@e.com && git config user.name T && '
    'echo a > a.om && git add a.om && git commit -q -m c && echo w > w.om'
], env=env2)
sb_rows = [json.loads(l) for l in (home2 / "workspace-archive" / "index.jsonl").read_text().splitlines() if l.strip()]
sb_dirty = [r for r in sb_rows if "dirty" in r["path"]]
if list(sb_root.iterdir()) == [] and len(sb_dirty) == 1:
    r_sb = TMP / "restored-sb"
    run([WS_RESTORE, sb_dirty[0]["archive_dir"], str(r_sb)], env=env2)
    if (r_sb / "a.om").read_text() == "a\n" and (r_sb / "w.om").read_text() == "w\n":
        ok("ws-sandbox dirty exit auto-archives and restores cleanly")
    else:
        bad("ws-sandbox dirty restore", "file mismatch")
else:
    bad("ws-sandbox dirty exit", f"left={list(sb_root.iterdir())} rows={sb_rows}")

# Case 8: Exact-head review passes, short/wrong head refused
run([
    WS_SANDBOX, "review", "--repo", "app", "--head", head2, "--min-free-gb", "0", "--",
    "sh", "-c", f'test "$(git rev-parse HEAD)" = "{head2}"'
], env=env2)
r_short = run([WS_SANDBOX, "review", "--repo", "app", "--head", head2[:8], "--min-free-gb", "0", "--", "true"], env=env2, check=False)
r_wrong = run([WS_SANDBOX, "review", "--repo", "app", "--head", "0"*40, "--min-free-gb", "0", "--", "true"], env=env2, check=False)
if list(sb_root.iterdir()) == [] and r_short.returncode == 2 and r_wrong.returncode != 0:
    ok("ws-sandbox review enforces 40-hex exact head and destroys tree on exit")
else:
    bad("ws-sandbox review", f"short={r_short.returncode} wrong={r_wrong.returncode}")

# Case 9: Admission floor refusal + dead-lease auto-reap
r_floor = run([WS_SANDBOX, "run", "--repo", "app", "--min-free-gb", "99999999", "--", "true"], env=env2, check=False)
dead_sb = sb_root / "run-dead-0"
run(["git", "--git-dir", str(bare2), "worktree", "add", "-q", "--detach", str(dead_sb), "main"], env=env2)
(dead_sb / "orphan.om").write_text("saved\n")
dead_lease = sb_root / "run-dead-0.lease.json"
dead_lease.write_text(json.dumps({
    "pid": 99999999, "mode": "run", "task": "dead",
    "bare_repo": str(bare2), "sandbox_dir": str(dead_sb),
}))
run([WS_SANDBOX, "reap-dead"], env=env2)
if r_floor.returncode == 2 and not dead_sb.exists() and not dead_lease.exists():
    ok("ws-sandbox enforces disk admission floor and reaps dead leases")
else:
    bad("ws-sandbox floor/reap", f"floor={r_floor.returncode} dead={dead_sb.exists()}")


# --- 3. Mutation tests (break each tool once; tests MUST catch it) ---
mut_dir = TMP / "mutants"
mut_dir.mkdir()

# Mutant 1: disable checksum check in ws-restore -> corrupted archive must wrongly succeed
m_restore = mut_dir / "ws-restore"
src_restore = WS_RESTORE.read_text()
mut_restore = src_restore.replace("if actual != expected:", "if False:")
assert mut_restore != src_restore
m_restore.write_text(mut_restore)
os.chmod(m_restore, 0o755)
m1 = run([m_restore, str(corrupt_arch), str(TMP / "mut1-out")], env=env, check=False)
# Tar extraction fails on garbage bytes, so test with valid tar + tampered meta checksum!
tamper_arch = TMP / "tamper-arch"
shutil.copytree(arch_dir, tamper_arch)
tmeta = json.loads((tamper_arch / "meta.json").read_text())
tmeta["checksums"]["dirty.tar.zst"] = "0" * 64
(tamper_arch / "meta.json").write_text(json.dumps(tmeta))
real_refuse = run([WS_RESTORE, str(tamper_arch), str(TMP / "real-tamper")], env=env, check=False)
mut_accept = run([m_restore, str(tamper_arch), str(TMP / "mut1-tamper")], env=env, check=False)
mutants += 1
if real_refuse.returncode != 0 and mut_accept.returncode == 0:
    ok("mutant 1 (ws-restore checksum check disabled) caught")
else:
    bad("mutant 1", f"real={real_refuse.returncode} mut={mut_accept.returncode}")

# Mutant 2: disable 40-hex head check in ws-sandbox -> short head wrongly accepted
m_sandbox = mut_dir / "ws-sandbox"
src_sandbox = WS_SANDBOX.read_text()
mut_sandbox = src_sandbox.replace('if not re.fullmatch(r"[0-9a-f]{40}", expect_head):', "if False:")
mut_sandbox = mut_sandbox.replace("if expect_head is not None and actual_head != expect_head:", "if False:")
assert mut_sandbox != src_sandbox
m_sandbox.write_text(mut_sandbox)
os.chmod(m_sandbox, 0o755)
mut2 = run([m_sandbox, "review", "--repo", "app", "--head", head2[:8], "--min-free-gb", "0", "--", "true"], env=env2, check=False)
mutants += 1
if r_short.returncode == 2 and mut2.returncode == 0:
    ok("mutant 2 (ws-sandbox exact-head check disabled) caught")
else:
    bad("mutant 2", f"real={r_short.returncode} mut={mut2.returncode}")

# Mutant 3: disable min-age-days guard in ws-reap -> recent checkout wrongly deleted
m_reap = mut_dir / "ws-reap"
src_reap = WS_REAP.read_text()
mut_reap = src_reap.replace("if age_days < args.min_age_days:", "if False:")
assert mut_reap != src_reap
m_reap.write_text(mut_reap)
os.chmod(m_reap, 0o755)
home3, env3 = make_scratch_home("h3")
bare3, _ = make_bare_repo(home3 / "git", "m3", env3)
fresh_c = home3 / "workspace" / "fresh-task"
run(["git", "clone", "-q", str(bare3), str(fresh_c)], env=env3)
run([m_reap, "--root", str(home3 / "workspace"), "--min-age-days", "7", "--apply"], env=env3)
mutants += 1
if c_recent.exists() and not fresh_c.exists():
    ok("mutant 3 (ws-reap min-age-days guard disabled) caught")
else:
    bad("mutant 3", f"real_recent={c_recent.exists()} mut_fresh={fresh_c.exists()}")

print(f"\nTEST {'PASS' if fails == 0 else 'FAIL'} ws-hygiene cases={cases} mutants={mutants} fails={fails}")
sys.exit(0 if fails == 0 else 1)
PY
