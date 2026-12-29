---
description: Tailor my CV to a specific job posting (reorder, trim, and reword so it matches what the company is looking for).
argument-hint: <job posting: URL, file path, or pasted text> [path to CV] [extra instructions or facts]
---

# Tailor CV

Produce a version of my CV tailored to one job posting. The reader is a recruiter or hiring manager who will spend well under a minute on a first pass, often after an ATS keyword screen, so the tailored CV should make the match to this role obvious in the top third of page one.

Input: `$ARGUMENTS`

## Batch options (used by Job Scout's `/apply`; ignore when absent)

The input may contain these flags. Without them, everything below works as usual.

- `--context "<Company> — <Role>"`: several CVs are being tailored in one session, so every question must say which job it is about. Start every question you ask me with the context in bold, e.g. **[Aerones — Senior Mobile Developer]** Do you have BLE experience?, and when you use AskUserQuestion put the company name in the `header` and the full context at the start of the `question` text. Use the master CV without asking which one.
- `--revision "<feedback>"`: a tailored CV for this job already exists. Don't start from the master: copy the newest `v<N>/cv.html` in its output folder to `v<N+1>/cv.html`, apply the feedback there (the same truthfulness rule applies), and export the PDF as the next version (`v2/`, `v3/`… see step 4; never overwrite an earlier version). Ask about new facts the same way as in step 3.
- `--out <folder>`: use this output folder instead of deriving one.
- `--gaps-only`: do steps 1 and 2 and build the gap list from step 3, then stop. Don't ask anything and don't edit or export a CV. Save the posting as `job-posting.md` in the output folder and write `gaps.json` next to it:
  ```json
  { "context": "<Company> — <Role>",
    "language": "<posting language>",
    "mustHavesCovered": ["…"],
    "questions": [
      { "id": "g1", "kind": "gap", "item": "Kotlin Multiplatform", "mustHave": true,
        "evidence": "<the posting's own words>",
        "ask": "Have you used Kotlin Multiplatform? If yes: where, how long, what result?" },
      { "id": "o1", "kind": "other", "item": "Posting is in Latvian",
        "ask": "The posting is in Latvian. Write the CV in Latvian or keep English?" } ] }
  ```
  Skip anything already covered by the master CV or `extras.md`. End with `GAPS: <path to gaps.json>`.
- `--answers <file>`: the caller already asked my gap questions (usually from a `--gaps-only` run, whose `gaps.json` you can reuse) and wrote my answers to this file. Use what I confirmed, leave out what I declined, and report it as a gap. The caller has already added confirmed facts to `extras.md`, so don't append them again.
- `--no-ask`: I am not in this conversation (you are probably one of several parallel workers). Never ask me anything and never write to `extras.md`. When you would ask, leave that item out of the CV, carry on, and list the question in the report as `QUESTION: <the question>`, one per line. `--gaps-only` and `--answers` imply `--no-ask`.

With `--context`, `--revision` or `--answers`, end the report with one line: `TAILORED: <output folder> | <path to the newest PDF>`. If you couldn't produce a usable CV (a missing font, a broken layout), end with `FAILED: <reason>` instead.

## 1. Get the two inputs

**Job posting.** The argument is a URL, a file path, or the pasted posting text. Fetch a URL; if the page is behind a login or comes back without the actual job description (common with LinkedIn), ask me to paste the text instead of working from a partial page.

**CV.** Use the path in the argument if one is given. Otherwise the master CV is `~/Documents/cv/CV.html`; its stylesheet, photo and icons are in `~/Documents/cv/assets/`. `~/Documents/cv/CV.pages` is the old source, kept for reference only: don't use it.

Also read `~/Documents/cv/extras.md` if it exists. It holds true facts about me that are not on the master CV (older roles, side projects, tools, numbers), and it is the pool to draw from when the posting asks for something the CV doesn't show.

**My instructions.** Anything else in the argument, and anything I say during the session, is direction from me: skills or experience I have that the CV doesn't mention, things to emphasise or leave out, a length or tone preference. Treat facts I state about myself as true and usable, and follow my instructions over the defaults below. If a fact is too vague to write a credible line from (no dates, employer, or scope where the CV would need them), ask me for the missing detail instead of filling it in. Append new facts about me to `~/Documents/cv/extras.md` (create it if needed) so later runs can use them without my repeating them; one-off instructions for this posting don't belong there.

The master CV is read-only. Never modify or overwrite it.

## 2. Work out what the company wants

Read the posting before touching the CV and extract:

- The must-have requirements, separated from the nice-to-haves. Postings usually signal this through section headings, ordering, and repetition.
- The exact terms they use for skills, tools, and responsibilities. ATS screens and skimming recruiters match on their wording, not on synonyms.
- The seniority and shape of the role (hands-on or leading, breadth or depth, the domain), since this decides which of my experiences to lead with.
- Anything about the company's product or stage that makes some of my background more relevant than it looks on paper.

