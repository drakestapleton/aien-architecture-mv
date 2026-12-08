#!/usr/bin/env bash
# test-ws-hygiene.sh: offline verification of ws-reap, ws-restore, and ws-sandbox
# in a scratch HOME (never reads or writes the real ~/workspace, ~/git, or ~/handoffs).
# Covers all review B1-B6 and N1-N11 scenarios plus mutants that must fail their checks.
# Usage: bash tools/ops/test-ws-hygiene.sh   exit 0 all pass, 1 any fail.
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
T=$(mktemp -d "${TMPDIR:-/tmp}/test-ws-hygiene.XXXXXX")
trap 'rm -rf "$T"' EXIT

python3 - "$HERE" "$T" <<'PY'
import json
import os
import shutil
import signal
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
    pb = os.fsencode(path)
    for cur, dirs, files in os.walk(pb, followlinks=False):
        for n in files + dirs:
            try:
                os.utime(os.path.join(cur, n), (ts, ts), follow_symlinks=False)
            except OSError:
                pass
    os.utime(pb, (ts, ts))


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
    (seed / "src").mkdir()
    (seed / "src" / "lib.om").write_text("v1\n")
    (seed / "hello.txt").write_text("v1\n")
    (seed / ".gitignore").write_text("target/\n*.env\nresults/\n")
    run(["git", "-C", str(seed), "add", "."], env=env)
    run(["git", "-C", str(seed), "commit", "-q", "-m", "init"], env=env)
    run(["git", "-C", str(seed), "push", "-q", "origin", "HEAD:main"], env=env)
    run(["git", "-C", str(bare), "symbolic-ref", "HEAD", "refs/heads/main"], env=env)
    shutil.rmtree(seed)
    head = run(["git", "-C", str(bare), "rev-parse", "main"], env=env).stdout.strip()
    return bare, head


# =========================================================================
# 1. ws-reap & ws-restore core + Review #1 blocking cases (B1, B2, B3, N1, N11)
# =========================================================================
home, env = make_scratch_home("h1")
git_root = home / "git"
ws_root = home / "workspace"
arch_root = home / "workspace-archive"
bare, base_head = make_bare_repo(git_root, "demo", env)

# Clean stale clone (with only git-ignored regenerable target/)
c_clean = ws_root / "task-clean"
run(["git", "clone", "-q", str(bare), str(c_clean)], env=env)
(c_clean / "target").mkdir()
(c_clean / "target" / "big.o").write_bytes(b"X" * 1_048_576)
backdate(c_clean, 15)

# B1: Clone whose ONLY local data is git-ignored non-build files (.env, results/r.json)
c_ignored = ws_root / "task-ignored-only"
run(["git", "clone", "-q", str(bare), str(c_ignored)], env=env)
(c_ignored / "secret.env").write_text("API=keep\n")
(c_ignored / "results").mkdir()
(c_ignored / "results" / "r.json").write_text('{"ok": true}\n')
backdate(c_ignored, 15)

# B2: Hostile non-UTF-8 filename + leading-dash filename
c_nonutf8 = ws_root / "task-nonutf8"
run(["git", "clone", "-q", str(bare), str(c_nonutf8)], env=env)
bad_name_b = os.path.join(os.fsencode(c_nonutf8), b"\xffnotes.txt")
with open(bad_name_b, "wb") as f:
    f.write(b"non-utf8 payload\n")
(c_nonutf8 / "--remove-files").write_text("dash-name\n")
backdate(c_nonutf8, 15)

# B3: Untracked .cargo/config.toml, docs/build/plan.md, dist/out.txt MUST ALL be archived;
# AND nested git repo inside build/ or target/ MUST cause nested-git skip!
c_b3 = ws_root / "task-b3-config"
run(["git", "clone", "-q", str(bare), str(c_b3)], env=env)
(c_b3 / ".cargo").mkdir()
(c_b3 / ".cargo" / "config.toml").write_text("[build]\njobs = 4\n")
(c_b3 / "docs" / "build").mkdir(parents=True)
(c_b3 / "docs" / "build" / "plan.md").write_text("important plan\n")
(c_b3 / "dist").mkdir()
(c_b3 / "dist" / "note.txt").write_text("keep dist\n")
backdate(c_b3, 15)

c_nested_in_build = ws_root / "task-nested-in-build"
run(["git", "clone", "-q", str(bare), str(c_nested_in_build)], env=env)
nb = c_nested_in_build / "build" / "dep"
nb.mkdir(parents=True)
run(["git", "init", "-q", str(nb)], env=env)
backdate(c_nested_in_build, 15)

