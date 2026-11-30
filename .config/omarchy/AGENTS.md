# Omarchy config

User config only. Never edit `/usr/share/omarchy/`. Product behavior is logged in the dotfiles repo `DECISIONS.md`; read it before a placement, theme, border, or notification change.

## Island

The running plugin is the git checkout `~/.config/omarchy/plugins/guilhermerisu.island` (`origin`: `https://github.com/Guilhermerisu/island.git`). `~/.config/omarchy/island.json` is outside that repo. Accepted behavior as of 2026-11-11 is top-right placement, scale origin `Item.Right`, horizontal hide/reveal, and 20px top and right clearance. Do not recreate or apply a patch file for these customizations.

`main` must stay a fast-forward of `origin/main`. Local UI changes belong on the branch `local`. `hooks/post-update.d/island-update` is the only updater. `omarchy update` calls it through `island-bottom.hook`, and the in-island banner calls it too. It fast-forwards `main`, rebases `local` onto that new `main`, and leaves `local` checked out. It refuses a dirty tree, a rebase conflict, or any checked-out branch other than `main` or `local`.

### When changing the island

- Edit the checkout above. Do not commit those edits on `main`.
- Do not `git reset --hard`, `git checkout -- .`, or `git switch --detach` in that repo.
- Uncommitted edits are fine while iterating. Hot reload picks up saved QML.
- Before finishing, or before any update, commit the finished work on `local`:
  - No `local` branch yet: `git switch -c local`, commit, leave that branch checked out.
  - Already on `local`: commit there.
  - On `main` with a new dirty tree while `local` already exists: `git stash push -u -m 'island wip'`, `git switch local`, `git stash pop`, then commit. Do not `git switch -C local`.
- Do not run `omarchy plugin update` for this plugin. Use `hooks/post-update.d/island-update` after the work is committed on `local`.
- Do not bypass a refusal by moving the customization onto `main`.

### When updating the island

Run `bash hooks/post-update.d/island-update` from this directory. It records `backup/local-<timestamp>`, fast-forwards `main`, rebases `local`, and switches back to `local`. On conflict it aborts and stays on the previous `local`. Then run `omarchy-shell shell rescanPlugins` only after a successful run. Resolve a conflict by hand and keep the backup ref. Do not reapply an old patch.
