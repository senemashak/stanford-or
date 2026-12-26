# Operations Research at Stanford: website

A proposed modern version of [or.stanford.edu](https://or.stanford.edu/).

**Want to change something?** See [CONTRIBUTING.md](CONTRIBUTING.md). You can do it all in your browser.

## For maintainers

### Review a change

Open the pull request, look at **Files changed**, and confirm that the check passed. Then choose **Review changes → Approve** and **Merge**. The site updates within a few minutes. The first time someone contributes, GitHub may ask you to approve running the check.

### Add a maintainer

Give them write access under **Settings → Collaborators**, and add their username to [`.github/CODEOWNERS`](.github/CODEOWNERS). Have at least two, because GitHub does not let people approve their own pull requests.

### First-time setup

1. **Publish:** in **Settings → Pages**, choose **Deploy from a branch**, `main`, `/ (root)`.
2. **Show the edit links:** set `on_github: true` in `_config.yml`.
3. **Require approval:** in **Settings → Rules → Rulesets**, create a branch ruleset. Set enforcement to **Active** and target the default branch. Turn on **Require a pull request before merging** with 1 approval and **Require review from Code Owners**. Turn on **Require status checks to pass** and add `check`, which is listed after it has run once.
4. While there is only one maintainer, add **Repository admin** to the ruleset's bypass list, so that you can merge your own changes.

### Upcoming talks

The home page and the Where to find us page link to the live [RAIN/OR schedule](https://rain.stanford.edu/), so those talks need no upkeep here. Any other talk added to `_data/seminars.yml` appears until its date passes. It disappears the next time the site is rebuilt, which happens on every merge.

### Going official

Set `draft: false` in `_config.yml` to remove the "proposed redesign" strip and let search engines index the site. Do this only once the program has adopted it. If the address changes, update `url` and `baseurl` too.
