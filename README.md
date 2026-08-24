# homebrew-runserver

Homebrew tap for **[RunServer](https://github.com/FaberEli/RunServer)** — a local services manager for recorded open-source projects.

## Install

```sh
brew tap FaberEli/runserver
brew install runserver
brew services start runserver
open http://127.0.0.1:12345
```

After that, the RunServer Web UI runs as a launchd agent (auto-start on login + restart on crash). `runserver list` shows the recorded projects; click any card to start / stop / restart it.

## Updating

```sh
brew update
brew upgrade runserver
brew services restart runserver
```

## License

MIT. RunServer is MIT (© FaberEli).
