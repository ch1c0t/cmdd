HELP_MESSAGE = <<-S
cmdd is to execute sequences of commands auditably.

For examples:

    cmdd list_of_commands.yml

would execute a sequence specified in list_of_commands.yml and save reports
about it to a dedicated directory in ~/.local/state/cmdd/runs/.

Like tmux.run, it uses crystal.pty and produces the same kind of human- and
machine-readable reports as tmux.run.

To implement, consult:

  https://github.com/ch1c0t/crystal.pty
  https://github.com/ch1c0t/tmux.run
S

def print_help
  puts HELP_MESSAGE
end