# Dirty + unpushed + read-only subdir
c_dirty = ws_root / "task-dirty"
run(["git", "clone", "-q", str(bare), str(c_dirty)], env=env)
run(["git", "-C", str(c_dirty), "config", "user.email", "t@example.com"], env=env)
run(["git", "-C", str(c_dirty), "config", "user.name", "Test"], env=env)
(c_dirty / "committed.txt").write_text("unpushed\n")
run(["git", "-C", str(c_dirty), "add", "committed.txt"], env=env)
run(["git", "-C", str(c_dirty), "commit", "-q", "-m", "unpushed"], env=env)
unpushed_sha = run(["git", "-C", str(c_dirty), "rev-parse", "HEAD"], env=env).stdout.strip()
(c_dirty / "hello.txt").write_text("dirty edit\n")
ro_dir = c_dirty / "ro_site"
ro_dir.mkdir()
(ro_dir / "index.html").write_text("ro\n")
os.chmod(ro_dir / "index.html", 0o444)
os.chmod(ro_dir, 0o555)
backdate(c_dirty, 15)

# N1: Deep in-place edit inside src/lib.om (top-level dir backdated 15d, src/lib.om fresh!)
c_deep_recent = ws_root / "task-deep-recent"
run(["git", "clone", "-q", str(bare), str(c_deep_recent)], env=env)
backdate(c_deep_recent, 15)
(c_deep_recent / "src" / "lib.om").write_text("edited just now\n")
# Backdate top-level dir & .git again so ONLY deep src/lib.om is fresh
ts_old = time.time() - 15 * 86400
os.utime(c_deep_recent, (ts_old, ts_old))

# Main clone, claim (including line mentioning "released" in description, not RELEASE column!),
# locked worktree, and active process
c_main = ws_root / "demo"
run(["git", "clone", "-q", str(bare), str(c_main)], env=env)
backdate(c_main, 15)

c_claimed = ws_root / "task-claimed"
run(["git", "clone", "-q", str(bare), str(c_claimed)], env=env)
backdate(c_claimed, 15)
(home / "handoffs" / "hive" / "CLAIMS.md").write_text(
    "2026-12-08 | CLAIM | laneA | ~/workspace/task-claimed checking released version\n"
)

c_locked = ws_root / "wt-locked"
run(["git", "-C", str(bare), "worktree", "add", "-q", "--detach", str(c_locked), "main"], env=env)
run(["git", "-C", str(bare), "worktree", "lock", str(c_locked)], env=env)
backdate(c_locked, 15)
backdate(bare / "worktrees" / "wt-locked", 15)

c_busy = ws_root / "task-busy"
run(["git", "clone", "-q", str(bare), str(c_busy)], env=env)
backdate(c_busy, 15)
sleeper = subprocess.Popen(["sleep", "30"], cwd=str(c_busy))

try:
    # Dry-run non-mutation
    idx_before = (c_clean / ".git" / "index").stat().st_mtime
    run([WS_REAP, "--root", str(ws_root), "--min-age-days", "7"], env=env)
    idx_after = (c_clean / ".git" / "index").stat().st_mtime
    if c_clean.exists() and abs(idx_after - idx_before) < 1e-6:
        ok("ws-reap dry-run preserves files and .git/index mtime")
    else:
        bad("ws-reap dry-run", f"{idx_before} -> {idx_after}")

    # Apply
    run([WS_REAP, "--root", str(ws_root), "--min-age-days", "7", "--apply"], env=env)

    # Check protections (B3 nested-in-build, N1 deep recent, N3 claim with "released" word, main, locked, busy)
    if (
        not c_clean.exists()
        and not c_ignored.exists()
        and not c_nonutf8.exists()
        and not c_b3.exists()
        and not c_dirty.exists()
        and c_nested_in_build.exists()
        and c_deep_recent.exists()
        and c_main.exists()
        and c_claimed.exists()
        and c_locked.exists()
        and c_busy.exists()
    ):
        ok("ws-reap guards protect nested-in-build (B3), deep-edit (N1), claim (N3), main, locked, active-proc")
    else:
        bad(
            "ws-reap guards",
            f"clean={c_clean.exists()} ign={c_ignored.exists()} nonutf8={c_nonutf8.exists()} "
            f"b3={c_b3.exists()} dirty={c_dirty.exists()} nested_build={c_nested_in_build.exists()} "
            f"deep_rec={c_deep_recent.exists()} main={c_main.exists()} claimed={c_claimed.exists()} "
            f"locked={c_locked.exists()} busy={c_busy.exists()}",
        )

    # Direct --target non-self-skip
    c_direct = ws_root / "task-direct"
    run(["git", "clone", "-q", str(bare), str(c_direct)], env=env)
    backdate(c_direct, 15)
    run([WS_REAP, "--target", str(c_direct), "--min-age-days", "7", "--apply"], env=env)
    if not c_direct.exists():
        ok("ws-reap --target does not falsely self-protect")
    else:
        bad("ws-reap --target", "still exists")
