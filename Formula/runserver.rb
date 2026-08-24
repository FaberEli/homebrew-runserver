class Runserver < Formula
  desc "Local services manager for recorded open-source projects (DeepSeek Harness, SillyTavern, llamactl, zim-mcp-server) — Web UI on :12345"
  homepage "https://github.com/FaberEli/RunServer"
  url "https://github.com/FaberEli/RunServer/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "7262714a245aeb5183096d08de58ba8369d6fb05fc331094712d93a190204866"
  license "MIT"

  # RunServer is pure Node.js (no native build). The formula only needs
  # `node` on PATH at runtime — the wrapper script in `bin/runserver`
  # resolves the real entry relative to itself, so a `npm i -g` install
  # and a brew install behave identically. We mark node as :build because
  # the install script uses `npm` to set up the wrapper.
  depends_on "node" => :build

  def install
    # bin/runserver is a bash wrapper that execs src/cli.mjs via node.
    bin.install "bin/runserver"
    # Keep the rest of the source in pkgshare for transparency / offline
    # use — the wrapper only needs bin/ at runtime, but pkgshare makes
    # debugging easier (`brew cat runserver` shows everything).
    pkgshare.install "src", "package.json", "README.md", "LICENSE", "CHANGELOG.md", "CONTRIBUTING.md"
  end

  def caveats
    <<~EOS
      RunServer is installed.

      Web UI:
        runserver web
        open http://127.0.0.1:12345

      Run as a launchd service (auto-start on login + restart on crash):
        brew services start runserver
        brew services stop  runserver
        brew services info  runserver

      Logs:    #{var}/log/runserver.log
      Errors:  #{var}/log/runserver.error.log
      Config:  #{HOMEBREW_PREFIX}/share/runserver

      Adding projects is a single-file change — drop a `.mjs` into
      `src/projects/` and restart. See:
        https://github.com/FaberEli/RunServer#adding-a-new-project
    EOS
  end

  service do
    run [opt_bin/"runserver", "web"]
    keep_alive true
    run_at_load true
    log_path var/"log/runserver.log"
    error_log_path var/"log/runserver.error.log"
    working_dir HOMEBREW_PREFIX
  end

  test do
    assert_match "RunServer", shell_output("#{bin}/runserver --help")
  end
end
