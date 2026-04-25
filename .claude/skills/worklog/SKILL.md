---
name: worklog
description: Manually-invoked skill that records the work of a prompt turn into one of three log types (docwork / debug / dev), auto-selected by 4-Layer Signal Analysis (File → Tool → Prompt Intent → Output Outcome). Trigger when the user says things like "작업로그 기록해줘", "워크로그 업데이트", "이번 턴 로그 남겨줘", "로그 남겨줘". If an existing log file is present, append; otherwise create a new file from the matching template. Even for simple Q&A / confirmation / file-read-only turns, produce at least a short entry — never skip. For mixed cases, log to a primary log and cross-reference from the secondary. Templates live at `~/.claude/templates/{docwork-log,debug-log,dev-log}.md`. Save-path selection follows the project's existing folder and filename conventions.
---

# Worklog — Auto-type-selecting Work Log Skill

A logging skill that runs on user request. It analyses the nature of the current (or a specified) prompt via 4-Layer signal analysis, picks one of the three log types, and either appends to an existing file or creates a new one from the template.

## The problem this skill solves

When a complex maintenance task spans many prompts, small judgement calls like "this was just Q&A, I don't need to record it" accumulate, and **important decisions and execution history get lost**. This skill removes that judgement: the moment it is invoked, it runs the 4-Layer decision + template-based write, so every prompt — whatever its shape — ends up recorded in a structured form.

## Core capabilities

### 1. Automatic log-type selection

Even without an explicit "log this to X" instruction, 4-Layer Signal Analysis picks one of the three types. Low confidence → split the record across two logs instead of forcing a single type.

### 2. Three-log division of labour

| Type | Filename convention | Unit of record | Focus |
|------|---------------------|----------------|-------|
| **docwork-log** | `docwork-log.md`, `NN_worklog.md` | `## 프롬프트 #N` | Document / research / UI-spec / analysis / planning work — the flow of prompts |
| **debug-log** | `debug-log.md`, `NN_디버깅로그.md` | `### BUG-NNN` | Bugs / errors / failing tests / reviewer-flagged issues — "why it was wrong and how it was fixed" |
| **dev-log** | `dev-log.md`, `NN_개발로그.md` | `### N-M. subphase` | TDD cycles / phase progress / chronological record of files, commands, test results |

### 3. MANDATORY execution rules

- **One invocation = one log record** (no exceptions).
- Even for **simple Q&A or confirmation**, do not skip the 1–2 line entry.
- Execution timing: after the main response body is produced, as the **last tool call** of the turn (Write/Edit).
- Numbering must increment monotonically; skipped numbers are allowed, regression is not.
- When the user corrected or rejected, the "사용자 피드백" (user feedback) field is mandatory.
- **When Claude discovers and corrects its own prior mistake, the "Claude 자기 정정" (self-correction) field is mandatory** (transparency principle).

## How this skill is invoked

This skill is **manually invoked**. Fire it immediately when the user prompt includes expressions like:

| Category | Examples |
|----------|----------|
| Direct command | "작업로그 기록해줘", "워크로그 업데이트", "로그 남겨줘" |
| Compound | "이번 턴 로그로 정리해줘", "여기까지 작업 기록해줘" |
| Session start | "이 프로젝트 작업로그 시작하자", "워크로그 파일 만들어줘" |
| Backfill | "지금까지 했던 거 전부 작업로그로 써줘" |

If no such request appears, the skill does nothing.

---

## Phase 1: Context collection

At the moment of invocation, gather the material needed for the log entry from the current turn's context.

### Items to collect

1. **Original user prompt** — verbatim, no abbreviation.
2. **Tools called this turn** — name + count (e.g. Read ×3, Bash ×1, Write ×2).
3. **Chain / agent / skill usage** — which chain ran, which agents, which skills.
4. **Files created / modified / deleted** — path + action + concrete change.
5. **Test results** — passed/failed counts from Bash runs (if any).
6. **Errors / workarounds** — failed attempts, retries, alternative paths (if any).
7. **Design decisions** — the "why" for structural / code changes.
8. **User feedback** — verbatim user correction/rejection/redesign request + how you plan to reflect it.
9. **Claude self-correction** — when Claude detects an error in its own prior judgement: cause + correction + lesson for prevention.

