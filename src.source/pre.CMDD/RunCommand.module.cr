include StripANSI
include ProgressLogger
include CommandReporting

private def run_command(
  cmd : String,
  index : Int32,
  log : File
)
  progress_command(index, @commands.size, "START", cmd)
  log.puts "\n[#{index + 1}] #{cmd}"
  log.flush
  started = Time.monotonic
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
  record_result(cmd, output, status)
  report_command(index, cmd, status, started)
end
