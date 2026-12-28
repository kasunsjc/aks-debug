---
name: github-issue-to-draft-pr
description: Work a GitHub issue in aks-debug on a separate branch, link a draft pull request, and track it in the Feature Releases project.
---

# GitHub issue to draft pull request

1. Read the issue and comments with `gh issue view <number> --comments`.
   Check its acceptance criteria, project membership, and any linked open
   PRs before making changes.
2. Check the worktree and create a topic branch from the default branch for
   new work. If the issue already has a draft PR, use its topic branch
   instead of opening a duplicate. Never commit directly to `main`.
3. Implement and validate the fix. Commit only the relevant changes, then
   push the topic branch when a PR is requested.
4. Open or update the draft PR against the default branch. Explain the
   change and what was verified. Add `Fixes #<number>` in the PR body to
   link the issue and close it when the PR merges.
5. When asked to add the work to the repository project, verify the issue's
   existing membership and add missing items to
   [Feature Releases](https://github.com/users/kasunsjc/projects/11).
   `gh project item-add 11 --owner kasunsjc --url <issue-or-pr-url>` adds
   an item. Keep the existing issue status unless a status change was requested.
6. Confirm the draft and issue link with
   `gh pr view <number> --json isDraft,closingIssuesReferences,projectItems,url`.
   Report the PR URL and Project membership. Do not mark the PR ready or
   merge it unless asked.
