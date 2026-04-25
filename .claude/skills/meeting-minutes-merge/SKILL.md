---
name: meeting-minutes-merge
description: >-
  Merges a pre-meeting handwritten memo and a recording transcript (e.g. Clova Note
  voice transcription) into a structured meeting-minutes document that conforms to the
  meeting-minutes template. Use this skill when the user says things like
  "회의록 합쳐줘", "메모랑 대본 합쳐줘", "녹음 정리해줘",
  "녹음전 녹음대본 합쳐서 회의록", "회의록 병합", "대본이랑 메모 합쳐줘",
  "meeting minutes merge", or when the same directory contains a matching pair of
  `*_녹음전.md` and `*_녹음대본.md` files and a meeting-minutes generation is requested.
  For a generic "회의록 만들어줘" request from a single source (memo only or transcript only),
  do NOT use this skill — use the meeting-minutes template directly instead.
---

# Meeting Minutes Merge

Merges two raw sources (pre-meeting memo + recording transcript) into a single structured meeting minutes document.

## Why both sources are needed

Each source carries complementary information:

| Source | Strengths | Weaknesses |
|--------|-----------|------------|
| **Pre-meeting memo** | Real attendee names, agenda outline, business background | No concrete discussion detail, unstructured |
| **Recording transcript** | Complete dialogue, decision context, numbers / dates | Speakers anonymized as "참석자 N", small talk included |

The memo provides the **skeleton of structure** (who came, what was to be discussed), and the transcript provides the **flesh** (what was actually decided, specific figures and context).

---

## 7-Phase Pipeline

Execute the following seven phases in order. Do not skip.

### Phase 1: Input Discovery

1. In the working directory, use Glob to search for `회의록_*_녹음전.md` and `회의록_*_녹음대본.md`.
2. Find the pair whose date portion (`YYYYMMDD`) matches.
3. If the user specified a date, use files for that date.
4. **Read both files** — full contents.
5. **Always Read `~/.claude/templates/meeting-minutes.md`** (template-protocol compliance).
6. If previous meeting minutes exist in the same directory, **Read them as a style reference** (tone, format, tag conventions).

**When files are missing:**
- Transcript only → ask: "녹음전 메모 파일을 찾을 수 없습니다. 대본만으로 진행할까요?"
- Memo only → ask: "녹음대본 파일을 찾을 수 없습니다. 메모만으로 진행할까요?"
- Single-source proceed: mark missing information with "(확인 필요)".

### Phase 2: Metadata Extraction

Extract the following from the memo:

| Field | Memo pattern | Example |
|-------|--------------|---------|
| Project name | First line or "사업" keyword | "서울연구원사업" |
| Topic | "주제 :" line | "정책아카이브콘텐츠" |
| Attendees | "참석자 :" block | 서울연구원: 박은미 주임, 최준영 센터장 / 이노디스: 유창재 PM |
| Date / time | From transcript header (more accurate) | 2026.04.02 오후 3:13 |
| Location | Explicit mention or inherit from previous minutes | — |

**Core principle**: the memo's attendee list is the **single source of truth** for Phase 3 speaker mapping.

### Phase 3: Speaker Mapping

The transcript labels speakers anonymously as "참석자 1", "참석자 2", etc. Cross-analyze the real-name list from Phase 2 with transcript content to map them.

**Signal priority (highest first):**

1. **Direct address** — someone addressed in the transcript as "박사님", "센터장님", etc. → the person with that title in the memo.
2. **Clova Note header** — the recorder's name at the top of the transcript → usually the person who started the recording (the host side).
3. **Role references** — "견적을 드리겠습니다" → vendor side; "저희 팀에서 진행" → client side.
4. **Organizational self-reference** — "저희 연구원에서는" → member of that institution.
5. **Domain vocabulary** — technical jargon (API, token, development) → dev vendor; budget / org vocabulary (team, department) → client.
6. **Speaking volume pattern** — supporting signal only.

**Mapping confidence rules:**
- Two or more independent signals agree → high confidence → auto-map.
- Only one signal → medium confidence → map but tag "(추정)".
- No signal → show the mapping table to the user and ask for confirmation.

**Output**: an internal working mapping table (NOT included in the final minutes).

```
참석자 1 → 최수범 박사 (서울연구원) [confidence: high — "박사님" address + policy-expert statements]
참석자 2 → 유창재 PM (이노디스) [confidence: high — Clova header + quote/tech statements]
참석자 3 → 박은미 주임 (서울연구원) [confidence: high — "저희 팀" + organizational tasks]
참석자 4 → 최준영 센터장 (서울연구원) [confidence: high — "센터장님" address]
```

### Phase 4: Agenda Segmentation

Use the memo's topic clusters as the primary structure and the transcript's topic transitions as secondary adjustment.

