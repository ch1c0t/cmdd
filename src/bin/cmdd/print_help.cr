HELP_MESSAGE = <<-S
cmdd runs shell command sequences auditably.

For example, put commands into list_of_commands.yml:

    - "ls --color=always -la"
    - "echo 'Success'"

Run the sequence:

    cmdd list_of_commands.yml

Commands run sequentially, each in its own PTY session. A run creates
a unique directory under:

    ~/.local/state/cmdd/runs/

Set CMDD_RUNS_DIR to use another reports root, such as a shared
directory. Each invocation still creates its own unique run directory.

cmdd prints only the absolute run-directory path to STDOUT. It contains:

    results.yaml       Machine-readable command results
    visual_stream.log  Human-readable command and output stream

Progress is logged to STDERR with timestamps and the [cmdd] prefix.
Each command logs START and SUCCESS or FAILED with its exit code.
The transcript header is flushed before command execution begins.

Each command receives CMDD_RUN_DIR, the run directory path. Use it
for run-local files shared by commands. Shell variables do not persist
between commands because each command gets its own shell.

Execution stops at the first non-zero command status. cmdd returns
that status.

Like tmux.run, cmdd uses crystal.pty:
https://github.com/ch1c0t/crystal.pty
https://github.com/ch1c0t/tmux.run
S

def print_help
  puts HELP_MESSAGE
end
