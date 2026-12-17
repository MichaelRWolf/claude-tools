---
name: conference-setup
description: Set up a conference or event from its public page before follow-up. Reads the event page, then records the event particulars, schedule, people summary, session overviews and speaker bios in one event note, links the Daylite project, appointment, people and companies, and hands off to conference-followup. Use when user says "conference setup", "setup for [event]", or gives an event page to prepare.
---

# Conference Setup

Runs before `conference-followup`. Takes an event page and ends with the event ready to follow up.

The skill works by intent. Each artifact is a role, such as "event particulars" or "schedule". A role has a default file name and location hint. Use the default unless the event folder already has an artifact that fills the role. Match by content, not by name.

## Naming rules

- Refer to each artifact by its role, for example "event notes", "session notes" or "schedule" (usually not its own file). The file name is a suggested default, given in parentheses, such as (default `event_notes.md`). The user can override it.
- The suggested default names contain `notes.md`, never `note.md`.
- One event file holds the event particulars, schedule, people summary, session overviews and speaker bios, even when per-session files exist. Suggested default: `event_notes.md`.
- Per-session files, when there are more than 4 sessions, go in `sessions/`. Suggested default name: `NN-HHMM-speaker-slug-title-slug-notes.md`. The title slug is cut to 40 characters at a word boundary, so names stay short.
- Slugs: lowercase, ASCII, hyphens. Use `gotz` for Götz.

## Inputs

- The event page URL.
- The event folder: the current directory. If there is none, infer it: match a folder named `YYYY-MM-DD_*` to the event's start date from the page. If exactly one matches, use it and say so. If none matches, suggest a full path (for example `/Users/michael/repos/events/2026-12-17_TPM_Live`) and wait for approval before creating or using it. In a dry run, the suggested folder name must contain `dry_run` (for example `/Users/michael/repos/events/2026-12-17_TPM_Live_dry_run`). Never suggest or use a folder that already exists; if the suggested name exists, pick another name and say so.
- Daylite, through the `mcp__daylite__*` tools.

## Roles

| Role              | Holds                                                                                                                                                      | Suggested default name (overridable)       | Location hint                                          |
|-------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------|--------------------------------------------------------|
| Event particulars | Date, venue, registration, cost, links, sponsors, presenter roster, order reference. Whole-event facts.                                                    | `event_notes.md`                           | Event folder root, section "Particulars"               |
| Schedule          | Sessions summary table: sequence, start time, duration, room (only when the page gives rooms), speaker, title linked to its session notes. Sorted by time. | `event_notes.md`                           | Event folder root, section "Sessions", at the top      |
| People summary    | One row per person: name, role, company, LinkedIn URL. Daylite record URL when found, else the page's profile URL, else a search URL labelled "(search)".  | `event_notes.md`                           | Event folder root, section "People"                    |
| Session overviews | One entry per session, below the schedule table: sequence, start time, duration, room (if given), speaker, title, and overview.                            | `event_notes.md`                           | Event folder root, section "Sessions", below the table |
| Speaker bios      | One speaker's name, title, company, and bio paragraphs, grouped under the speaker's name.                                                                  | `event_notes.md`                           | Event folder root, section "Speakers"                  |
| Session notes     | One session's content, pre-populated with the same particulars as its overview. Only when there are more than 4 sessions.                                  | `NN-HHMM-speaker-slug-title-slug-notes.md` | `sessions/`                                            |
| Progress          | Task list and status.                                                                                                                                      | Agent page, sub-page `conference-setup`    | Not a file                                             |

When there are 4 or fewer sessions, the title in each schedule row links to that session's entry in `event_notes.md`, and no `sessions/` folder is made.

## Finding an existing artifact

Before writing a role, look in the event folder for an artifact that already fills it. Match by heading, first line, or content, not by file name. If one exists at a different path, use that path and say so. If none exists, use the default file.

## Overwrite rule

Never overwrite an existing artifact without showing the difference and getting approval. This applies to every role and to existing Daylite notes. Read the existing content first. Show what would change. Write only after the user approves. Creating a new artifact in a role with no existing artifact does not need approval.

## Progress

- Before step 1, write the task list: the steps below, numbered, each marked `pending`. Show it on the agent page (sub-page `conference-setup`) so the owner can see it.
- Mark a step `doing` when it starts and `done` or `blocked` when it ends. Update the page after each step, not only at the end.
- Fetch the event page to a file first, with a 30-second timeout. Parse the file in short passes (schedule, then speakers, then sponsors), not in one long command. If a pass runs past 60 seconds, stop, note it as `blocked`, and report.

## Dry run

A dry run tests the whole flow without writing to Daylite or git.

- **Directory name:** the dry-run directory must contain `dry_run` in its name (for example `2026-12-17_dry_run_tpm_live`).
- **Existing directory:** if the directory already exists, stop before any work. Say so, and suggest removing it. Do not write to it, and do not continue.
- **Always write files:** create every local file (event note, sessions, if any) in the new directory, as a real run would.
- **Never overwrite:** never overwrite a file that already exists. If a target file exists, stop and report it.
- **Daylite lookups only:** run the read-only Daylite searches as a real run would. Create nothing: no appointment, project, company or person.
- **Daylite IDs:** in the report, give the Daylite ID of each project, appointment, person and company the run found, or "not found" if none. Show these in the report, not in the artifacts.
- **LinkedIn from Daylite:** the people summary takes each person's LinkedIn URL from the Daylite person record the lookup found. Do not write a LinkedIn URL from memory.
- **No Daylite writes, no commit, no push.**
- Mark the run as a dry run in the event note and on the progress page. Do not skip steps 2 to 7.