**Step 1 — seed agenda from the memo:**
- Identify topic blocks separated by blank lines in the memo.
- Extract key terms from each block as candidate agenda titles.

**Step 2 — detect transition points in the transcript:**
- Explicit transitions: "그다음에", "그러면", "한 가지 여쭤볼 거는".
- New topic introduced at question-answer boundaries.
- Timestamp gaps (2+ minute silences).

**Step 3 — integrate:**
- Combine memo seeds + transcript transitions into 3–5 agenda items.
- Merge related memo topics under one agenda.
- Topics found in transcript but not in memo → include as "추가 논의" agenda.
- Topics in memo but not in transcript → tag within that agenda as "메모 기록 기반, 녹음 미포함".

**Step 4 — extract requests and miscellaneous:**
- **Requests (요청사항)**: utterances where one side explicitly asks the other — "~해 주시면", "~보내 주세요", "~부탁드립니다", "~확인해 주세요". Categorize by speaker affiliation as `이노디스 → 고객사` / `고객사 → 이노디스`.
- **Miscellaneous (기타)**: side mentions outside the main agenda. If significant, promote to a full agenda section (`## N+1.`). For items lightly mentioned but worth tracking, collect under the `## 기타` section.

**Agenda title convention:**
- If a style reference exists, follow its naming pattern.
- Otherwise: "[core topic] ([sub-detail])" — e.g. "정책아카이브 개편 (전면 리뉴얼 방향)".

### Phase 5: Content Synthesis

For each agenda, compress the transcript dialogue into 3–5 core bullets.

**What to extract (priority):**
1. **Decisions** — explicit agreements, confirmed directions.
2. **Numbers and dates** — budget, deadline, quantity, etc. (keep verbatim).
3. **Action items** — "~드리겠습니다", "~해 주시면", "~확인 필요".
4. **Background** — the core context behind a decision (1–2 lines).

**What to remove:**
- Greetings, small talk, repeated confirmation ("네네네", "아 그렇죠").
- Rhetorical questions, jokes.
- Repeated explanations of the same point (keep only the first).
- Plain agreement between speakers ("맞습니다", "그렇죠").

**Tone conversion (memo style):**
- Spoken → written: "이게 뭐냐면 사실 어차피 돈이 없는 데..." → "예산 제약으로 인한 범위 축소 필요".
- Endings: `~함`, `~임`, `~예정`, `~필요`, `~확정`.
- Minimize particles and conjunctions: keyword-first.
- Preserve proper nouns and numbers verbatim: "2천만원", "29개", "Clova", "API".

**Bullet hierarchy (MANDATORY):**

Structure each agenda's content in the 4-level hierarchy below. Choose how many levels to use based on the content's complexity.

```
1. Agenda title      ← ## N. section header (fixed)
  가. Sub-topic      ← use when two or more independent sub-topics exist within the agenda
    supporting text  ← supplementary explanation for the sub-topic (indented, no bullet)
    1) Sub-item      ← use when numbered enumeration is needed (comparison / sequence / steps)
      - content      ← lowest-level actual content (always `-` bullet)
```

**Usage guide:**

| Level | Symbol | When to use |
|-------|--------|-------------|
| Sub-topic | `가.` `나.` `다.` | Two or more independent sub-topics inside one agenda |
| Supporting text | (no marker) | Context / explanation under a sub-topic or item title |
| Sub-item | `1)` `2)` `3)` | When numbering carries meaning (comparing options, sequence, steps) |
| Content | `- ` | Always used for the lowest-level actual content |

**Simple agendas may go straight from title to `- ` without 가.:**
When no sub-topic grouping is needed, start `- ` bullets directly under the agenda title.

```
1. 계약 관련
  - 수의계약 진행 예정
  - 동일 업체 연간 3회 제한 확인 필요
```

**Request-extraction rule:**

The `## 요청사항` section is separate from agenda sections and collects explicit asks from one side to the other, grouped by direction.

```
## 요청사항

이노디스 → 고객사
  - [request content]

고객사 → 이노디스
  - [request content]
```

- Direction is determined by speaker affiliation (Phase 3 mapping).
- Duplication with Action Items is allowed — each section has its own tracking purpose.
- If a direction has no requests, explicitly write `  - 해당 없음`.

**Miscellaneous-extraction rule:**

The `## 기타` section collects side mentions outside the main agenda that still deserve tracking.

- Include: previous minutes not received, paperwork gaps, separate matters under review, etc.
- Scope judgement: if the discussion lasted 3+ minutes or triggers follow-up work, promote to a separate agenda section instead.
- If empty: explicitly write `- 해당 없음` (the section itself always exists).

### Phase 6: Template Application

Fill in the structure of `~/.claude/templates/meeting-minutes.md`.

**Per-section source mapping:**

