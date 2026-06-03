---
name: crimson-gitcommit
description: Stage all changes in the Crimson repo, generate a commit message from the diff, commit all changed files, and push all local commits to the remote branch. Use this skill when asked to commit, push, save changes, or do a git commit in the Crimson project.
---

# Crimson Git Commit Workflow

When invoked, follow these steps exactly.

When the user says **"commit"**, interpret that as:

1. stage **all changed files**
2. create the needed commit for the current work
3. push **all local commits** on the current branch to the remote repository
4. if sync conflicts appear, resolve them before finishing

## Step 1: Stage all changes

Run:

```shell
git add -A
```

## Step 2: Check for staged changes

Run:

```shell
git diff --cached --stat
git diff --cached --name-status
```

If there are no staged changes, inform the user "No changes staged. Nothing to commit." and stop.

## Step 3: Generate or use a commit message

- If the user provided a commit message, use it as-is.
- If no message was provided, analyze the diff output and generate a concise, descriptive commit message summarizing what changed. The message should:
  - Start with a short summary line (≤72 chars)
  - Optionally include bullet points for notable changes

## Step 4: Commit

Run:

```shell
git commit -m "<generated or provided message>"
```

## Step 5: Push

Run:

```shell
git push
```

If the push requires synchronizing with the remote branch first, complete the needed pull/rebase workflow and resolve any conflicts before retrying the push.

## Step 6: Report

Summarize what was committed and pushed, including the commit message and a brief list of changed files.
