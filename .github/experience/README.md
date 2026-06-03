# Experience Index

This folder stores **accumulated lessons learned and domain knowledge** for the Crimson project.

## Layout

- `{agent-name}.agent.md` — per-agent experience file. One entry per agent in `.github/agents/`. Holds high-level orchestration / coding lessons, recurring pitfalls, and skills accumulated by that agent.
- `{domain}/` — aspect-based domain knowledge folders. Each domain folder has a `README.md` index plus one Markdown file per aspect (e.g. `godot/scene-tree.md`, `art-pipeline/pixellab.md`).

## Conventions

- **Update by aspect, never by date.** Merge new findings into the matching aspect file; never create new dated files such as `research-2026-06-03-*.md`.
- Aspect filenames are **lowercase kebab-case nouns** describing the topic.
- Each aspect file ends with a `*Last updated: <date> — <one-line summary>.*` footer.
- If no fitting aspect exists for new knowledge, add a new aspect file and link it from the domain's `README.md` index.

## Why

A flat list of dated notes becomes unsearchable as the project grows. Organizing by domain × aspect keeps each topic in exactly one place that is easy to find, easy to update, and easy to point a sub-agent at via `Read the aspect file at .github/experience/<domain>/<aspect>.md before starting`.