| Section | How to fill |
|---------|-------------|
| **frontmatter** | title: `"[사업명] 정기 회의록 (YYYY-MM-DD)"`, tags: `[사업키워드, SM, 회의록, 안건키워드들]`, status: `draft` |
| **Next Session Handoff** | completeness: draft; TODO: incomplete action items; advice: N agendas + major follow-ups |
| **Overview** | "YYYY년 MM월 DD일 [사업명] 정기 회의에서 논의된 N개 안건 정리. [agenda list]을 다룸." |
| **Overview meta bullets** | 사업명 / 회의일자 / 회의장소 / 참석자 / 회의안건 as `- label: content` bullets. Do NOT use a table. |
| **## 1.–N. agendas** | Phase 5 bullet points. Technical agendas include `**[요구 시스템]**`. |
| **## 요청사항** | Between agenda sections and the meeting summary. Two directions: `이노디스 → 고객사` / `고객사 → 이노디스`. If a direction has none, explicitly `- 해당 없음`. |
| **## 기타** | After requests. Non-agenda side items worth tracking. If empty: `- 해당 없음`. |
| **Meeting summary — micro summary** | Directly below `## 회의 요약`: a callout block. Whole-meeting compression into 5–8 lines. Format: `> **마이크로 요약**` + line break + the summary lines. |
| **Meeting summary — per-agenda summary** | Below the micro summary. Exactly 3 lines per agenda: core (1) + decision (1) + follow-up (1). |
| **Action Items** | Number, real-name owner, content, status=pending. |
| **Related Documents** | Glob the same folder for same-date files → Obsidian wikilinks `[[filename]]`. The generated .txt MUST be listed: `[[회의록_YYYYMMDD.txt]] — 한글 붙여넣기용 텍스트 아웃풋`. |
| **Release Notes** | v1.0.0 + today's date + original prompt. |

**[요구 시스템] inclusion rule:**
Include for agendas covering system construction, development, or feature implementation.
Pure administrative / budget / organizational discussions do NOT include it.
Length: 1–2 lines — "what is being built + core behavior".

**Comparing implementation options:**
When the transcript compares multiple options, format as "구현 방안 N가지 논의:".
Each option: `**N안 (방안명)**: description. Pros/cons in 1 line`.

### Phase 7: Output and Validation

1. Save as `회의록_YYYYMMDD.md` in the working directory.
2. If the file already exists → ask the user for overwrite confirmation.
3. **Always also generate `회의록_YYYYMMDD.txt` (default, cannot be skipped)**:
   - Includes: title + overview + agenda sections (`## 1.` – `## N.`) + `## 요청사항` + `## 기타`. Excludes: frontmatter / Next Session Handoff / meeting summary / Action Items / Related Documents / Release Notes.
   - Strip markdown: `##` → numbered titles, remove `**`, remove `---`, remove `> callout`.
   - Preserve indentation: sub-topics 2 spaces / bullet and numbered items 4 spaces / supporting text 4 spaces (for Korean clipboard pasting).
   - Keep the `-` bullet character. Convert `[요구 시스템]` blocks to `  [요구 시스템]` with 4-space indentation below.

**Self-validation checklist:**
- [ ] No stray "참석자 N" strings remain in the body.
- [ ] All template sections exist (frontmatter through Release Notes).
- [ ] The attendees table uses real names.
- [ ] Every Action Item has a real-name owner.
- [ ] Tone is unified in memo style (~함 / ~임 / ~예정).
- [ ] Micro summary is a callout block directly below `## 회의 요약` (5–8 lines).
- [ ] Per-agenda summary has exactly 3 lines per agenda.
- [ ] Numbers and proper nouns match the source verbatim.
- [ ] Clova Note footer ("clovanote.naver.com") has been removed.
- [ ] `회의록_YYYYMMDD.txt` is generated in the same directory as the .md.
- [ ] `## 요청사항` section is between the agendas and the meeting summary.
- [ ] Both request directions (`이노디스 → 고객사` / `고객사 → 이노디스`) are present.
- [ ] `## 기타` section exists with content or `- 해당 없음`.

3. After validation passes, report to the user:
   - Speaker mapping result (with confidence).
   - N agendas classified.
   - N Action Items extracted.
   - Items requiring confirmation (if any).

---

## Edge Cases

| Situation | Handling |
|-----------|----------|
| Memo attendees > transcript speakers | Include non-speaking attendees in the attendees table. |
| Transcript speakers > memo attendees | Label as "(참석자 N — 미확인)" and ask the user. |
| No location info | Try inheriting from previous minutes → otherwise "(장소 미기재)". |
| Transcript shorter than ~50 lines | Reduce to 1–2 agendas. |
| Transcript without memo | Extract project name / real attendees from transcript as much as possible; ask the user for the rest. |
| Memo without transcript | Switch to the standard meeting-minutes template flow. |
| Meeting duration | Compute from the transcript header's start time + Clova's total runtime. |