finally:
    sleeper.terminate()
    sleeper.wait()

rows = [json.loads(l) for l in (arch_root / "index.jsonl").read_text().splitlines() if l.strip()]
by_name = {Path(r["path"]).name: r for r in rows}

# Verify B1 restore: ignored secret.env & results/r.json MUST be archived and restored!
r_ign = TMP / "restored-ignored"
run([WS_RESTORE, by_name["task-ignored-only"]["archive_dir"], str(r_ign)], env=env)
if (
    by_name["task-ignored-only"]["reason"] == "dirty"
    and (r_ign / "secret.env").read_text() == "API=keep\n"
    and (r_ign / "results" / "r.json").read_text() == '{"ok": true}\n'
):
    ok("B1: git-ignored non-build files (.env, results/r.json) archived and restored")
else:
    bad("B1 ignored files", f"row={by_name.get('task-ignored-only')}")

# Verify B2 restore: non-UTF-8 filename & --remove-files preserved byte-for-byte!
r_nu = TMP / "restored-nonutf8"
run([WS_RESTORE, by_name["task-nonutf8"]["archive_dir"], str(r_nu)], env=env)
restored_bad_b = os.path.join(os.fsencode(r_nu), b"\xffnotes.txt")
if (
    os.path.isfile(restored_bad_b)
    and open(restored_bad_b, "rb").read() == b"non-utf8 payload\n"
    and (r_nu / "--remove-files").read_text() == "dash-name\n"
):
    ok("B2: non-UTF-8 filename and leading-dash filename preserved byte-for-byte")
else:
    bad("B2 non-UTF-8", f"exists={os.path.exists(restored_bad_b)}")

# Verify B3 restore: .cargo/config.toml, docs/build/plan.md, dist/note.txt ALL restored!
r_b3 = TMP / "restored-b3"
run([WS_RESTORE, by_name["task-b3-config"]["archive_dir"], str(r_b3)], env=env)
if (
    (r_b3 / ".cargo" / "config.toml").read_text() == "[build]\njobs = 4\n"
    and (r_b3 / "docs" / "build" / "plan.md").read_text() == "important plan\n"
    and (r_b3 / "dist" / "note.txt").read_text() == "keep dist\n"
):
    ok("B3: untracked .cargo/config.toml, docs/build/plan.md, dist/note.txt all archived and restored")
else:
    bad("B3 untracked config/build", "missing restored file")

# Verify dirty + incremental bundle + N11 (stripping checksum from meta.json MUST fail)
dirty_arch = Path(by_name["task-dirty"]["archive_dir"])
dirty_meta = json.loads((dirty_arch / "meta.json").read_text())
r_dirty = TMP / "restored-dirty"
run([WS_RESTORE, str(dirty_arch), str(r_dirty)], env=env)
if (
    dirty_meta["incremental_bundle"] is True
    and run(["git", "-C", str(r_dirty), "rev-parse", "HEAD"], env=env).stdout.strip() == unpushed_sha
    and (r_dirty / "committed.txt").read_text() == "unpushed\n"
    and (r_dirty / "hello.txt").read_text() == "dirty edit\n"
):
    ok("ws-restore round-trip recovers unpushed commit + dirty edits from incremental bundle")
else:
    bad("ws-restore dirty round-trip", str(dirty_meta))

# N11 + corrupted checksum test
strip_arch = TMP / "strip-meta-arch"
shutil.copytree(dirty_arch, strip_arch)
smeta = json.loads((strip_arch / "meta.json").read_text())
smeta["checksums"].pop("dirty.tar.zst", None)
(strip_arch / "meta.json").write_text(json.dumps(smeta))
r_strip = run([WS_RESTORE, str(strip_arch), str(TMP / "out-strip")], env=env, check=False)
if r_strip.returncode != 0:
    ok("N11: ws-restore refuses archive with artifact missing from meta.json checksums")
else:
    bad("N11 stripped checksum", "returned 0")


