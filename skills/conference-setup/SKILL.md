---
name: conference-setup
description: Set up a conference or event from its public page before follow-up. Reads the event page and agenda, writes event notes and a session table, creates one file per session, links the Daylite project, appointment, people, companies and session notes, then hands off to conference-followup. Use when user says "conference setup", "setup for [event]", or gives an event page to prepare.
---

# Conference Setup

Runs before `conference-followup`. Takes an event page and ends with the event ready to follow up.

## Inputs

- The event page URL.
- The event folder: the current directory. If there is none, ask once.
- Daylite, through the `mcp__daylite__*` tools.

## Steps

1. **Read the event page.** Take the date, time, location, speakers, sessions, sponsors and the agenda. Prefer the published agenda over earlier notes. Record the date the page was checked.
2. **Event notes.** Write the event notes file with context, presenters, links, sponsors (each with web and LinkedIn) and the order reference. Use a LinkedIn search only when no profile exists, and label it "(search)".
3. **Schedule.** Write the session table: number, start time, duration, speaker, title. Sort by time. Link each title to its session file. Match names to the agenda.
4. **Session files.** One file per session, named `NN-HHMM-speaker-title.md`, with the full title as the first line. Layout rule: more than 4 sessions gets one file per session; 4 or fewer get one session notes file.
5. **Daylite.** Find or create the project and the appointment, and link them. Link people and companies to both. Use existing role types: Presenter for speakers, Promoter for promoters, and the title "Sponsor" for sponsor companies. Create one session note per speaker, linked to the project.
6. **Vocabulary.** Add speaker and sponsor names the transcript is likely to get wrong. Refresh the transcription once, after all changes.
7. **Gaps.** List what is still missing (bios, LinkedIn profiles, times, organisation names). Ask once for each.
8. **Commit and push.** Stage the event folder, commit and push. If a pre-commit hook fails, stop, show the full output, and wait for the decision. Never use `--no-verify`.

## Hand-off to conference-followup

When the event is over, run `conference-followup` on the same folder. Setup leaves the event notes, session files, Daylite project, appointment, people, and speaker session notes for follow-up to read.

## Rules

- Daylite tools cannot delete or unlink. Say what must be done in Daylite itself.
- Do not change an existing Daylite note unless its text was read first.
- Use a clipboard value only when the user asks for it.
