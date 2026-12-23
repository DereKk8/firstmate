#!/usr/bin/env bash
# Static contract tests for conditional instruction owners introduced before the
# AGENTS.md reduction pass.
# shellcheck disable=SC2016
set -u

# shellcheck source=tests/lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

DIAG="$ROOT/.agents/skills/diagnostic-reasoning/SKILL.md"
PROJECT="$ROOT/.agents/skills/project-management/SKILL.md"
REFACTOR_REVIEW="$ROOT/.agents/skills/refactor-review/SKILL.md"
EXPLAIN="$ROOT/.agents/skills/explain-mate/SKILL.md"
EXPLAIN_BRIEF="$ROOT/.agents/skills/explain-mate/explainer-brief.md"
HARNESS="$ROOT/.agents/skills/harness-adapters/references/common/model-and-effort.md"
CLAUDE="$ROOT/.agents/skills/harness-adapters/references/harness/claude.md"
CODEX="$ROOT/.agents/skills/harness-adapters/references/harness/codex.md"
OPENCODE="$ROOT/.agents/skills/harness-adapters/references/harness/opencode.md"
PI="$ROOT/.agents/skills/harness-adapters/references/harness/pi.md"
GROK="$ROOT/.agents/skills/harness-adapters/references/harness/grok.md"
CODING="$ROOT/.agents/skills/firstmate-coding-guidelines/SKILL.md"
RECOVERY="$ROOT/.agents/skills/stuck-crewmate-recovery/SKILL.md"
SECONDMATE="$ROOT/.agents/skills/secondmate-provisioning/SKILL.md"
CONFIG="$ROOT/docs/configuration.md"
AGENTS="$ROOT/AGENTS.md"
BRIEF="$ROOT/bin/fm-brief.sh"
BOOTSTRAP="$ROOT/bin/fm-bootstrap.sh"