# =========================================================================
# 2. ws-sandbox lifecycle + Review #1 blocking cases (B4, B5, B6, N10)
# =========================================================================
home2, env2 = make_scratch_home("h2")
bare2, head2 = make_bare_repo(home2 / "git", "app", env2)
sb_root = home2 / "sandboxes"

# B4: Agent running `git checkout -B main && git commit` and `git switch -c agent-branch`
# MUST NOT move canonical bare repo's main or create branches in canonical bare repo!
run([
    WS_SANDBOX, "run", "--repo", "app", "--task", "b4-isolate", "--min-free-gb", "0", "--",
    "sh", "-c",
    'git config user.email t@e.com && git config user.name T && '
    'git checkout -q -B main && echo mut > mut.om && git add mut.om && git commit -q -m mut && '
    'git checkout -q -b agent-branch && '
    'test "${CARGO_TARGET_DIR##*/}" = "app"'
], env=env2)
after_head2 = run(["git", "-C", str(bare2), "rev-parse", "main"], env=env2).stdout.strip()
bare_branches = run(["git", "-C", str(bare2), "branch", "--format=%(refname:short)"], env=env2).stdout.splitlines()
bare_wt_dir = bare2 / "worktrees"
if after_head2 == head2 and bare_branches == ["main"] and not bare_wt_dir.exists():
    ok("B4 + N10: ws-sandbox isolates canonical store refs/branches and scopes CARGO_TARGET_DIR per repo")
else:
    bad("B4 store isolation", f"head={after_head2} branches={bare_branches} wt_exists={bare_wt_dir.exists()}")

# B5: Wrapper SIGKILLed while review child still runs -> reap-dead MUST NOT delete checkout under child!
wrapper = subprocess.Popen(
    [
        str(WS_SANDBOX), "review", "--repo", "app", "--head", head2, "--task", "b5-kill",
        "--min-free-gb", "0", "--", "sh", "-c", "sleep 20"
    ],
    env=env2,
    stdout=subprocess.PIPE,
    stderr=subprocess.PIPE,
)
lease_seen = None
for _ in range(50):
    leases = list(sb_root.glob("review-b5-kill-*.lease.json"))
    if leases:
        d = json.loads(leases[0].read_text())
        if d.get("child_pgid", 0) > 0:
            lease_seen = leases[0]
            break
    time.sleep(0.1)
assert lease_seen is not None, "b5 lease never appeared"
b5_data = json.loads(lease_seen.read_text())
b5_sb = Path(b5_data["sandbox_dir"])
b5_pgid = int(b5_data["child_pgid"])
os.kill(wrapper.pid, signal.SIGKILL)
wrapper.wait()
try:
    run([WS_SANDBOX, "reap-dead"], env=env2)
    still_there = b5_sb.is_dir() and lease_seen.is_file()
finally:
    try:
        os.killpg(b5_pgid, signal.SIGKILL)
    except ProcessLookupError:
        pass
    time.sleep(0.2)
run([WS_SANDBOX, "reap-dead"], env=env2)
gone_after_child_dead = (not b5_sb.exists()) and (not lease_seen.exists())
if still_there and gone_after_child_dead:
    ok("B5: reap-dead protects review checkout while orphaned child runs, then reaps once child exits")
else:
    bad("B5 orphaned review child", f"still_there={still_there} gone_after={gone_after_child_dead}")

# B6: Malformed/hostile lease (`{"pid": 0, "mode": "review"}` + escaping path) MUST NOT touch CWD or abort later leases!
canary = TMP / "b6-canary"
(canary / "sub").mkdir(parents=True)
(canary / "sub" / "keep.txt").write_text("do not delete\n")
(sb_root / "00-bad-empty.lease.json").write_text('{"pid": 0, "mode": "review"}\n')
(sb_root / "01-bad-escape.lease.json").write_text(json.dumps({
    "pid": 0, "mode": "review", "sandbox_dir": str(canary)
}))
# Also add a valid dead lease alphabetically AFTER the bad leases to verify loop continues!
valid_dead_sb = sb_root / "99-valid-dead"
run(["git", "clone", "-q", "--shared", str(bare2), str(valid_dead_sb)], env=env2)
(sb_root / "99-valid-dead.lease.json").write_text(json.dumps({
    "pid": 99999999, "child_pgid": 0, "mode": "run", "task": "after-bad",
    "bare_repo": str(bare2), "sandbox_dir": str(valid_dead_sb),
}))
r_b6 = run([WS_SANDBOX, "reap-dead"], cwd=canary, env=env2)
if (
    (canary / "sub" / "keep.txt").is_file()
    and not valid_dead_sb.exists()
    and not (sb_root / "99-valid-dead.lease.json").exists()
):
    ok("B6: bad/escaping leases never delete outside sandbox_root and do not abort later leases")
