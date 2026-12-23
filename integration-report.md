# Upstream integration report

## Integration shape

This branch's merge of `upstream/main` is `37a9b1287de675de6b3153b0eefcc2a58a029363`.
The first parent is `8a905b96690f9ff3fabcfd16ba0b4c16e011aea9` (`origin/main`), which carries 223 fork commits that are not on upstream.
The second parent is `ed7ea46a36af068badcd1c2adbcd268f3e75cd55` (`upstream/main`), which carries the 93 upstream commits this merge integrates.
No named content was restored after the merge.
Each flagged name below was already present at the merge-base `8bfcc8832d002f6d864d0ecd1454b2ee41f96808`, then removed, moved, replaced, or reformatted on `upstream/main`.

## Merge content check

`git diff-tree --check -m -r --no-commit-id 37a9b1287de675de6b3153b0eefcc2a58a029363` exited 0.

A bare `bin/fm-merge-content-check.sh 37a9b1287de675de6b3153b0eefcc2a58a029363` exits 1 and lists the paths below.
The same command exits 0 with one `--allow` and one one-line `--reason` per path:

```
bin/fm-merge-content-check.sh 37a9b1287de675de6b3153b0eefcc2a58a029363 \
  --allow .agents/skills/afk/SKILL.md --reason 'upstream 127ad25a renamed the heading while fixing stale daemon cross references' \
  --allow bin/fm-composer-lib.sh --reason 'upstream #8938 (5950589d) replaced fm_composer_note_blocking_dialog when guarding composer input from Codex hook dialogs' \
  --allow bin/fm-pr-merge.sh --reason 'upstream #8958 (c0bce812) moved github_checks_not_green into bin/fm-pr-lib.sh; fm-pr-merge.sh still calls it' \
  --allow bin/fm-procevent.sh --reason 'upstream #9139 (f184e176) replaced cleanup_extension_binding_invocations with dead-runner reclaim' \
  --allow bin/fm-spawn.sh --reason 'upstream c573a705 (opt-in Herdr Core retention) removed spawn_lease_herdr_slot; no caller remains' \
  --allow bin/fm-task-inbox-lib.sh --reason 'false positive: upstream #9180 (1ad57ab7) changed fm_task_inbox_composer_holds body from { to (; function and callers present' \
  --allow README.md --reason 'README.md: upstream 901ede9d (docs: streamline and localize the Firstmate README) replaced the long README; fork skill rows moved to docs/configuration.md built-in skills' \
  --allow tests/fm-backend-herdr.test.sh --reason 'upstream e5a756e4 (Herdr passive captures within the pane viewport) replaced the two capture tests' \
  --allow tests/fm-backend.test.sh --reason 'upstream 8f57461c (agy antigravity binary detection) removed the hermes helper condition; no caller remains' \
  --allow tests/fm-composer-lib.test.sh --reason 'upstream #8938 (5950589d) removed the test with fm_composer_note_blocking_dialog'
```

| Path | Named content | Disposition |
| --- | --- | --- |
| `.agents/skills/afk/SKILL.md` | `## The daemon, where it still runs` | Upstream rename: `## The daemon, where it runs` (#8883). |
| `bin/fm-composer-lib.sh` | `fm_composer_note_blocking_dialog` | Upstream replacement while guarding composer input from Codex hook dialogs (#8938); no caller remains. |
| `bin/fm-pr-merge.sh` | `github_checks_not_green` | Upstream move to `bin/fm-pr-lib.sh`; `bin/fm-pr-merge.sh` still calls it (#8958). |
| `bin/fm-procevent.sh` | `cleanup_extension_binding_invocations` | Upstream replacement: `cleanup_extension_source_invocations`, with dead-runner reclaim (#9139). |
| `bin/fm-spawn.sh` | `spawn_lease_herdr_slot` | Upstream replacement: `spawn_lease_task_slot` (#9049); no caller of the old name remains. |
| `bin/fm-task-inbox-lib.sh` | `fm_task_inbox_composer_holds` | Still defined; upstream changed its body to a subshell (#9180), which the checker does not detect. |
| `README.md` | `## What it is`, `## Features`, `## Quick Start`, `### Requirements`, `### Recommended harnesses`, `### More backends`, `### Install and launch`, `### Talk to it`, `## How It Works`, `## Built-in skills`, `### Two-tier skill layout`, `## Documentation`, `## Star History` | Upstream replacement: the short README (901ede9d). The fork skill rows moved to `## Built-in skills` in `docs/configuration.md`. |
| `tests/fm-backend-herdr.test.sh` | `test_capture_calls_pane_read`, `test_capture_works_around_small_lines_bug` | Upstream replacement: `test_capture_caps_recent_read_to_viewport_rows`, `test_capture_falls_back_to_visible_after_empty_small_recent_read`, and `test_capture_falls_back_when_viewport_unavailable` (#8491). |
| `tests/fm-backend.test.sh` | `_backend_source_hermes_helper_condition` | Upstream removal (#8396); no caller remains. |
| `tests/fm-composer-lib.test.sh` | `test_dialog_note_skips_the_match_when_no_sink_is_set` | Upstream removal with `fm_composer_note_blocking_dialog` (#8938). |

## Deliberate fork differences

`README.md` and its 11 localized copies differ from upstream in one sentence, the merge-authority statement under "What it may touch".
Upstream names `+yolo` as the only exception to asking before a pull request merge.
This fork also names an active `/autopilot` grant, because hard rule 2 in `AGENTS.md` allows both.
Keep the `/autopilot` exception in all 12 files when a later upstream merge changes that sentence.
