# Template Protocol

> Location: `~/.claude/rules/template-protocol.md`
> Template files: `~/.claude/templates/`

---

## MANDATORY Rule

⚠️ When a trigger keyword is detected, **you must Read the relevant template file first**, then apply its structure to generate the document.
Writing a document in free form without reading the template is **strictly forbidden**.

```
Trigger keyword detected
    → Read the target template file (required step 1)
    → Apply frontmatter + section structure (required step 2)
    → Fill in content and save
```

---

## Trigger → Template Mapping

| Trigger keyword | Template file | Notes |
|-----------------|---------------|-------|
| "md파일 만들어줘", "문서 만들어줘", "마크다운 만들어줘", "문서 작성해줘", "md로 작성해줘", ".md 생성", "보고서 만들어줘", "계획서 만들어줘" | `~/.claude/templates/md-general.md` | Auto-detect type T1–T4 |
| "회의록 정리해줘", "회의록 만들어줘", "회의록 작성해줘", "회의록 써줘" | `~/.claude/templates/meeting-minutes.md` | Save path: `회의록/회의록_YYYYMMDD.md` |
| "작업로그 기록해줘", "워크로그 업데이트", "작업로그 만들어줘", "로그 남겨줘", "이번 턴 로그로 정리" | `~/.claude/skills/worklog/` (invoke skill) | 3 log types auto-selected (docwork/debug/dev) |

### Matching Rules

- **Partial match allowed**: "별도의 md 파일로 만들어줘" matches "md파일 만들어줘".
- **Intent-based match**: any prompt whose goal is producing an .md file matches.
- **Compound requests**: requests that include document generation as one of several tasks still trigger the template.

---

## Execution Procedures

### General Markdown (`md-general.md`)

1. **Read**: `~/.claude/templates/md-general.md` → confirm structure and per-type body guide (inline comments).
2. **Decide type**: set frontmatter `type` (research / external / roadmap / design).
3. **Compose body**: follow the T1–T4 guide inside the template comments for the chosen type.
4. **If type is unclear**: ask the user, or auto-detect from content.

### Meeting Minutes (`meeting-minutes.md`)

1. **Read**: `~/.claude/templates/meeting-minutes.md` → confirm structure and inline comment guide.
2. Fill in user-provided content (date, location, attendees, agenda, discussion).
3. Tone: terse memo style ending in `~임`, `~함`, `~예정`.
4. Adjust agenda count freely: `## 1.` through `## N.`.
5. Optional blocks: consult `<!-- 선택 -->` comments in the template and include only when needed.
6. When a PDF is attached: Read it → summarize as `[요구 시스템]` + link related documents.
7. Meeting summary: 3 lines per agenda item (core + decision + follow-up).

> If the request is to merge a pre-meeting memo and a recording transcript, delegate to the `meeting-minutes-merge` skill.

### Worklog (delegated to the `worklog` skill)

Worklog generation is owned by the `~/.claude/skills/worklog/` skill. The template protocol does not handle it directly — it delegates.

1. When the user uses a worklog trigger phrase → invoke the `worklog` skill immediately.
2. The skill uses 4-Layer Signal Analysis to auto-select one of the three log types (docwork/debug/dev).
3. It writes using templates under `~/.claude/templates/{docwork-log,debug-log,dev-log}.md`.
4. See `~/.claude/skills/worklog/SKILL.md` for the full logic.

---

## Common Rules

| Rule | Content |
|------|---------|
| **Neural Reference** | Link documents as `[[filename#section\|display]]`, follow each link with `—` and a relation note; **minimum 2 links per document**. |
| **Auto date substitution** | Replace `YYYY-MM-DD` placeholders in templates with today's date. |
| **Prompt record** | Always log the original user prompt **and a summary of the work** in the Release Notes. |
| **Save path** | If the user specifies a path, use it; otherwise use each template's default path. |

---

## Exceptions (template does not apply)

| Condition | Reason |
|-----------|--------|
| README / CHANGELOG / CLAUDE.md | They have their own format. |
| `/docx`, `/pdf`, `/pptx`, `/xlsx` and similar skill triggers | The skill determines the format. |
| Modifying an existing file | Preserve the original format. |
| Markdown inside code | Code conventions take priority. |
| Memory files (`~/.claude/memory/`) | Delegated to the CLAUDE.md auto memory system. |
| User explicitly says "템플릿 없이" | Explicit opt-out. |

---

## Completion

After the document is produced, optionally save context to the CLAUDE.md auto memory system — only when the user asks, or when the context is worth remembering across sessions.