test_new_skill_metadata_and_triggers() {
  local skill name count
  for pair in "diagnostic-reasoning:$DIAG" "project-management:$PROJECT"; do
    name=${pair%%:*}
    skill=${pair#*:}
    assert_present "$skill" "$name skill is missing"
    assert_grep "name: $name" "$skill" "$name skill metadata has the wrong name"
    assert_grep "user-invocable: false" "$skill" "$name skill must not be user-invocable"
    assert_grep "  internal: true" "$skill" "$name skill must be internal"
    count=$(grep -Fc -- "- \`$name\` -" "$ROOT/AGENTS.md")
    [ "$count" -eq 1 ] || fail "$name must have exactly one AGENTS.md trigger entry, found $count"
  done
  assert_grep 'Load before scoping a reported bug and before acting on a diagnostic report.' "$DIAG" \
    "diagnostic skill metadata lost its precise load trigger"
  assert_grep '`diagnostic-reasoning` - load before scoping a reported bug and before acting on a diagnostic report.' "$ROOT/AGENTS.md" \
    "AGENTS.md lost the diagnostic-reasoning trigger"
  assert_grep 'Load before adding, creating, removing, or initializing a project.' "$PROJECT" \
    "project-management skill metadata lost its precise load trigger"
  assert_grep '`project-management` - load before adding, creating, removing, or initializing a project.' "$ROOT/AGENTS.md" \
    "AGENTS.md lost the project-management trigger"
  pass "new internal skills have one precise AGENTS.md trigger each"
}

test_refactor_review_owner_is_internal_and_one_shot() {
  local count
  assert_present "$REFACTOR_REVIEW" "refactor-review skill is missing"
  assert_grep 'name: refactor-review' "$REFACTOR_REVIEW" "refactor-review metadata has the wrong name"
  assert_grep 'user-invocable: true' "$REFACTOR_REVIEW" "refactor-review must be user-invocable"
  assert_grep '  internal: true' "$REFACTOR_REVIEW" "refactor-review must remain internal"
  count=$(grep -Fc -- '- `refactor-review` -' "$AGENTS")
  [ "$count" -eq 1 ] || fail "refactor-review must have exactly one AGENTS.md trigger entry, found $count"
  assert_grep 'one-shot and never automatic' "$AGENTS" "refactor-review trigger must reject automatic invocation"
  assert_grep '/refactor-review' "$CONFIG" "docs/configuration.md must expose refactor-review"
  assert_grep '"path": ".agents/skills/refactor-review/SKILL.md"' "$ROOT/docs/documentation-audiences.json" \
    "documentation inventory must classify refactor-review"
  assert_absent "$ROOT/skills/refactor-review" \
    "refactor-review must not be published as a public skill"
  for phrase in \
    'immutable source commit' \
    'before merge' \
    'at most three recommendations' \
    'at most five dispatch cards' \
    'decision-hold-lifecycle' \
    'recommendation is not implementation authority'; do
    assert_grep "$phrase" "$REFACTOR_REVIEW" "refactor-review owner is missing '$phrase'"
  done
  pass "refactor-review is one-shot, internal, discoverable, and owns its review contract"
}

test_explain_skill_contract() {
  local count
  assert_present "$EXPLAIN" "explain skill is missing"
  assert_absent "$EXPLAIN_BRIEF" "explainer-brief.md template must be removed"
  assert_grep 'name: explain' "$EXPLAIN" "explain metadata has the wrong name"
  assert_grep 'user-invocable: true' "$EXPLAIN" "explain must be user-invocable"
  assert_grep '  internal: true' "$EXPLAIN" "explain must remain internal"
  assert_absent "$ROOT/skills/explain-mate" "explain must not be published as a public skill"
  count=$(grep -Fc 'When the captain invokes `/explain-mate`, load the `explain-mate` skill' "$AGENTS")
  [ "$count" -eq 1 ] || fail "explain must have exactly one AGENTS.md trigger entry, found $count"
  assert_grep '"path": ".agents/skills/explain-mate/SKILL.md"' "$ROOT/docs/documentation-audiences.json" \
    "documentation inventory must classify explain"
  assert_no_grep '"path": ".agents/skills/explain-mate/explainer-brief.md"' "$ROOT/docs/documentation-audiences.json" \
    "documentation inventory must not contain deleted explainer-brief"
  for phrase in \
    'The setup' \
    'The gap' \
    'A story' \
    'Why it matters' \
    'The options' \
    'The real underlying question' \
    'The recommendation and direct question' \
    'without spawning a worker' \
    '`AGENTS.md` section 9'; do
    assert_grep "$phrase" "$EXPLAIN" "explain skill is missing '$phrase'"
  done
  for banned in \
    'explainer mate' \
    'explainer-brief' \
    'lavish-axi' \
    'data/explain/' \
    'concept-ledger'; do
    assert_no_grep "$banned" "$EXPLAIN" "explain skill retained old behavior term '$banned'"
  done
  if grep -q "$(printf '\342\200\224')" "$EXPLAIN"; then
    fail "explain skill contains an em dash"
  fi
  pass "explain skill is internal, user-invocable, and owns the seven-part decision explanation contract"
}

test_diagnostic_owner_covers_causal_procedure() {
  assert_grep "single owner of Firstmate's bug-diagnosis reasoning procedure" "$DIAG" \
    "diagnostic skill does not declare ownership"
  for phrase in \
    "end-to-end reproduction aligned with the real user path" \
    "initiating trigger" \
    "masking condition" \
    "visible symptom" \
    "proven path" \
    "relevant history" \
    "smallest counterfactual" \
    "disconfirming evidence"; do
    assert_grep "$phrase" "$DIAG" "diagnostic owner is missing '$phrase'"
  done
  assert_grep "evidence, not authorization to change code" "$DIAG" \
    "diagnostic owner lost the diagnosis-only authority boundary"
  assert_grep "fix-at-discovery rule" "$DIAG" \
    "diagnostic owner lost the confirmed-defect dispatch rule"
  pass "diagnostic-reasoning owns the approved evidence procedure"
}

test_project_management_owner_covers_guarded_operations() {
  assert_grep "single owner of Firstmate's project-management procedure" "$PROJECT" \
    "project-management skill does not declare ownership"
  for phrase in \
    'bin/fm-project-mode.sh' \
    '`no-mistakes`' \
    '`direct-PR`' \
    '`local-only`' \
    'Default it off' \
    'Creating a GitHub repository is outward-facing.' \
    "captain's explicit consent" \
    'Never issue a raw removal command from Firstmate.' \
    'no-mistakes init && no-mistakes doctor'; do
    assert_grep "$phrase" "$PROJECT" "project-management owner is missing '$phrase'"
  done
  pass "project-management owns registry, delivery posture, consent, initialization, and removal safety"
}

test_generic_effort_fallback_respects_precedence() {
  local section
  section=$(awk '
    /^Effort precedence is / { found = 1 }
    found && /^## / { exit }
    found { print }
  ' "$HARNESS")
  assert_contains "$section" "Effort precedence is a per-task captain instruction, then applicable dispatch profile or secondmate pin, then the fallback below." \
    "effort rubric lost per-task captain precedence"
  assert_contains "$section" "applicable dispatch profile or secondmate pin" \
    "effort rubric lost standing configuration precedence"
  assert_contains "$section" 'Use `low` for well-understood work' \
    "effort rubric lost its low fallback"
  assert_contains "$section" '`xhigh` for ambiguous investigation or design' \
    "effort rubric lost its xhigh fallback"
  assert_contains "$section" "Choose intermediate levels as complexity, uncertainty, blast radius, or open-ended reasoning rises." \
    "effort rubric lost proportional intermediate levels"
  assert_contains "$section" 'Never select `max` through this fallback; only an explicit per-task or standing captain preference permits it.' \
    "effort rubric permits max without an explicit captain preference"
  if printf '%s\n' "$section" | grep -qi sol; then
    fail "generic effort fallback must not contain Sol-specific policy"
  fi
  pass "generic effort fallback applies only below captain and standing configuration"
}

test_agent_owned_quota_array_dispatch_contract() {
  local phrase
  for phrase in \
    'Firstmate alone resolves a matched profile array' \
    'TOON-then-`--json` fallback only for genuine ambiguity' \
    'evaluate every configured candidate against that current output' \
    "choose under the skill's \`preferred_provider\` procedure with inspectable \`spendPriority\` as the one quota-perspective ranker" \
    'never omit a candidate, guess, fall back silently, or call the result quota-informed' \
    'Preserve malformed profile configuration as an actionable error' \
    "preserve the captain's strongest-reasoning class rather than silently downgrading it" \
    'Break genuine evidence ties without array-order or harness bias' \
    '`quota-axi` owns how model or product windows relate to bounding account windows' \
    'that skill is the single owner of the TOON-first spendPriority selection procedure'; do
    assert_grep "$phrase" "$AGENTS" "array-dispatch contract lost '$phrase'"
  done

  assert_grep '| Model | `--model <model>`; discover through the interactive `/model` picker, with alias or full-name shape documented by `claude --help`. |' "$CLAUDE" \
    "model discovery guidance lost Claude's interactive picker"
  assert_grep '| Model discovery | Open the current interactive session' "$CODEX" \
    "model discovery guidance lost Codex's interactive picker"
  assert_grep '| Model discovery | Run `opencode models` to list available provider/model identifiers; OpenCode 2.0.21 no longer accepts a provider positional argument. |' "$OPENCODE" \
    "model discovery guidance lost OpenCode's model listing"
  assert_grep '| Model discovery | Run the selected executable as `<executable> --list-models [search]`; Pi' "$PI" \
    "model discovery guidance lost Pi's model listing"
  assert_grep '| Model | `--model <model>`; discover current account models with `grok models`. |' "$GROK" \
    "model discovery guidance lost Grok's model listing"
  assert_grep "For an unfamiliar namespace, establish support and provider identity from that harness's CLI help, model listing, or current documentation." "$HARNESS" \
    "model discovery guidance lost unfamiliar-namespace discovery"
  assert_grep 'An unreachable surface establishes nothing; report uncertainty instead of a verdict.' "$HARNESS" \
    "model discovery guidance lost uncertainty handling"
  assert_grep 'Treat model and provider knowledge as current discovery, not a permanent namespace or mapping.' "$HARNESS" \
    "model discovery guidance permits a fixed provider table"
  assert_grep '`quota-array-dispatch` owns the completion-aware profile-array selection procedure' "$CONFIG" \
    "configuration docs do not point to the agent-owned array procedure"
  assert_grep 'quota-axi is required for the' "$BOOTSTRAP" \
    "bootstrap docs lost the quota-axi dependency pointer"
  assert_grep 'agent-owned dispatch-profile array procedure in AGENTS.md section 4 and .agents/skills/quota-array-dispatch/SKILL.md.' "$BOOTSTRAP" \
    "bootstrap docs do not point to the agent-owned array procedure"
  pass "firstmate directly compares every quota candidate with authoritative model discovery"
}

test_shared_authoring_requirements_are_owned() {
  assert_grep "review every affected supported primary harness and runtime backend" "$CODING" \
    "coding guidance lost the supported compatibility matrix review"
  assert_grep "prefer deterministic and idempotent enforcement over relying on agent memory alone" "$CODING" \
    "coding guidance lost deterministic idempotent enforcement"
  assert_grep "critical safety, routing, startup, and supervision infrastructure" "$CODING" \
    "coding guidance lost the critical infrastructure scope"
  pass "firstmate-coding-guidelines owns compatibility review and deterministic enforcement"
}

test_secondmate_registry_contract_stays_concise() {
  local guidance routing_section schema_line
  routing_section=$(awk '
    /^## Routing table$/ { found = 1 }
    found && /^## Charter and seed$/ { exit }
    found { print }
  ' "$SECONDMATE")
  guidance=$(awk '
    /^## Routing table$/ { found = 1 }
    found && /^## Backlog handoff$/ { exit }
    found { print }
  ' "$SECONDMATE")
  schema_line="- <id> - <one-sentence charter summary> (home: <absolute-home-path>; scope: <natural-language responsibility>; projects: <project-a>, <project-b>; added <date>)"
  assert_contains "$routing_section" "$schema_line" \
    "secondmate routing table lost the parser-compatible single-line schema"
  assert_contains "$routing_section" "Each registry entry stays concise and single-line" \
    "secondmate routing table no longer requires concise single-line entries"
  assert_contains "$routing_section" "genuinely domain-specific hard rules" \
    "secondmate routing table no longer limits extra prose to domain-specific hard rules"
  assert_contains "$routing_section" "The home-seeded \`data/charter.md\` is the sole owner of boilerplate idle-by-default behavior, the normal delegation lifecycle, and standard escalation contracts" \
    "secondmate routing table lost the explicit charter ownership pointer"
  assert_contains "$routing_section" "no extra registry pointer field is needed" \
    "secondmate routing table no longer explains why the existing home field is the charter pointer"
  for phrase in \
    "go idle and wait silently" \
    "Act only on tasks" \
    "never spawn a survey" \
    "run normal firstmate bootstrap" \
    "escalation back to the main firstmate status file" \
    "requests-from-main-firstmate contract" \
    "waits for routed tasks, never self-initiating a survey or audit" \
    "marked supervisor requests return through status" \
    "unmarked captain messages stay conversational"; do
    if printf '%s\n' "$guidance" | grep -F "$phrase" >/dev/null; then
      fail "secondmate provisioning guidance restated charter boilerplate: $phrase"
    fi
  done
  pass "secondmate registry guidance keeps concise routes and points to the charter"
}

test_state_startup_and_ordinary_recovery_placement() {
  assert_grep "single owner of the top-level operational-home layout" "$CONFIG" \
    "configuration docs do not own the operational state layout"
  assert_grep "header is the single owner of session-start ordering" "$CONFIG" \
    "session-start mechanism is not assigned to the script header"
  assert_grep "Ordinary dead-direct-report recovery is owned by \`stuck-crewmate-recovery\`" "$CONFIG" \
    "D05 ordinary recovery placement is missing"
  assert_grep "## Session-start reconciliation for a dead ordinary direct report" "$RECOVERY" \
    "stuck-crewmate-recovery lacks the dead ordinary direct-report procedure"
  assert_grep "treehouse status" "$RECOVERY" \
    "ordinary recovery lost treehouse inventory inspection"
  assert_grep "recorded \`orca_worktree_id=\` and \`terminal=\`" "$RECOVERY" \
    "ordinary recovery lost Orca inventory inspection"
  assert_grep "session-start digest reports an ordinary direct report's endpoint dead or its metadata has no window" "$AGENTS" \
    "AGENTS.md does not trigger ordinary dead-report recovery"
  pass "state, startup, and ordinary recovery have focused owners and triggers"
}

test_compressed_agents_owner_map() {
  assert_grep '`docs/configuration.md` is the single owner of the top-level operational-home layout' "$AGENTS" \
    "AGENTS.md lost the state-layout owner pointer"
  assert_grep 'header is the single owner of composed commands, ordering, and digest contents' "$AGENTS" \
    "AGENTS.md lost the session-start owner pointer"
  assert_grep '`docs/configuration.md` owns dispatch-profile and runtime-backend schemas' "$AGENTS" \
    "AGENTS.md lost the dispatch-schema owner pointer"
  assert_grep 'That skill owns registry syntax, delivery-mode selection' "$AGENTS" \
    "AGENTS.md lost the project-management owner pointer"
  assert_grep 'The delivery lifecycle is an always-loaded operational contract' "$AGENTS" \
    "AGENTS.md no longer owns the delivery lifecycle"
  assert_grep 'Fleet supervision is an always-loaded operational contract' "$AGENTS" \
    "AGENTS.md no longer owns fleet supervision"
  assert_grep '`.tasks.toml`, `docs/configuration.md`, and current `tasks-axi --help` own the backlog schema' "$AGENTS" \
    "AGENTS.md lost the backlog-mechanics owner pointer"
  assert_grep '`bin/fm-brief.sh` and its help own scaffold syntax' "$AGENTS" \
    "AGENTS.md lost the brief-mechanics owner pointer"
  assert_grep '`docs/configuration.md` owns activation, generated state, cadence, wire protocol' "$AGENTS" \
    "AGENTS.md lost the X-mode mechanics owner pointer"
  pass "compressed AGENTS.md records the approved one-owner map"
}

test_intake_reuses_evidence_and_parallelizes_safe_work() {
  for phrase in \
    'consult existing reports and established evidence' \
    'remaining bounded research inside it' \
    'unresolved uncertainty could materially change whether or what to build' \
    'relay it without a design-only scout' \
    'ask one concise implementation question when useful' \
    'Never both present a likely-enough solution' \
    'overlap as a risk signal rather than an automatic reason to wait' \
    'independently implemented and validated' \
    'selected delivery path can reconcile ordinary rebases or conflicts' \
    'Serialize only for a true semantic dependency' \
    'shared mutable external state' \
    'incompatible concurrent migration' \
    'same-file editing alone is insufficient' \
    'genuine blockers remain durable'; do
    assert_grep "$phrase" "$AGENTS" "intake contract lost '$phrase'"
  done
  assert_grep 'dispatch isolated work immediately with no concurrency cap' "$AGENTS" \
    "intake contract lost unbounded safe parallel dispatch"
  assert_grep 'captain explicitly requests a separate knowledge or design deliverable' "$AGENTS" \
    "intake contract lost captain-requested separate scouts"
  assert_grep 'When implementation is separately authorized, promote the existing scout' "$AGENTS" \
    "intake contract lost genuine scout promotion"
  pass "intake reuses evidence, reserves scouts for uncertainty, and parallelizes safe work"
}

test_compressed_agents_retains_authority_and_supervision_safety() {
  for phrase in \
    'A lock-refused session must not spawn, steer, merge, drain the wake queue' \
    'A diagnostic request, report, or recommendation is evidence, not authorization to change code, and implementation requires a separate request or other clear implementation scope.' \
    'A pre-existing finding in Firstmate itself, which is a fork, is neither fixed nor dispatched, while a defect a change introduces is always fixed in that change: firstmate reports it to the captain in its next reply.' \
    'Fix-at-discovery rule: a defect a worker or review discovers in the project being worked is clear implementation scope' \
    'The selected delivery path owns its own rigor.' \
    'When no-mistakes is selected, no-mistakes alone owns review, fixes, tests, documentation, push, PR, and CI; otherwise follow the faster path without adding an independent reviewer.' \
    'Never hold work outside no-mistakes for a manual clean verdict, stack serial manual reviews, or infer authority for one from security, architecture, or risk alone.' \
    'A separate review or audit is allowed only when the captain explicitly requests that deliverable or the authorized task is a knowledge-only review; one named question remains scoped to that question.' \
    'If fast-path risk needs more rigor, escalate whether to use no-mistakes instead of inventing a manual gate.' \
    '**local-only** has the worker stop with a clean ready branch, then waits for the configured merge authority' \
    'A status line is a wake event, not current state' \
    'keep exactly one live supervision cycle' \
    'Never broadly kill watchers' \
    'While `state/.afk` exists, the daemon owns supervision' \
    'post the final completion follow-up before teardown'; do
    assert_grep "$phrase" "$AGENTS" "compressed AGENTS.md lost safety phrase '$phrase'"
  done
  assert_no_grep 'Firstmate does not personally review code or deliverables' "$AGENTS" \
    "AGENTS.md retained the weaker duplicate review prohibition"
  assert_no_grep 'firstmate reviews your branch' "$AGENTS" \
    "AGENTS.md retained a personal branch-review requirement"
  assert_no_grep 'firstmate reviews, captain approves' "$BRIEF" \
    "generated brief retained a stacked personal-review requirement"
  if grep -q "$(printf '\342\200\224')" "$AGENTS"; then
    fail "AGENTS.md contains an em dash"
  fi
  pass "compressed AGENTS.md retains authority, supervision, AFK, and X safety"
}

test_new_skill_metadata_and_triggers
test_refactor_review_owner_is_internal_and_one_shot
test_explain_skill_contract
test_diagnostic_owner_covers_causal_procedure
test_project_management_owner_covers_guarded_operations
test_generic_effort_fallback_respects_precedence
test_agent_owned_quota_array_dispatch_contract
test_shared_authoring_requirements_are_owned
test_secondmate_registry_contract_stays_concise
test_state_startup_and_ordinary_recovery_placement
test_compressed_agents_owner_map
test_intake_reuses_evidence_and_parallelizes_safe_work
test_compressed_agents_retains_authority_and_supervision_safety
