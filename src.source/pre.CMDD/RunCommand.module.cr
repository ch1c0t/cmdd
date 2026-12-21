include StripANSI

private def run_command(
  cmd : String,
  index : Int32,
  log : File
)
  log.puts "\n[#{index + 1}] #{cmd}"
  session = PTY::Session.new(
    env: {"CMDD_RUN_DIR" => @run_dir}
  )
  begin
    command = PTY::Command.new(cmd, session)
    output, status = command.execute_inside_pty do |chunk|
      log.write(chunk.to_slice)
      log.flush
    end
  ensure
    session.terminate if session.started?
  end
  @results << CommandResult.new(
    command: cmd,
    output: strip_ansi(output),
    exit_code: status
  )
  @failed_exit_code = status unless status == 0
end
