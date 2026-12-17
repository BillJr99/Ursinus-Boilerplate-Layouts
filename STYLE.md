# Style guide for course parent repos

One format for every course parent, so pages look and behave the same from course to course. The check is `code/course/format_check.py` (from Ursinus-Boilerplate-Code); each parent's `site-checks.yml` runs it. The rules apply to the Markdown pages under `_pages`. LiaScript decks (files that start with an HTML comment) and the shared `_pages/Exercises` submodule are not checked.

## The rules

1. **Front matter.** Every page has `layout`, `title`, `permalink` and `tags`. An assignment's `info` block also has `goals`, `points` and `purpose` (the check warns, not fails, until a course is converted). Tasks, rubric and submission follow the same `info` block.
2. **Headings.** The layout prints the page title, so the body starts at H2. Headings use Title Case and no bold. Assignments follow this order: Purpose, What to Do (numbered steps), What to Turn In, How It Is Graded, Self-Check (a warning until a course is converted).
3. **Dates.** Write `YYYY/MM/DD` with zero padding: `2027/03/05`, not `2027/3/5`.
4. **No em dashes.** Use a spaced hyphen where a dash fits, or rewrite the sentence.
5. **Lists and tables.** List items start with `-`. Every table has a header row and a separator row.
6. **Branches.** `gh-pages` is the default branch and serves the pages. `main` holds only `README.md` and `LICENSE.md` (CC BY-NC-SA 4.0, the same text in every parent).
7. **Policies.** The late-work, attendance and generative AI policies come from the shared `syllabus` layout. A syllabus sets only the numbers (`late_penalty_per_period`, `late_penalty_period`, `deliverable_lock_days`) and never repeats the policy text.

## Writing

Write the way you would explain the work to a student standing next to you: plain words, short sentences, and the step before the background. Decks read as slides the instructor can walk through, with what students discuss and what they do on each slide. Assignments and labs start with heavy scaffolding (steps, starter code, worked examples) and fade it as the term goes on.

## Converting an older page

1. Run `python3 code/course/format_check.py` and fix what it reports, one rule at a time.
2. Move an older assignment to the Purpose, What to Do, What to Turn In, How It Is Graded, Self-Check structure in the term the course is next taught.
3. Keep `dlink`, `rlink` and `rubricpath` pointing at the right pages, and rebuild the site to check links.
4. When the check is clean, remove `--warn-only` from the parent's `site-checks.yml` so it stays clean.
