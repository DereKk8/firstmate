# Upstream integration report

## Integration shape

This branch's merge of `upstream/main` is `d7c9a511539f839cd7f434d4e9f3155e820206ce`.
The first parent is `65905b3a94d80b55293aa28bfdbcf2161c4fb046`, which carries 219 fork commits that are not on upstream.
The second parent is `8bfcc8832d002f6d864d0ecd1454b2ee41f96808`, which carries the 45 upstream commits this merge integrates.
No named content was restored after the merge.
Each loss below was already present at the merge-base and unchanged on the fork, then removed or replaced on `upstream/main`.
The fork did change `bin/fm-bootstrap.sh` after the merge-base, but none of those changes touch the Treehouse lease probe.

## Merge content check

`git diff-tree --check -m -r --no-commit-id d7c9a511539f839cd7f434d4e9f3155e820206ce` exited 0.

A bare `bin/fm-merge-content-check.sh d7c9a511539f839cd7f434d4e9f3155e820206ce` exits 1 and lists the paths below.
The same command exits 0 with one `--allow` and one one-line `--reason` per path:

```
bin/fm-merge-content-check.sh d7c9a511539f839cd7f434d4e9f3155e820206ce \
  --allow .agents/skills/quota-array-dispatch/SKILL.md --reason "Upstream #8457 replaced the Claude-only section with '## Declared account lists' covering Claude and Codex account lists." \
  --allow bin/fm-bootstrap.sh --reason "Upstream #8718 replaced treehouse_supports_lease with treehouse_supports_required_flags, which also requires --root support." \
  --allow bin/fm-pr-check.sh --reason "Upstream #8786 changed pr_check_reported_url's body from a brace group to a subshell; the function is still defined." \
  --allow bin/fm-worker-account-lib.sh --reason "Upstream #8457 replaced fm_worker_account_claude_shed with the harness-generic fm_worker_account_shed." \
  --allow tests/fm-codex-stop-park.test.sh --reason "Upstream #8174 replaced the test with test_version_gate_selects_supported_numeric_releases when the gate began accepting newer Codex releases." \
  --allow tests/fm-session-start.test.sh --reason "Upstream #8554 replaced the test with test_reemit_fits_the_hook_output_cap_and_points_to_bulky_sections when the re-emit moved under the hook output cap."
```

| Path | Named content | Disposition |
| --- | --- | --- |
| `.agents/skills/quota-array-dispatch/SKILL.md` | `## Claude account list` | Upstream replacement: `## Declared account lists` (#8457). |
| `bin/fm-bootstrap.sh` | `treehouse_supports_lease` | Upstream replacement: `treehouse_supports_required_flags` (#8718). |
| `bin/fm-pr-check.sh` | `pr_check_reported_url` | Still defined; upstream changed its body to a subshell (#8786), which the checker does not detect. |
| `bin/fm-worker-account-lib.sh` | `fm_worker_account_claude_shed` | Upstream replacement: `fm_worker_account_shed` and `fm_worker_account_shed_vars` (#8457). |
| `tests/fm-codex-stop-park.test.sh` | `test_version_gate_selects_only_the_verified_cli` | Upstream replacement: `test_version_gate_selects_supported_numeric_releases` (#8174). |
| `tests/fm-session-start.test.sh` | `test_reemit_cue_survives_the_hook_output_preview` | Upstream replacement: `test_reemit_fits_the_hook_output_cap_and_points_to_bulky_sections` (#8554). |
