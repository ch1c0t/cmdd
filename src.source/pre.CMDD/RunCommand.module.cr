include StripANSI
include ProgressLogger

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

private def record_result(cmd, output, status) : Nil
  @results << CommandResult.new(
    command: cmd, output: strip_ansi(output), exit_code: status
  )
  @failed_exit_code = status unless status == 0
end

private def report_command(index, cmd, status, started) : Nil
  elapsed = (Time.monotonic - started).total_seconds.round(2)
  state = status == 0 ? "SUCCESS" : "FAILED"
  detail = "#{cmd} (exit #{status}, #{elapsed}s)"
  progress_command(index, @commands.size, state, detail)
end