### Collection principles

- Only use information reachable **within this turn's current context** — no extra tool calls. Re-reading files just to log bloats the turn.
- Material = what is already in Claude's context. If absent, mark "none".
- **No guessing** — if the tool count is uncertain, write "(approx.)" or omit.

## Phase 2: 4-Layer Signal Analysis

Decide between docwork / debug / dev by scanning four signal layers in order. Use the highest layer that gives a clear answer; fall through to the next only if the current layer is ambiguous.

### Layer 1: File Signals (highest)

The **extensions and path patterns of files touched this turn** are the strongest signal. If only .md files were touched without code, docwork is almost certain.

| File pattern | Type | Confidence |
|--------------|------|------------|
| `.md` (report / plan / UI-spec / policy / guide / prompt notes) | **docwork** | high |
| `.pdf`, `.docx`, `.hwpx`, `.pptx`, `.xlsx` creation / processing | **docwork** | high |
| `.py`, `.js`, `.ts`, `.java`, `.jsp`, `.go`, `.rs`, `.sql` new files | **dev** | high |
| `test_*.py`, `*.spec.ts`, `*_test.go` (test files) | **dev** | high |
| Edits to existing `src/*.py` under error-resolution context | **debug** | high |
| Edits reflecting error logs / tracebacks / reviewer findings | **debug** | high |
| Config files (`.env`, `config.py`, `package.json`) for initial setup | **dev** | medium |
| Config files edited to resolve errors | **debug** | medium |
| `CLAUDE.md`, `README.md`, `CHANGELOG.md` | **docwork** | medium |

### Layer 2: Tool Signals (high)

Which chain / agent / skill ran is the second-strongest signal — the chain name itself reveals the work's nature.

| Tool / chain / agent | Type | Note |
|----------------------|------|------|
| `/process`, `/research`, `/draft`, `/fleeting`, `/literature` | **docwork** | Three generative flows (Zettelkasten) |
| Explore + integrated_sage + multidimensional_analyst + insight_amplifier | **docwork** | ResearchChain / MetaThinkChain pattern |
| requirements_analyst → system_architect → code_developer | **dev** | Typical DevChain |
| AutomationChain (MCP / script development) | **dev** | |
| Bash(pytest/npm/gradle/mvn) test runs | **dev** or **debug** | Passing → dev; failure → fix → debug |
| logic-reviewer / security-reviewer / edge-case-reviewer Critical findings reflected | **debug** | 3-reviewer verification loop |
| HotfixChain (complexity_resolver → code_developer) | **debug** | Emergency fix |
| `/tdd-fix` skill | **debug** or **dev** | Root-cause-and-fix → debug; new feature → dev |
| `/process` + meeting type → meeting-note-wizard delegation | **docwork** | |
| `/vault-index`, `/vault-query`, `/vault-lint`, `/folder-note` | **docwork** | Vault maintenance |
| Write/Edit only (no other tools) | **docwork** | Simple document editing |

### Layer 3: Prompt Intent Signals (medium)

Look at keywords in the raw user prompt. Use only when the upper two layers are ambiguous.

| User keywords | Type | Interpretation |
|---------------|------|----------------|
| "만들어줘", "정리해줘", "분석해줘", "리서치", "가공", "문서화", "작성", "보고서", "기획", "정리본" | **docwork** | Intent to produce a document |
| "구현", "개발", "기능 추가", "테스트 작성", "TDD", "Phase N 시작", "모듈", "API", "스크립트 작성", "리팩토링" | **dev** | Intent to produce code |
| "에러", "안 돼", "버그", "깨졌어", "고쳐줘", "디버그", "왜 안 돼", "실패", "크래시", "traceback", "예외", "오류" | **debug** | Intent to solve a problem |
| "왜 이래", "이상해", "이 부분이 문제", "로그 봐줘" | **debug** | Intent to diagnose |
| "이거 분석해줘", "이 폴더 뭐야", "어떻게 돼있어" | **docwork** | Intent to explore / summarize |

