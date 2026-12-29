# Useful CLI tools

## `catgpt`

Add `catgpt` to your path and make executable with `chmod +x catgpt`.

Then:

```
catgpt my_package/my_module/*.py my_package/my_other_module/something.py
```

## `issue-watch`

`issue-watch` shows a desktop notification for each new event on your GitHub issues and PRs.
It is for macOS. It needs the [`gh`](https://cli.github.com) CLI, logged in, and Python 3.

Each event shows as a small panel in the top right corner of the screen. The panel stays
until you click it. A click opens the event on GitHub, and the ✕ closes the panel only.
The panel is `issue-watch-popup.swift`, which must stay beside the script. The first pass
compiles it with `swiftc`, from the Xcode command line tools. Without `swiftc`, the script
uses `terminal-notifier`, and macOS then hides each notification after some seconds.

One pass reads:

- the issues and PRs that are assigned to you
- the issues and PRs that mention you
- your own PRs

It notifies on each comment and each review that contains 🤖. Thus you get the comments
that an agent posts, also when the agent posts with your account. With `--all`, it
notifies also on a comment or a review of a different account, a new issue or PR, a close
or a merge, and a CI result of your open PRs.

```
issue-watch                          # one pass
issue-watch --all                    # all events, not only the 🤖 comments
issue-watch --repo owner/name        # only this repository; give the option again for more
issue-watch --dry-run --since 2h     # print the events of the last 2 hours, change nothing
issue-watch install --interval 120   # run a pass every 120 seconds, from login (launchd)
issue-watch uninstall
```

The first pass shows nothing. It records the start time, and later passes show the events
after it. The state is in `~/.cache/issue-watch/state.json`, and the log of the launchd
runs is in `~/Library/Logs/issue-watch.log`.
