include RunCommand

private def run_commands(log : File)
  @commands.each_with_index do |cmd, index|
    run_command(cmd, index, log)
    break if @failed_exit_code
  end
end
