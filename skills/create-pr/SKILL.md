---
name: create-pr
description: Commit current repo changes with a descriptive message, push to a remote branch, and open a pull request with a description. Use when asked to commit and open a PR, or to wrap up work into a pull request.
---

# Create PR

Commits the working tree, pushes it, and opens a pull request — end to end.

## Steps

1. **Inspect changes**
   - Run `git status` and `git diff` to see what changed.
   - If there is nothing to commit, stop and report that.

2. **Branch check**
   - If on `main`/`master` (or another protected default branch), create a feature branch: `git checkout -b <type>/<short-description>`.
   - If already on a feature branch, reuse it.

3. **Stage and commit**
   - `git add -A`
   - Write a Conventional Commits message (`feat:`, `fix:`, `docs:`, `refactor:`, `chore:`) summarizing what changed and why, based on the actual diff.
   - Do not add `Co-Authored-By` or AI-attribution trailers.

4. **Push**
   - `git push -u origin <branch-name>`

5. **Create the PR**
   - Use `gh pr create --title "<title>" --body "<description>"`.
   - Title mirrors the commit summary; body explains what changed, why, and any testing/verification performed.
   - Reference related issues (e.g., `Fixes #123`) if known from context.
   - No attribution text in the PR body.

## Notes

- Requires `gh` CLI authenticated for the repo (`gh auth status`); if not authenticated, tell the user to run `gh auth login`.
- Keep the PR focused on the current changes — don't bundle unrelated work.
- If the diff spans clearly unrelated concerns, ask the user before splitting into multiple commits/PRs.
