# Source of truth for the Homebrew cask published to the pago/homebrew-simpleedit
# tap. `scripts/render-cask.mjs` fills in the version and digests for one release;
# the tap repo only ever holds rendered output, so edit this file, not the tap.
cask "simpleedit" do
  # electron-builder names the x64 disk image without an arch suffix, so the
  # Intel value is deliberately empty rather than "x86_64".
  arch arm: "-arm64", intel: ""

  version "0.35.1"
  sha256 arm:   "44631417667176f07a2a1814f2c56a9af0203f8a3c199e6a53da3d327d5a1788",
         intel: "c8b96d07477df042700f73fb5013e7a6061b71f382efe7d007b05c27105fafb2"

  url "https://github.com/pago/simpleedit-releases/releases/download/v#{version}/SimpleEdit-#{version}#{arch}.dmg"
  name "SimpleEdit"
  desc "Opinionated agentic development environment"
  homepage "https://github.com/pago/simpleedit-releases"

  livecheck do
    url :url
    strategy :github_latest
  end

  # LSMinimumSystemVersion of the packaged bundle is 13.0 (Electron 44 dropped
  # macOS 12). The bare symbol means "Ventura or newer" (`maximum_macos:` is the
  # upper-bound form).
  depends_on macos: :ventura

  app "SimpleEdit.app"

  # The bundled wrapper runs the app's own Node, so `simpleedit` works on PATH
  # without a separate Node install.
  binary "#{appdir}/SimpleEdit.app/Contents/Resources/bin/simpleedit"

  # SimpleEdit is signed by scripts/mac-sign.cjs (a stable self-signed certificate when configured, else ad-hoc) but not notarized,
  # so macOS blocks a quarantined copy on first launch and sends the user to
  # System Settings. Clearing the flag here is what keeps `brew install` a
  # single step. Runs after the app stanza has moved the bundle into appdir.
  # `{{appdir}}` is a step template token that brew expands when the step runs;
  # the block is not cask Ruby, so `#{appdir}` would not resolve here.
  # `postflight_steps` needs Homebrew 5.1.14+, which adds no requirement: the
  # README's `brew trust` step already needs Homebrew 6.
  postflight_steps do
    run "/usr/bin/xattr", args: ["-dr", "com.apple.quarantine", "{{appdir}}/SimpleEdit.app"]
  end

  # `brew upgrade` replaces the app in place; these are only removed on
  # `brew uninstall --zap`.
  zap trash: [
    "~/Library/Application Support/SimpleEdit",
    "~/Library/Logs/SimpleEdit",
    "~/Library/Preferences/com.simpleedit.app.plist",
    "~/Library/Saved Application State/com.simpleedit.app.savedState",
  ]
end