### Layer 4: Output Outcome Signals (supporting)

Look at what actually changed this turn. Weakest signal, used to cross-check the upper three.

| Outcome | Type |
|---------|------|
| New/modified .md document, structural reorganisation | **docwork** |
| New code files + tests added | **dev** |
| Test failed → root-caused → fixed → passing | **debug** |
| Reviewer Critical → fix → re-verification pass | **debug** |
| Phase N completion gate passed | **dev** |
| Research material gathered / synthesised | **docwork** |

## Phase 3: Integrated decision and confidence

### Confidence rules

- **Layer 1 + Layer 2 agree** → that type, **high**.
- **Layer 1 clear** + Layer 2 neutral → that type, **high**.
- **Layer 2 + Layer 3 agree** + Layer 1 neutral → that type, **medium**.
- **Layer 3 only** → that type, **low** (consider splitting across two logs).
- **Layers 1–3 all conflict** → **mixed case** (see below).

### Mixed-case handling

When a single prompt mixes several kinds of work — e.g. "I was adding a feature and found a bug, so I fixed it" — apply the following.

| Mix | Primary log | Secondary log | Handling |
|-----|-------------|---------------|----------|
| Dev + bug fix | **dev-log** | debug-log | In dev's `N-3. 버그 수정 (🔄)` mini table, leave a 1-line summary + a `[[디버깅로그#BUG-NNN]]` link. The full 6-item BUG-NNN entry lives in debug-log. |
| Document work + throwaway code experiment | **docwork-log** | (none) | Summarize the code experiment inside docwork's "실행 과정" (execution) field. |
| Bug fix + documentation update | **debug-log** | docwork-log | Mention the doc update in debug's "교훈" (lesson) + add a one-line execution note in docwork. |
| Research + architecture design | **docwork-log** | (none) | docwork alone suffices. Record the system_architect call in the "orchestration" field. |
| Phase completion / session summary | **dev-log** | docwork-log (optional) | Update dev's "session N end summary" block; optionally leave a session-level summary in docwork. |

### Low-confidence handling

When the upper three layers are all ambiguous, **split across two or more logs**. Example: the user says "take a quick look at this file" and that's it (pure Q&A + code-file context):
- **docwork**: prompt #N — input, what was done (checked the file), 1–2 line result summary.
- (Do not log to dev or debug — there was no real change.)

For any **simple Q&A or confirmation-only** turn, always leave at least 1–2 lines in docwork-log. Never skip.

## Phase 4: Save-path selection

### Priority

1. **User-specified path** → use it (highest priority).
2. **Existing log file at the project root** → append to it.
   - Whatever its name — `docwork-log.md`, `NN_worklog.md`, `*_작업로그.md`, etc.
   - Preserve the existing filename pattern.
3. **`worklog/` or `doc/` directory at the project root** → place the three logs inside, separated.
4. **Inside an Obsidian vault / knowledge base** → if a vault root is detected, follow its maintenance-folder convention (e.g. `maintenance/{YYYYMMDD}_{task}/01_worklog.md`).
5. **Project root cannot be determined** → record in `worklog.md` in the current working directory.

### Project-root detection

Walk up from the currently-touched file:
- Top-most folder that contains a `CLAUDE.md`.
- Project manifests like `package.json`, `Cargo.toml`, `pyproject.toml`, `build.gradle`.
- A `.git/` folder.
- For Obsidian vaults, known project-folder patterns.

If nothing is found, treat the current working directory as the root.

### Filename selection

When a new log file must be created, **check the folder's existing naming pattern first** (folder-convention priority).

