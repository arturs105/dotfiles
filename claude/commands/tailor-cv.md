---
description: Tailor my CV to a specific job posting (reorder, trim, and reword so it matches what the company is looking for).
argument-hint: <job posting: URL, file path, or pasted text> [path to CV] [extra instructions or facts]
---

# Tailor CV

Produce a version of my CV tailored to one job posting. The reader is a recruiter or hiring manager who will spend well under a minute on a first pass, often after an ATS keyword screen, so the tailored CV should make the match to this role obvious in the top third of page one.

Input: `$ARGUMENTS`

## 1. Get the two inputs

**Job posting.** The argument is a URL, a file path, or the pasted posting text. Fetch a URL; if the page is behind a login or comes back without the actual job description (common with LinkedIn), ask me to paste the text instead of working from a partial page.

**CV.** Use the path in the argument if one is given. Otherwise look in `~/Documents/cv/` for the master CV (a file named like `cv.*` or `resume.*`, preferring an editable source such as `.pages`, `.docx`, `.md`, `.tex`, `.typ`, or `.html` over a `.pdf`). If nothing is there, or several files are plausible, ask me which one to use.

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

Save to `~/Documents/cv/tailored/<company>-<role-slug>/`, in the same format as the source so the layout carries over:

- Editable source (`.docx`, `.md`, `.tex`, `.typ`, `.html`): copy it and edit the copy, preserving the styling. Use the docx skill for Word files.
- Pages (`.pages`): the file can't be read or edited directly, so drive the Pages app with `osascript`.
  - Copy the master into the output folder and work only on the copy.
  - To read it, export the copy to PDF (for the layout) and to Word or plain text (for the content), e.g. `tell application "Pages" to export front document to POSIX file "<path>" as PDF`. The other export formats are `Microsoft Word` and `unformatted text`.
  - Check fonts before editing anything. The CV uses SF Pro, including SF Symbols characters for the contact icons in the header, and a Mac without that font renders the icons as boxed question marks and the name in a substitute font, whether or not the file was edited. Look at the PDF exported from the untouched copy: if the header icons are broken, or `strings <pdf> | grep LastResort` finds a match, a font is missing. Stop and tell me which font to install (`brew install --cask font-sf-pro` for SF Pro) instead of producing a CV with a broken header.
  - Apply the edits to the copy in Pages through AppleScript, changing text at the smallest scope that works (a word or paragraph, not a whole text box or the whole body), because replacing a large block resets its bold, links, and font styling. CVs are often built from text boxes or tables, so check where the text lives (`body text`, `text items`, `tables`) before editing.
  - Export the edited copy to PDF, then read that PDF and compare it with the master's PDF: same page count, no overflowing or clipped text, styling intact. Fix and re-export until it holds.
  - If in-place editing can't preserve the layout, stop and tell me what breaks, and offer the fallback of editing a Word export instead. Don't silently hand me a degraded layout.
  - Close the documents you opened without saving anything to the master.
- PDF only: ask whether I have the editable source it was exported from. If not, rebuild the CV from the extracted text in a layout that matches the original as closely as possible, using the pdf skill.

Produce a PDF alongside it when the tooling on this machine allows, since that is what I upload. If it doesn't, say so and tell me how to export it.

Save the posting text as `job-posting.md` in the same folder, because postings get taken down and I'll want it before an interview.

Before finishing, reread the tailored CV against the master and confirm that every claim has a source and that dates, titles, employers, and contact details are unchanged.

## 5. Report

Finish with a short summary:

- The output paths.
- What changed: what moved up, what was cut, what was added or reworded. A few lines, not a full diff.
- How well I match: the must-haves the CV now covers, and the ones it doesn't, stated plainly so I can decide whether to address them in a cover letter.
