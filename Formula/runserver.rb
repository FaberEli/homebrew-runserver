class Runserver < Formula
  desc "Local services manager for recorded open-source projects (DeepSeek Harness, SillyTavern, llamactl, zim-mcp-server) — Web UI on :12345"
  homepage "https://github.com/FaberEli/RunServer"
  url "https://github.com/FaberEli/RunServer/archive/refs/tags/v0.3.2.tar.gz"
  sha256 "469b2e47e31e085d8acc68aca45f3020fd98c4980c19053f74482abaad991e6e"
  license "MIT"

  # RunServer is a pure Node.js ESM project — no native code, no build
  # step. We intentionally do NOT depend_on "node" because pulling
  # Homebrew's node (currently 26.x) drags in ~30 native deps (icu4c,
  # brotli, c-ares, fmt, libuv, ...) that take minutes to compile and
  # fight with user-managed runtimes (vmr / asdf / nix). Users who
  # already have a working `node` on PATH (any 20+) get a tiny install
  # in seconds; users without one will get a clear error from the
  # wrapper pointing them at the right tool.

  def install
    # bin/runserver is a bash wrapper that execs `node src/cli.mjs` —
    # it resolves the real entry relative to itself, so symlinks, hard
    # links, and PATH all "just work".
    bin.install "bin/runserver"
    # Keep the rest of the source in pkgshare for transparency / offline
    # use — `brew cat runserver` shows everything if the formula
    # repo ever disappears.
    pkgshare.install "src", "package.json", "README.md", "LICENSE", "CHANGELOG.md", "CONTRIBUTING.md"
  end

  def post_install
    # Sanity check: refuse to silently install if `node` is missing on
    # PATH. Without this, `brew services start runserver` would create
    # a launchd job that fails to exec.
    node_path = which("node")
    if node_path.nil?
      ohai "node was not found on PATH."
      ohai "RunServer needs a Node.js runtime to start. Install one via:"
      ohai "  - Homebrew:  brew install node"
      ohai "  - vmr:       vmr use node@<version>"
      ohai "  - asdf:      asdf install nodejs <version>"
      ohai "Then run: brew services restart runserver"
    else
      ohai "found node at #{node_path}"
    end
  end

  def caveats
    <<~EOS
      RunServer is installed.

      Run as a launchd service (auto-start on login + restart on crash):
        brew services start runserver
        brew services stop  runserver
        brew services info  runserver

      Or run it once for a quick test:
        runserver web
        open http://127.0.0.1:12345

      Logs:    #{var}/log/runserver.log
      Errors:  #{var}/log/runserver.error.log
      Config:  #{HOMEBREW_PREFIX}/share/runserver

      RunServer is pure Node.js. The formula does not pull node as a
      dependency — use whichever runtime manager you prefer
      (Homebrew / vmr / asdf / nix). It needs Node 20+ on PATH at
      service start time.
    EOS
  end

  service do
    run [opt_bin/"runserver", "web"]
    keep_alive true
    run_at_load true
    # launchd inherits an essentially empty PATH (/usr/bin:/bin/...).
    # runserver needs a node runtime on PATH, so we forward the PATH
    # the user had at `brew install` time. Users with vmr/asdf/nix
    # get their toolchains picked up; users with Homebrew's node also
    # work because /opt/homebrew/bin is in PATH.
    environment_variables PATH: ENV["PATH"]
    log_path var/"log/runserver.log"
    error_log_path var/"log/runserver.error.log"
    working_dir HOMEBREW_PREFIX
  end

  test do
    assert_match "RunServer", shell_output("#{bin}/runserver --help")
  end
end
