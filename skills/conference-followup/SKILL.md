---
name: conference-followup
description: Turn raw conference notes into people, session summaries, a grouped follow-up list, Daylite tasks linked to people and organizations, and LinkedIn follow-up messages. Use when user says "conference followup", "followup for [conference]", or asks to process conference notes into contacts, summaries, and tasks.
---

# Conference Follow-up

## What this skill does

Start by reading the event's notes: any file that lists sessions, speakers, or sponsors. Find them by content (a session table, a speakers list), not by name.

Then run the whole pipeline without stopping for clicks:

1. Extract people from the notes into a speaker roster and an attendee roster, with email and LinkedIn.
2. Write a session summary, one section per session.
3. Grill me on each session's takeaway, mind shift, and new practice.
4. Write the follow-up list, grouped into Learned, To Do, To Learn/Research, and Other.
5. Turn every To Do, To Learn, and To Research item into a Daylite task, linked to the people and organizations from the notes.
6. Create one Daylite note per person in the rosters, linked to that person, the event, and their organizations.
7. Write LinkedIn follow-up messages for every person in the rosters, in the follow-up list.

## Inputs

- The event folder: the current directory, the one the user is in. If there is none, ask once.
- Daylite (`mcp__daylite__*`) for people, companies, and tasks.
- Contacts.app as a fallback for email and LinkedIn. Daylite reaches Contacts.app over CardDAV, so a person in Contacts is usually findable from Daylite too.

If the folder or event is ambiguous, ask once. Otherwise proceed.

## Steps

### 1. Rosters

- Find every person named in the notes.
- Look each one up in Daylite first (`find-people`), then Contacts.app.
- Write each roster as a table: Name | Organization | Email | LinkedIn | Session(s) | Found in. The Found in column holds where the value came from: notes, Daylite, Contacts, or blank if not found.
- Leave the cell blank when the value is not found. Never invent an email or LinkedIn URL.

### 2. Session summaries

One section per session. Title format:

```text
## <time> - <speaker> - <title>
```

Use the session time, speaker, and full title when the source has them. Leave out the room for a one-track event. For a multi-track event, add the track or room using its name as given (a Blue room, a Green room, Room 2, Track B). If the schedule gives a location, use a slug of it in the session file name, after the time and before the speaker.

Session layout: with more than 4 sessions, one file per session; with 4 or fewer, one session notes file. Ask once if the event does not already show the layout.

Under each title, the topic goes on the first line, then:

- People mentioned (link to the rosters)
- Ideas
- Follow-up items

### 3. Grill me, per session

For each session in the session summary, run `/grill-me` on three questions:

- What is my takeaway?
- What is my mind shift?
- What is my new practice?

Write the answers into that session's section of the session summary. The grill is the point. Push until the answers are concrete enough to act on.

### 4. Follow-up list

Create the follow-up list after the session summary is complete. Group items across all sessions into four sections:

- Learned
- To Do
- To Learn/Research
- Other

Each item keeps a reference to its session.

### 5. Daylite tasks

For every item in To Do, To Learn/Research:

- Create a Daylite task on the conference project or appointment.
- Link the task to each person and organization named in the originating notes (`link-daylite-records`).
- Confirm the write-back matches what was requested. Report any mismatch.

Do not delete or unlink anything in Daylite. The tools cannot do it. If asked, say it must be done in Daylite itself.

### 6. Person notes in Daylite

For each person in the rosters:

- Create a Daylite note titled `{event} notes`, scoped to that one person. Do not combine people into one note.
- Link the note to the person, the event (project or appointment), and the person's related organizations from the notes (`create-note`, then `link-daylite-records`).
- Confirm the link set matches what was requested. Report any mismatch.

### 7. LinkedIn follow-up in the follow-up list

For every person in the rosters, add an entry to one of two sections in the follow-up list:

**LinkedIn message** (LinkedIn URL known):

- Write a "Good to see you at {event}" message that references a topic from our conversation. Keep it short, specific, and human.

**LinkedIn connection request** (LinkedIn URL unknown):

- Give a LinkedIn search link by name so I can find them.
- Write a shorter connection request in the same tone.

## Rules of the game

- JFDI. Do the steps in order without asking permission between them.
- Ask only when the answer changes the outcome, such as an ambiguous event or a name with two matches.
- Use Daylite ID values only from a find or get result. Never invent an ID, category, or relationship type.
- Never send email or LinkedIn messages. Only draft them.
- Report what was created, what was skipped, and what is blank, in that order.