else:
    bad("B6 bad leases", f"canary={(canary/'sub'/'keep.txt').is_file()} valid_dead={valid_dead_sb.exists()}")

# Exact-head review pass + short/wrong head refusal + disk admission floor
r_ok = run([
    WS_SANDBOX, "review", "--repo", "app", "--head", head2, "--min-free-gb", "0", "--",
    "sh", "-c", f'test "$(git rev-parse HEAD)" = "{head2}"'
], env=env2)
r_short = run([WS_SANDBOX, "review", "--repo", "app", "--head", head2[:8], "--min-free-gb", "0", "--", "true"], env=env2, check=False)
r_wrong = run([WS_SANDBOX, "review", "--repo", "app", "--head", "0"*40, "--min-free-gb", "0", "--", "true"], env=env2, check=False)
r_floor = run([WS_SANDBOX, "run", "--repo", "app", "--min-free-gb", "99999999", "--", "true"], env=env2, check=False)
if r_ok.returncode == 0 and r_short.returncode == 2 and r_wrong.returncode != 0 and r_floor.returncode == 2:
    ok("ws-sandbox review enforces 40-hex exact head and disk admission floor")
else:
    bad("ws-sandbox head/floor", f"short={r_short.returncode} wrong={r_wrong.returncode} floor={r_floor.returncode}")


# =========================================================================
# 3. Mutation tests (break each guard once; tests MUST catch it)
# =========================================================================
mut_dir = TMP / "mutants"
mut_dir.mkdir()

# Mutant 1: disable checksum verification in ws-restore
m_restore = mut_dir / "ws-restore"
src_restore = WS_RESTORE.read_text()
mut_restore = src_restore.replace("if actual != expected:", "if False:")
assert mut_restore != src_restore
m_restore.write_text(mut_restore)
os.chmod(m_restore, 0o755)
tamper_arch = TMP / "tamper-arch"
shutil.copytree(dirty_arch, tamper_arch)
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

# Mutant 2: disable exact-head check in ws-sandbox review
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

# Mutant 3: disable --ignored=matching in ws-reap (re-introduces B1!)
m_reap_b1 = mut_dir / "ws-reap-b1"
src_reap = WS_REAP.read_text()
mut_reap_b1 = src_reap.replace('            "--ignored=matching",\n', "")
assert mut_reap_b1 != src_reap
m_reap_b1.write_text(mut_reap_b1)
os.chmod(m_reap_b1, 0o755)
home3, env3 = make_scratch_home("h3")
bare3, _ = make_bare_repo(home3 / "git", "m3", env3)
ign_c = home3 / "workspace" / "ign-mut"
run(["git", "clone", "-q", str(bare3), str(ign_c)], env=env3)
(ign_c / "secret.env").write_text("K=V\n")
backdate(ign_c, 15)
run([m_reap_b1, "--root", str(home3 / "workspace"), "--min-age-days", "7", "--apply"], env=env3)
m3_rows = [json.loads(l) for l in (home3 / "workspace-archive" / "index.jsonl").read_text().splitlines() if l.strip()]
mutants += 1
if len(m3_rows) == 1 and m3_rows[0]["reason"] == "clean-stored" and m3_rows[0]["archive_dir"] == "":
    ok("mutant 3 (ws-reap --ignored=matching removed -> B1 regression) caught")
else:
    bad("mutant 3", f"rows={m3_rows}")

# Mutant 4: disable min-age-days guard in ws-reap
m_reap_age = mut_dir / "ws-reap-age"
mut_reap_age = src_reap.replace("if age_days < args.min_age_days:", "if False:")
assert mut_reap_age != src_reap
m_reap_age.write_text(mut_reap_age)
os.chmod(m_reap_age, 0o755)
fresh_c = home3 / "workspace" / "fresh-task"
run(["git", "clone", "-q", str(bare3), str(fresh_c)], env=env3)
run([m_reap_age, "--root", str(home3 / "workspace"), "--min-age-days", "7", "--apply"], env=env3)
mutants += 1
if not fresh_c.exists():
    ok("mutant 4 (ws-reap min-age-days guard disabled) caught")
else:
    bad("mutant 4", "fresh checkout survived mutant")

print(f"\nTEST {'PASS' if fails == 0 else 'FAIL'} ws-hygiene cases={cases} mutants={mutants} fails={fails}")
sys.exit(0 if fails == 0 else 1)
PY