## 3. Tailor

Everything in the tailored CV must be true and traceable to the master CV, `extras.md`, or something I tell you in this session. This is the one hard rule: I have to defend every line in an interview, so don't invent or inflate experience, skills, titles, dates, or metrics, and don't claim a tool because the posting lists it. Rewording a real achievement in the posting's vocabulary is fine; implying experience I don't have is not.

Within that rule, edit freely:

- **Reorder.** Put the most relevant material first: sections, roles' bullets, and skills. Keep work history itself in reverse-chronological order, since recruiters expect that.
- **Remove.** Cut or compress bullets, projects, and skills that don't help for this role. Keep every job on the timeline so no gaps appear, even if an irrelevant one shrinks to a single line.
- **Add.** Pull in relevant material from `extras.md`, and expand bullets the master CV underplays but this role cares about.
- **Reword.** Use the posting's terms where they describe what I actually did (if they say "CI/CD pipelines" and my CV says "build automation" for the same work, use theirs). Rewrite the summary/profile for this role, and adjust the headline title if the CV has one and it is accurate.

Keep the original's length (don't grow past its page count), its tone, and its visual format. Keep the language the CV is written in unless the posting is in another language, in which case ask me.

My CV and `extras.md` are incomplete records of what I've done, so a requirement missing from them is not evidence that I lack it. Before writing the tailored CV, list everything the posting asks for (must-haves and nice-to-haves: skills, tools, kinds of experience, domain knowledge, certifications) that appears in neither file, and suggest each as a possible addition. Present them in one go, must-haves first, and ask which I actually have. For each one I confirm, get the detail needed to write a credible line (where I used it, for how long, to what result), then add it to the CV and append it to `~/Documents/cv/extras.md`. Whatever I don't confirm stays out of the CV, and gets reported as a gap at the end.

## 4. Write the output

Save to `~/Documents/cv/tailored/<company>-<role-slug>/` (or `--out`). Each version lives in its own folder: the first in `v1/`, a revision in `v2/`, and so on. Never overwrite an earlier version.

The CV is HTML, rendered to PDF by headless Chrome:

1. **Copy** the master `~/Documents/cv/CV.html` (for a revision, the previous version's `cv.html`) to `<output folder>/v<N>/cv.html`. Keep the `<base href=…/assets/>` tag and the stylesheet link exactly as they are, so the copy renders from any folder.
2. **Edit the copy's text** with the Edit tool. The structure is plain and semantic:
   - `header.masthead`: name, `.headline` (the title under the name; change it only if the new title is accurate), contacts.
   - `section#summary` (one `<p>`), `section#skills` (`<li><b>Label</b>: …</li>`), `section#experience` (one `article.job` per role: `<h3>Title, Company, Place</h3>`, `<p class="dates">`, then a `<ul>` of bullets or a single `<p>`).
   - To add a section (Projects, Education, Certifications), add `<section id="…"><h2>…</h2>…</section>` after `#experience`; use `<div class="entry"><h3>…</h3><p>…</p></div>` for its items, or a `<ul>`.
   - Escape `&` as `&amp;`. Don't edit `assets/cv.css` and don't add inline styles: layout changes belong to the master, not to one job's copy.
3. **Render**: `node ~/Projects/job-scout/src/cli.ts cv pdf "<output folder>/v<N>/cv.html" --out "<output folder>/v<N>/CV Artūrs Eimanis.pdf" --max-pages 2`. It takes a few seconds, and any number of renders can run at once (each gets its own Chrome profile; no lock needed). It prints the page count, and exits non-zero when the CV is longer than the master's 2 pages: then trim and render again.
4. **Look at the PDF** (read it with the Read tool): the header is intact, no heading is stranded at the bottom of a page, and nothing looks off compared with the master. Fix the HTML and re-render until it holds.

If rendering fails because Chrome isn't installed, stop and say so (`CHROME_PATH` can point at another Chromium). Don't fall back to Pages.

A cover letter, when one is needed, works the same way: copy `~/Documents/cv/cover-letter-template.html` into the output folder as `cover-letter.html`, replace the DATE / GREETING / PARAGRAPH placeholders (one `<p>` per paragraph), and render it to `Cover letter Artūrs Eimanis.pdf` with `--max-pages 1`.

Recruiters see the PDF's file name on their own computers, so it is always exactly `CV Artūrs Eimanis.pdf`, with no company name or version in it. The version is in the folder name.

Save the posting text as `job-posting.md` in the same folder, because postings get taken down and I'll want it before an interview.

Before finishing, reread the tailored CV against the master and confirm that every claim has a source and that dates, titles, employers, and contact details are unchanged.

## 5. Report

Finish with a short summary:

- The output paths.
- What changed: what moved up, what was cut, what was added or reworded. A few lines, not a full diff.
- How well I match: the must-haves the CV now covers, and the ones it doesn't, stated plainly so I can decide whether to address them in a cover letter.
