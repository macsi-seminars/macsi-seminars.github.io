# MACSI Seminar website: how to update it

Website: <https://macsi-seminars.github.io/>
Repository: <https://github.com/macsi-seminars/macsi-seminars.github.io>

## How the site works (in one paragraph)

Everything on the site comes from one spreadsheet:
`data/MACSI seminar series.xlsx`. It has one sheet per semester
(for example `AY2026-2027 Sem 1`). When a change is pushed to the `main`
branch, GitHub Actions (`.github/workflows/publish.yml`) runs `R/build.R`,
which turns each sheet into a CSV in `data/`. It also writes the current
semester to `data/current_timetable.csv` (used by the home page and
`/timetable`) and rebuilds the calendar file
`calendar/macsi-seminar-series.ics` from it. It then renders the Quarto site and
publishes it. So to update the website you only edit the spreadsheet and
push it. The site is live again about 3 to 5 minutes later.

You can watch a build under the repository's Actions tab. A green tick
means the site is updated; a red cross means something failed (see
"If something goes wrong" below).

## Updating the seminar details (speakers, titles, abstracts)

Edit the current semester's sheet in `data/MACSI seminar series.xlsx`
(speaker, affiliation, title, abstract, links and so on). Keep these rules:

- Leave the first row of the sheet as it is; the column headings are on row 2.
- Keep the `date` column as a real Excel date.
- Write `time` like `11am`, `3pm` or `11:30am`.
- For a slot with no speaker yet, put `Open` as the presenter. Open slots are
  shown in the timetable but left out of the calendar.
- An abstract of `TBC` or `TBA` is not shown on the abstracts list.

Close Excel before you push. While the file is open, Excel keeps a hidden
`~$...xlsx` lock file next to it.

Then publish the change in one of two ways.

### Option A: you have the repository on your computer (git in a terminal)

Open a terminal in the repository folder and run:

```bash
git pull                                   # get anyone else's changes first
git add .
git commit -m "Added abstract for week 5 speaker"   # say what you changed
git push
```

### Option B: no local copy (GitHub website only)

1. Go to <https://github.com/macsi-seminars/macsi-seminars.github.io> and open
   the `data` folder.
2. Click Add file > Upload files.
3. Drag in your edited spreadsheet. It must have exactly the same name,
   `MACSI seminar series.xlsx`, so that it replaces the old one.
4. Under Commit changes, write a short message (for example
   "Added abstract for week 5 speaker"), leave Commit directly to the `main`
   branch selected and click Commit changes.

(To edit the file first, download it from the `data` folder with the
Download raw file button, edit it, then upload it as above.)

If you also keep a local copy, run `git pull` there afterwards so it does not
fall behind.

## Printing the timetable

Open <https://macsi-seminars.github.io/timetable> and print it (Ctrl+P, or
Cmd+P on a Mac). The page shows only the logo and the current semester's
timetable, and it is set up for A4 landscape. It always shows the current
semester, so it never needs editing. This page is not in the menu; use the
link directly.

## The calendar (.ics)

The calendar at
<https://macsi-seminars.github.io/calendar/macsi-seminar-series.ics> is
rebuilt on every push and always holds the current semester's seminars
(one event per seminar, one hour long, Irish time, with the room, speaker,
host, title and abstract when there is one). The room comes from
`seminar_location` at the top of `R/build.R`; to give one seminar a different
room, add a `location` column to the spreadsheet and fill in that row. Anyone who
has subscribed gets the changes automatically, usually within a few hours to a day.

To help people subscribe in Google Calendar or Outlook, send them this page
(also not in the menu): <https://macsi-seminars.github.io/add-to-calendar.html>

## Starting a new semester

The "current" semester is set in one place: the "current semester" lines at
the top of `R/build.R` (`current_sheet`, `current_label` and
`seminar_location`). The home page, the `/timetable` page and the calendar
all follow them. You never edit `data/current_timetable.csv` by hand; the
build rewrites it.

1. In the spreadsheet, add a sheet for the new semester, named like the
   others (for example `AY2027-2028 Sem 1`), with the same columns.
2. In `R/build.R`, add a `create_timetable_csv()` block for the new sheet
   (copy an existing block and change the file and sheet names).
3. At the top of `R/build.R`, change the current semester, for example:

   ```r
   current_sheet    <- "AY2027-2028 Sem 1"
   current_label    <- "AY 2027-2028 Semester 1"
   ```
4. Keep a page for the semester that has just finished: copy one of the
   `create_AY..._timetable.qmd` files, rename it for that semester, and change
   its title and the CSV file name inside it.
5. In `index.qmd`, change the `title:` line at the top to the new semester.
6. In `_quarto.yml`, update the menu: the "current" and "future" labels, and
   add the finished semester's page under "Previous Semesters".
7. Push (Option A or B above; for Option B, upload each changed file to its
   folder).

## If something goes wrong

- The site did not change: open the Actions tab and click the latest
  run. If it failed, the log of the red step says why. The most common causes
  are a renamed sheet or file, or a date cell that is not a real date.
- Undo a bad change: in the repository, open the file's History, or
  with git run `git revert <commit>` and push.
- Calendar shows an old time: calendar apps refresh subscriptions on their
  own schedule (Google can take up to a day). The file itself is updated as
  soon as the build finishes.