- If `99_worklog.md` already exists → new log becomes `NN_<type>-log.md` (incremented number).
- If `05_개발로그.md` / `06_디버깅로그.md` already exist → new log follows the Korean + number pattern.
- No pre-existing pattern → use the template defaults: `docwork-log.md`, `debug-log.md`, `dev-log.md`.

## Phase 5: Writing the record

### Creating a new file

1. Read the matching template from `~/.claude/templates/{docwork-log,debug-log,dev-log}.md`.
2. Replace the placeholders (`[프로젝트명]`, `YYYY-MM-DD`, the sample "프롬프트 #1", etc.) with real values.
3. Fill the frontmatter: `title`, `created`, `updated`, `tags`, `status`.
4. Write this prompt as the first entry (`## 프롬프트 #1` or `### BUG-001` or `### 0-1.`).
5. Save with Write.

### Appending to an existing file

1. Find the current last entry number (grep or Read).
2. Increment, build the new section, insert with Edit.
3. Update the frontmatter `updated` field.
4. Optionally update the "마지막 작업" field of the "Next Session Handoff" block.

### Level of detail

A log entry is future-you (or a future Claude session) reconstructing context. It must be detailed.

**docwork-log prompt entry (minimum):**
```markdown
## 프롬프트 #N

- **입력**: "[full verbatim user prompt — do not abbreviate. Preserve multi-line text as-is.]"

- **수행 내용**:
  - 분석/판단: [4-Layer analysis result or Simple Task decision; which chain was chosen and why]
  - 오케스트레이션: [chain name + agent flow, e.g. DevChain → requirements_analyst[O] → (system_architect[O] ∥ Explore[O]) → code_developer[O]]
  - 도구 호출 흐름: [actual tool sequence, e.g. Glob → Read ×3 → (Agent ∥ Agent) → Write ×2]
  - 설계 판단: [why this decision — trade-offs, numeric basis. Omit if none.]
  - 에러/우회: [failed attempts, retries, workarounds. Omit if none.]

- **수행 결과**: [1–3 line result summary — what actually changed]

- **생성/수정 파일**:

| File | Action | Change |
|------|--------|--------|
| `absolute/path` | new / modified / deleted | [concrete change, e.g. §5 rewritten from flat list to 4-part structure (+127 lines)] |

- **실행 통계**: [Tool ×count] | Chain: [chain name or "none"] | Agent: [agent name or "none"] | Skill: [skill name or "none"]

- **사용자 피드백**: "[verbatim user message]" → [how you'll reflect it] *(only when feedback occurred)*

- **Claude 자기 정정**: [when Claude discovered an error in its own prior judgement: cause + correction + prevention lesson] *(only when self-correction occurred)*
```

> **User feedback vs. self-correction**: "사용자 피드백" is the user correcting Claude; "자기 정정" is Claude correcting its own prior judgement. They are independent and can co-occur. For example, if while answering the user's question Claude realizes that its own earlier judgement was wrong → record under "자기 정정" with note "user's question triggered re-verification". Surfacing this transparently is critical for future-session context recovery and preventing repeats.

**debug-log BUG entry (6 required fields):**
```markdown
### BUG-NNN: [title] (session N, [reviewer *optional*])

- **증상**: [observed behaviour — error message / failing test / repro steps, concrete]
- **원인**: [actual cause — not guess. A grounded assertion.]
- **파일**: `path/to/file.ext` L[line number]
- **영향 범위**: [which feature / caller / user is affected]
- **수정**:
  ```language
  # Before
  old code
  # After
  new code
  ```
- **검증**: [X/Y passing, regression check]
- **교훈**: [1–2 sentence prevention principle]
```

**dev-log subphase entry:**
```markdown
### N-M. [phase name] ([🔴 Red / 🟢 Green / 🔄 Refactor / ✅ Done])

- `file/path` → [action + result]
  - [detail 1]
  - [detail 2]
- Command: `pytest tests/test_XXX.py` → **X passed, Y failed**
- [Free-form extra explanation if needed]
```

