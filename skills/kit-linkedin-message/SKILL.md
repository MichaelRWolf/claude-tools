---
name: kit-linkedin-message
description: Log a sent LinkedIn Keep-In-Touch (KIT) message in Daylite. Loops per person - prompts for name, opens their LinkedIn profile, prompts for the message text, creates a "LI message to <Name>" note linked to the person object (the person record) and the KIT project. Use when the user says "KIT message", "log LI message", "keep in touch message", or starts a KIT loop.
---

# KIT LinkedIn message logging

Daylite is the system of record for people, notes, and projects. Use only the Daylite MCP tools. Do not use Contacts.app or Calendar.app.

## Prompt icons

- Person name prompt: `👤 Name of the person?`
- Message text prompt: `📝 Text of the message you sent?`

## Loop rules

- A pasted name starts the loop for that person.
- Pasted text that looks like a message uses the most recent person as the recipient.
- Anything else: follow the instruction.
- After each success, go straight to the name prompt. Do not ask for the message text again.
- The user ends the loop by saying "done".

## Steps per person

1. **Find the person.** Call `find-people` with `searchText` set to the full name and `fields` set to `["firstName","lastName","urls","socialProfiles"]`. If there is more than one match, or none, ask the user which one.
2. **Open LinkedIn.**
   - Use the LinkedIn entry in the person's `urls` if there is one, for example `https://www.linkedin.com/in/<handle>/`.
   - If there isn't one, build a search URL `https://www.linkedin.com/search/results/people/?keywords=<First>%20<Last>`. Add it to the person's `urls` with label `LinkedIn` using `edit-person`, then open it.
   - Open the URL in the external browser with `open "<url>"` in Bash.
3. **Prompt** `📝 Text of the message you sent?`
4. **Create the note.** Call `create-note` with:
   - `title`: `LI message to <First> <Last>`
   - `details`: the message text, verbatim. Don't edit or reformat it.
   - Creates are not retry-safe. If a create call's result is lost, read back with `find-notes` before trying again.
5. **Link the note to the person object.** Call `edit-person` with `id` = person ID and `noteIDsToAdd` = `[noteId]`. This adds the note to the person record, so it shows in the person's notes list. Both links are required.
6. **Link the note to the KIT project.** Call `edit-note` with `id` = note ID and `projectIDsToAdd` = `[10028]`. Project 10028 is the project named exactly "KIT". Before linking, confirm the name is exactly `KIT`. Don't use a substring match: `find-projects` with `nameContains: "KIT"` also returns "KIT 4X via LinkedIn - 2024-07", so a substring search can pick the wrong project. If the ID is not 10028, stop and ask the user.
7. **Verify.** Call `get-note` on the new ID and check that `people` contains the person and `projects` contains KIT. Call `get-person` and check that the note is in the person's `notes`.
8. **Report** with a banner and the links:

   ```text
   ## ✅ NOTE <id> created and linked

   Links:
   - 👤 <Name> (person <id>): note in person record, verified
   - 📁 KIT (project 10028): verified
   ```

   Then the next `👤 Name of the person?` prompt.

## Hard rules

- Note titles always use the form `LI message to <First> <Last>`. No date and no "(KIT)": the date shows in the view, and the project already implies KIT.
- Every note gets two links: the person object (`noteIDsToAdd` on the person) and project 10028 ("KIT"). Never skip either one.
- "KIT" is a substring of several project names. Match the project name exactly, not by substring. Link only to project 10028 (name exactly "KIT"). Never link to:
  - "KIT 4X via LinkedIn - 2024-07" (77024), which is closed
  - "Keep in touch" (449007)
- Daylite has no tools to unlink records or delete notes. If a link is wrong, say so and tell the user to fix it in Daylite.
- Don't change the message text. Don't add links the user didn't ask for.
- If a Daylite call fails or returns something unexpected, show the output and stop. Don't retry a create.
