HELP_MESSAGE = <<-S
cmdd is to execute sequences of shell commands auditably.

For example, put commands into list_of_commands.yml:

    - "printf 'first command\\n'"
    - "printf 'second command\\n'"

Then run:

    cmdd list_of_commands.yml

Commands are executed sequentially, each in its own PTY. Their output is
streamed to the terminal and saved under:

    ~/.local/state/cmdd/runs/<run-id>/

Each invocation creates a unique run directory and prints its path to STDOUT.
The directory contains two reports:

    visual_stream.log  Human-readable command and output stream
    results.yaml       Machine-readable command, output and exit_code

If a command exits with a non-zero status, cmdd stops before running the
remaining commands and exits with that command's status.

Like tmux.run, cmdd uses crystal.pty and records the combined PTY output.

To implement, consult:

  https://github.com/ch1c0t/crystal.pty
  https://github.com/ch1c0t/tmux.run
S

def print_help
  puts HELP_MESSAGE
end
