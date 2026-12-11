# homebrew-tokentrail

Homebrew tap for [Tokentrail](https://github.com/loschenbd/tokentrail) — a
local ledger and trail-map for Claude Code spend.

## Install

```bash
brew install loschenbd/tokentrail/tokentrail
```

Then run `tokentrail dashboard` to open the setup wizard at
http://127.0.0.1:4920/welcome.

Homebrew 6 and later ask before loading a formula from a tap outside their
own: *Homebrew will trust and load this formula:
loschenbd/tokentrail/tokentrail*. Answer `y`. That trusts this one formula,
not the whole tap, for your macOS account. Use the full name as above:
`brew tap loschenbd/tokentrail` followed by `brew install tokentrail` is
refused. The formula is [Formula/tokentrail.rb](Formula/tokentrail.rb), if you
want to read it first.

## Notes

- macOS only. The CLI installs on Linux but `init` and the dashboard
  wizard refuse with a clear message.
- If the install fails compiling `better-sqlite3`, run
  `xcode-select --install` to get the Xcode Command Line Tools.

## Upgrading

```bash
brew update
brew upgrade tokentrail
```

Each account's dashboard daemon restarts onto the new version within a
minute. Upgrading from 0.19.0 or earlier: run `tokentrail init` once in each
Mac account that uses Tokentrail.

`brew upgrade` updates Tokentrail only while Homebrew trusts its formula, and
it keeps that trust per macOS account. An install from before Homebrew 6 may
not be trusted, and then `brew upgrade` skips it without saying so. To fix it:

```bash
brew trust --formula loschenbd/tokentrail/tokentrail
```

From 0.24.0, `tokentrail doctor` checks this for you.
