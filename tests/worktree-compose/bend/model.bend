import Base

# The Compose objects the experiment cares about. The project name is the
# only input that must differ per worktree.
type Worktree is Data:
  Worktree{name: String, api: U32}

def network(w: Worktree) -> String:
  match w:
    case Worktree{name, api}:
      String.append(name, "_default")

def volume(w: Worktree) -> String:
  match w:
    case Worktree{name, api}:
      String.append(name, "_db-data")

def api_port(w: Worktree) -> U32:
  match w:
    case Worktree{name, api}:
      api

def wt_a() -> Worktree:
  Worktree{"wt-a", 41001}

def wt_b() -> Worktree:
  Worktree{"wt-b", 41002}

def main() -> IO(Unit):
  do IO<Unit>:
    IO.print(network(wt_a()))
    IO.print(network(wt_b()))
