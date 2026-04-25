## Lessons Learned (L1 Cache)

> Location: `~/.claude/rules/lessons-learned.md`
> **Always loaded** — core mistake records extracted from user corrections and rejections.
> MAX 100 entries. On overflow, graduate the oldest entry to feedback memory (L2).

### Operating Rules

- When the user corrects, rejects, or expresses dissatisfaction → immediately record it in this file.
- Entry format: `| # | Mistake summary | Avoidance rule | Registered date | PIN |`
- As LLM capability improves → lower MAX and migrate entries to L2 (user's decision).

### Graduation Logic (L1 → L2)

- **Trigger**: registration of the 101st entry.
- **Graduation target**: the entry with the oldest registered date.
- **Procedure**:
  1. Save that entry as feedback memory (L2) at `memory/YYMM_SEQ_graduated_lesson.md`.
  2. Remove it from the L1 table.
  3. Renumber remaining entries.
- **Graduation exemption**: entries marked `[PIN]` by the user are never graduated.

### Mistake Records

| # | Mistake summary | Avoidance rule | Registered date | PIN |
|---|-----------------|----------------|-----------------|-----|
|   |                 |                |                 |     |