## Steps

Each step names its intent and the roles it fills.

1. **Gather facts from the event page.** Intent: know everything the page says before writing anything. Read the full page, not just the first lines. Extract:
   - Date, time, venue, registration link, cost.
   - The schedule: each session's sequence, start and end time, room (if given), title, and description.
   - Each speaker's name, title and company, and bio.
   - Each sponsor: name, website, LinkedIn.
   - Record the date the page was checked.
   - Prefer the published schedule over earlier notes.
   - Missing items go in the gaps report (step 10). Do not guess.
   - Sponsor logos: if the sponsor section has no text, look at its logos. Infer each sponsor's name from the image file name, the link name, or the alt text. If none gives a usable name, report the images found and say they are not useful. Do not guess a name from the image itself.
2. **Record event particulars.** Intent: the whole-event facts in one place. Fills role Event particulars in `event_notes.md`. Include sponsors (each with web and LinkedIn), the presenter roster (name, company, session number), links, and the order reference. Use a LinkedIn search only when no profile exists, and label it "(search)". Keep session content out.
3. **Record the schedule.** Intent: one sorted table of the sessions, each title linked to its notes. Fills role Schedule in the "Sessions" section at the top of `event_notes.md`. Count the sessions from the schedule first. Panels and fireside chats count as sessions. Columns: sequence, start time, duration, speaker, title. Add the room column only when the page gives rooms; leave a cell empty for a session without one. The title links to the session notes: the file in `sessions/` when there are more than 4 sessions, otherwise the session's entry in `event_notes.md`. Sort by time. Table form when every row is under 120 characters wide. If any row is 120 or more, use a hierarchical list instead: one top-level item per session, with the particulars as sub-items.
4. **Record session overviews.** Intent: each session's particulars and overview in the same event note, below the schedule. Fills role Session overviews in the "Sessions" section of `event_notes.md`. One entry per session, pre-populated with sequence, start time, duration, room (if given), speaker, title, and overview.
5. **Record speaker bios.** Intent: one bio per speaker, in the same event note. Fills role Speaker bios in the "Speakers" section of `event_notes.md`. Each speaker's name is a heading, with the title and company, then the bio paragraphs under that name. Never run two bios together.
6. **Record the people summary.** Intent: every person in one table, each with a LinkedIn link. Fills role People summary in the "People" section of `event_notes.md`. One row per person: name, role (speaker, facilitator, sponsor, promoter), company, and LinkedIn URL. Take the LinkedIn URL from the Daylite person record found in step 8, since Daylite is the system of record. If the person has none in Daylite, use the profile URL from the event page. If neither exists, use a LinkedIn search URL labelled "(search)", as in step 2. Never write a URL from memory.
7. **Record session notes, if more than 4 sessions.** Intent: one file per session, for the detailed notes. Fills role Session notes in `sessions/`. Each file is named `NN-HHMM-speaker-slug-title-slug-notes.md`, with the title slug cut to 40 characters at a word boundary. Each file has the full title as the first line, then is pre-populated with the same particulars as the overview: sequence, start time, duration, room (if given), speaker, and overview. The titles in the schedule link to these files. Mandatory, including in a dry run. With 4 or fewer sessions, skip this step; the overviews already hold the content.
8. **Connect to Daylite.** Intent: the event exists in Daylite with its people and companies. Find or create the project and the appointment, and link them. Find an existing person by name before creating one. Read each person's LinkedIn URL from the person record, for step 6. Match companies by exact name, not a partial or similar name. Do not name any individual person in the skill. Link people and companies to both. Use existing role types: Presenter for speakers, Promoter for promoters, and the title "Sponsor" for sponsor companies. Create one session note per speaker, linked to the project. In a dry run, do the lookups only and report the IDs as described in the Dry run section.
9. **Refresh vocabulary.** Intent: the transcript gets speaker and sponsor names right. Add names the transcript is likely to get wrong. Refresh the transcription once, after all changes.
10. **Report gaps.** Intent: know what is still missing. List what is missing (bios, LinkedIn profiles, times, organisation names). Do not report a missing room; a session without a room is normal. Ask once for each.
11. **Run pre-commit hooks on generated files, summary only.** Intent: clean up now what would have been cleaned at commit, so the files read cleanly later. Run `pre-commit run --files <every generated file>`. Show a summary: one line per hook with Passed, Failed, or Skipped, and the files each hook changed. Do not stop on failure; report it and continue. Never use `--no-verify`.
12. **Commit and push, with approval.** Intent: the event folder is saved. Stage the generated files, commit and push only after the user approves. Re-run the hooks at commit time as usual; a failure there stops the commit.

## Hand-off to conference-followup

When the event is over, run `conference-followup` on the same folder. Setup leaves the event notes file (particulars, schedule, people summary, session overviews, speaker bios), any `sessions/` files, the Daylite project, appointment, people, and speaker session notes for follow-up to read.

## Rules

- Daylite tools cannot delete or unlink. Say what must be done in Daylite itself.
- Event particulars hold whole-event facts. Session overviews and schedule hold session facts. Speaker bios hold people's bios. The people summary lists each person once.
- Do not change an existing Daylite note unless its text was read first.
- Use a clipboard value only when the user asks for it.
