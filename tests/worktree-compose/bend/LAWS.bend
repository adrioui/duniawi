import Base
import ./model.bend as M

law network_is_project_scoped:
  for x: Nat
  {M.network(M.wt_a()) == "wt-a_default" : String}

law volume_is_project_scoped:
  for x: Nat
  {M.volume(M.wt_b()) == "wt-b_db-data" : String}

law equal_project_shares_network:
  for x: Nat
  {M.network(M.Worktree{"same", 1}) == M.network(M.Worktree{"same", 2}) : String}
