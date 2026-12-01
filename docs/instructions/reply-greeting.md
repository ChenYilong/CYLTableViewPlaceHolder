# Reply greeting (tag: `reply-greeting`)

Added 2026-11-28 by the owner. Applies to every reply in this repository.

1. Start every reply with a greeting, then give the answer.
2. Format: `Hi, <OS>/<folder>:`
   - `<OS>`: the operating system of the session (`macOS`, `Windows`, `Linux`).
   - `<folder>`: the name of the folder of the **Git project** you are working in, **not** of the folder the agent
     process was started in. The owner starts the agent and then uses `cd` to enter the project.
     - It is the last path component of the repository root (`git rev-parse --show-toplevel`), also when the current
       directory is a subfolder of it.
     - In a linked worktree (for example a temporary one), use the name of the project's main checkout folder, not the
       worktree's.
     - Only while the session works in no Git project, use the name of the current folder.
3. Example: the agent is started in a parent folder `workspace`, then `cd` enters the Git project
   `CYLTabBarController`. Correct: `Hi, macOS/CYLTabBarController:`. Wrong: `Hi, macOS/workspace:`.
