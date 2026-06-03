---
name: crimson-requirement
description: Add or propose a new development requirement for the Crimson project. Use this skill when the user wants to add a rule, convention, coding standard, or any development requirement to the project.
---

# Crimson Requirement Management Skill

When invoked with a new requirement, follow this process:

## Step 1: Read the current instructions file

Read the file at `.copilot/instructions.md` in the project root.

If the file does not exist, create it with this header:

```markdown
# Crimson — Development Instructions

Crimson is a **2D pixel-art game built on Godot 4** with heavy AI-assisted development.

All contributors (human and AI) must follow the requirements listed below.

---
```

## Step 2: Add the new requirement

Add the user's requirement to the appropriate existing section in the file. If no fitting section exists, create a new numbered section.

## Step 3: Refactor the file

After adding the requirement, refactor the entire file to maintain quality:

- **Merge duplicates** — if the new requirement overlaps with an existing one, merge them into a single clear statement.
- **Re-group** — ensure related requirements are grouped under the same section.
- **Re-number** — keep section numbers sequential (1, 2, 3, …).
- **Keep it concise** — remove redundancy. Each requirement should be a short, actionable bullet point.
- **Preserve the header** (title, description, and `---` separator) exactly as-is.

## Step 4: Update the file

Write the refactored content back to `.copilot/instructions.md`.

## Step 5: Report

Briefly summarize:
- What requirement was added
- Which section it was placed in
- Any reorganization that was performed
