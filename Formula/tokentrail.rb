class Tokentrail < Formula
  desc "Local ledger and trail-map for Claude Code spend"
  homepage "https://tokentrail.benjaminloschen.com"
  url "https://github.com/loschenbd/tokentrail/archive/refs/tags/v0.25.0.tar.gz"
  sha256 "74ae6d5113bafc5962246d58672521fdfdf52d6b3060ca5ed707c99270e79ce6"
  license "MIT"

  # Pin a Node LTS that better-sqlite3 ships a prebuilt binary for. An
  # unpinned `node` (currently v26) can run ahead of those prebuilds,
  # forcing a multi-minute node-gyp source build that also requires an
  # up-to-date Xcode Command Line Tools install. Homebrew disabled node@20
  # on 2026-10-28, which broke fresh installs; node@24 is supported until
  # 2028-10-30. Tokentrail 0.24.1+ pins better-sqlite3 ~12.9.0, which has
  # prebuilds for Node 20 and 24.
  depends_on "node@24"
  depends_on "python" => :build

  def install
    # Don't use std_npm_args — it forces --build-from-source on native modules,
    # which makes better-sqlite3 compile via node-gyp (multi-minute step).
    # Plain `npm install` lets it fetch the npm-prebuilt binary (~5s).
    system "npm", "install", "--no-audit", "--no-fund", "--include=dev"

    # The source tarball has TypeScript sources but no dist/ (gitignored).
    # package.json's bin points at dist/src/index.js, so we have to build.
    system "npm", "run", "build"

    # Drop devDeps now that the build is done — keeps libexec lean.
    system "npm", "prune", "--omit=dev"

    # Build the native SwiftUI menu-bar app BEFORE staging libexec. build.sh
    # emits scripts/menubar-native/dist/Tokentrail.app inside the source tree;
    # `tokentrail init` later copies it into ~/Applications/ and registers a
    # LaunchAgent (post_install can't write there reliably). Built from source
    # here, so it's ad-hoc signed with no com.apple.quarantine — Gatekeeper
    # runs it without a prompt. Guarded: if the Swift toolchain is missing the
    # CLI still installs and `tokentrail init` prints a build hint.
    begin
      system "bash", "scripts/menubar-native/build.sh"
    rescue
      opoo "Menu-bar app build failed (Swift toolchain?) — CLI installed. Run " \
           "`xcode-select --install` and `brew reinstall tokentrail`, then " \
           "`tokentrail setup app --apply` to add it."
    end

    libexec.install Dir["*"]
    chmod 0755, libexec/"dist/src/index.js"
    bin.install_symlink libexec/"dist/src/index.js" => "tokentrail"
  end

  def caveats
    <<~EOS
      On a new install, see what the last 7 days of Claude Code cost:

        tokentrail

      That only reads your transcripts in ~/.claude/projects and changes
      nothing else. Then it offers each set-up step on its own (the launchd
      daemon, the menu-bar app, plan limits, the Claude Code statusline,
      skills and the Stop hook), with what it writes and the command that
      undoes it. `tokentrail setup` shows them again; `tokentrail init` does
      them all at once.

      The menu-bar app is built from source during install, so it's ad-hoc
      signed and runs without a Gatekeeper prompt. If it didn't build, install
      the Swift toolchain with `xcode-select --install`, run
      `brew reinstall tokentrail`, then `tokentrail setup app --apply`.

      To remove it, run `tokentrail uninstall` before `brew uninstall tokentrail`.
      It undoes each set-up step and moves Tokentrail's data to the Trash;
      `tokentrail uninstall --dry-run` lists it all first.
    EOS
  end

  livecheck do
    url :stable
    strategy :github_latest
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tokentrail --version")
  end
end