### Optional — "Scope-Confirmed Summary" block at the top of the log

For complex, multi-session projects, adding a **scope-confirmed summary table** directly under the overview section is recommended. A future session can read this table alone to reconstruct the full decision history fast.

Example:

```markdown
### Project scope-confirmed summary

| Item | Decision |
|------|----------|
| 1. [key decision 1] | [1 line] |
| 2. [key decision 2] | [1 line] |
| ... | ... |

**Out of scope**: [items deliberately excluded this phase]
**Backlog**: [items deferred to later phases]
```

Not mandatory. Recommended when **any** of the following applies:
- The project is expected to span multiple sessions.
- Three or more major decisions have accumulated.
- Items are explicitly excluded (backlog) — future-you will thank you.

### Empty / minimal-confirmation prompts

Even minimal prompts like "ok", "응", "그래서?" get recorded. In docwork-log:

```markdown
## 프롬프트 #N

- **입력**: "응"
- **수행 내용**: Confirmation answer to the decision raised in prompt #N-1. No additional tool calls.
- **수행 결과**: Decision confirmed.
- **실행 통계**: No tool calls
```

Five lines is still better than a skip.

## Phase 6: Validation checklist

After the Write/Edit, mentally check:

- [ ] The user's prompt is kept verbatim, not abbreviated.
- [ ] Numbering increments monotonically (no gaps nor regressions).
- [ ] Tools × counts are recorded.
- [ ] The created/modified file table is filled in.
- [ ] If there was user feedback, it is logged as a separate field.
- [ ] If there was Claude self-correction, it is logged as a separate field (transparency).
- [ ] The frontmatter `updated` field is today's date.
- [ ] For mixed cases, the secondary log has a cross-reference.

## Edge cases

### Case 1: "지금까지 했던 거 전부 작업로그로 써줘" (backfill request)

→ Reconstruct as far back as the current session context allows. For context that has been compressed, mark "(compressed — details unavailable)".

### Case 2: Middle of a HotfixChain emergency fix

→ Record into debug-log **after** the fix lands. Delaying a fix to write the log first is backwards. But once the fix is in, write the log — do not skip.

### Case 3: First prompt right after `/compact`

→ After a compact, "previous prompt number" can be inaccurate. Read the worklog file once to confirm the last number, then increment. This is a permitted extra Read.

### Case 4: Project-root completely ambiguous (one-shot Q&A)

→ If you cannot determine a project root, do not create a worklog. Unless the user explicitly provided a path, ask "The target project root is unclear — where should I save?"

## Best practices

### DO ✅
- Call Write/Edit immediately after finishing the response body.
- Preserve the user's prompt verbatim (no summarisation).
- For mixed cases, primary log + cross-reference.
- For low-confidence cases, split across two logs.
- Match the folder's existing filename pattern before creating a new one.
- For Bash tests, record the exact numbers (`X passed, Y failed`).

### DON'T ❌
- Skip the entry because "it was just Q&A".
- Summarise the prompt into something like "customer request confirmation".
- Skip numbers or regress.
- Do extra Read calls just to write the log (Case 3 is the only exception).
- Record only outcomes without the "why".

## Reference documents

- **`reference.md`**: full 3-log classification matrix, complete signal dictionary, path-detection algorithm, frontmatter spec.
- **`examples.md`**: five real cases (docwork solo / dev solo / debug solo / dev+debug mixed / simple Q&A).
- **`~/.claude/templates/docwork-log.md`**: source template for docwork-log.
- **`~/.claude/templates/debug-log.md`**: source template for debug-log.
- **`~/.claude/templates/dev-log.md`**: source template for dev-log.

## Success criterion

There is exactly one — **the user never has to say "you skipped the worklog again"**. That is success.

---

**Components**: SKILL.md + reference.md + examples.md + templates/{docwork,debug,dev}-log.md
