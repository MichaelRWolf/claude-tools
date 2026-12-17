---
name: conference-setup
description: Set up a conference or event from its public page before follow-up. Reads the event page, then records the event particulars, schedule, session notes and speaker bios as local artifacts, links the Daylite project, appointment, people and companies, and hands off to conference-followup. Use when user says "conference setup", "setup for [event]", or gives an event page to prepare.
---

# Conference Setup

Runs before `conference-followup`. Takes an event page and ends with the event ready to follow up.

The skill works by intent. Each artifact is a role, such as "event particulars" or "schedule". A role has a default file name and location hint. Use the default unless the event folder already has an artifact that fills the role. Match by content, not by name.

## Inputs

- The event page URL.
- The event folder: the current directory. If there is none, infer it: match a folder named `YYYY-MM-DD_*` to the event's start date from the page. If exactly one matches, use it and say so. If none matches, suggest a full path (for example `/Users/michael/repos/events/2026-12-17_TPM_Live`) and wait for approval before creating or using it. In a dry run, the suggested folder name must contain `dry_run` (for example `/Users/michael/repos/events/2026-12-17_TPM_Live_dry_run`). Never suggest or use a folder that already exists; if the suggested name exists, pick another name and say so.
- Daylite, through the `mcp__daylite__*` tools.

## Roles

| Role              | Holds                                                                                                        | Default file                                                                     | Location hint                                                     |
|-------------------|--------------------------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------|-------------------------------------------------------------------|
| Event particulars | Date, venue, registration, cost, links, sponsors, presenter roster, order reference. Whole-event facts only. | `event_notes.md`                                                                 | Event folder root                                                 |
| Schedule          | Session table or list: number, start, duration, speaker, title. Sorted by time.                              | `session_note.md` (schedule section)                                             | Event folder root                                                 |
| Session notes     | One session's content: full title, time, speaker, description, notes.                                        | `session_note.md` when 4 or fewer sessions; otherwise `NN-HHMM-speaker-title.md` | Root for one file; `sessions/` for one per session                |
| Session index     | Central list of links to each per-session file, in schedule order.                                           | `session_note.md` (links section)                                                | Event folder root. Used only when there are more than 4 sessions. |
| Speaker bio       | One speaker's name, title, company, and bio paragraph. One per speaker.                                      | `<speaker-slug>.md`                                                              | `speakers/`                                                       |
| Progress          | Task list and status.                                                                                        | Agent page, sub-page `conference-setup`                                          | Not a file                                                        |

Filename slugs: lowercase, ASCII, hyphens. Use `gotz` for Götz.

## Finding an existing artifact

Before writing a role, look in the event folder for an artifact that already fills it. Match by heading, first line, or content, not by file name. If one exists at a different path, use that path and say so. If none exists, use the default file.

## Overwrite rule

Never overwrite an existing artifact without showing the difference and getting approval. This applies to every role: event particulars, schedule, session notes, session index, speaker bios, and existing Daylite notes. Read the existing content first. Show what would change. Write only after the user approves. This allows updates and prevents losing edits.

Creating a new artifact in a role with no existing artifact does not need approval.

## Progress

- Before step 1, write the task list: the steps below, numbered, each marked `pending`. Show it on the agent page (sub-page `conference-setup`) so the owner can see it.
- Mark a step `doing` when it starts and `done` or `blocked` when it ends. Update the page after each step, not only at the end.
- Fetch the event page to a file first, with a 30-second timeout. Parse the file in short passes (agenda, then speakers, then sponsors), not in one long command. If a pass runs past 60 seconds, stop, note it as `blocked`, and report.

## Dry run

A dry run tests the whole flow without touching Daylite or git.

- **Directory name:** the dry-run directory must contain `dry_run` in its name (for example `2026-12-17_dry_run_tpm_live`).
- **Existing directory:** if the directory already exists, stop before any work. Say so, and suggest removing it. Do not write to it, and do not continue.
- **Always write files:** create every local file (event notes, schedule, session files, speaker bios) in the new directory, as a real run would.
- **Never overwrite:** never overwrite a file that already exists. If a target file exists, stop and report it.
- **No Daylite writes, no commit, no push.**
- Mark the run as a dry run in the event notes and on the progress page. Do not skip steps 2 to 4.

## Steps

Each step names its intent and the roles it fills.

1. **Gather facts from the event page.** Intent: know everything the page says before writing anything. Read the full page, not just the first lines. Extract:
   - Date, time, venue, registration link, cost.
   - The agenda: each session's start and end time, title, and description.
   - Each speaker's name, title and company, and bio.
   - Each sponsor: name, website, LinkedIn.
   - Record the date the page was checked.
   - Prefer the published agenda over earlier notes.
   - Missing items go in the gaps report (step 8). Do not guess.
   - Sponsor logos: if the sponsor section has no text, look at its logos. Infer each sponsor's name from the image file name, the link name, or the alt text. If none gives a usable name, report the images found and say they are not useful. Do not guess a name from the image itself.
2. **Record event particulars.** Intent: the whole-event facts in one place. Fills role Event particulars. Include sponsors (each with web and LinkedIn), the presenter roster (name, company, session number), links, and the order reference. Use a LinkedIn search only when no profile exists, and label it "(search)". Keep session content out.
3. **Record the schedule.** Intent: one sorted view of the sessions. Fills role Schedule. Count the sessions from the agenda first. Panels and fireside chats count as sessions. Each row: number, start time, duration, speaker, title. Sort by time. Table form when every row is under 120 characters wide. If any row is 120 or more, use a hierarchical list instead: one top-level item per session, with time, speaker and title as sub-items.
4. **Record session notes.** Intent: content for each session, in one place per session. Fills role Session notes. Session content never goes in event particulars. If the count is 4 or fewer, one file holds the session notes and the schedule. If the count is more than 4, write one file per session, with the full title as the first line, then fill the Session index role with links to each file, in schedule order (number, time, speaker, linked title). Mandatory, including in a dry run.
5. **Record speaker bios.** Intent: one bio per speaker, so sessions and Daylite can link to it. Fills role Speaker bio. One file per speaker. Each bio is grouped under the speaker's name, not run together. Link each session note to its speaker's bio.
6. **Connect to Daylite.** Intent: the event exists in Daylite with its people and companies. Find or create the project and the appointment, and link them. Find an existing person by name before creating one. Match companies by exact name, not a partial or similar name. Do not name any individual person in the skill. Link people and companies to both. Use existing role types: Presenter for speakers, Promoter for promoters, and the title "Sponsor" for sponsor companies. Create one session note per speaker, linked to the project.
7. **Refresh vocabulary.** Intent: the transcript gets speaker and sponsor names right. Add names the transcript is likely to get wrong. Refresh the transcription once, after all changes.
8. **Report gaps.** Intent: know what is still missing. List what is missing (bios, LinkedIn profiles, times, organisation names). Ask once for each.
9. **Commit and push.** Intent: the event folder is saved. Stage the event folder, commit and push. If a pre-commit hook fails, stop, show the full output, and wait for the decision. Never use `--no-verify`.

## Hand-off to conference-followup

When the event is over, run `conference-followup` on the same folder. Setup leaves the event particulars, schedule, session notes, speaker bios, Daylite project, appointment, people, and speaker session notes for follow-up to read.

## Rules

- Daylite tools cannot delete or unlink. Say what must be done in Daylite itself.
- Event particulars hold whole-event facts. Session notes hold session content. Speaker bios hold people's bios.
- Do not change an existing Daylite note unless its text was read first.
- Use a clipboard value only when the user asks for it.
