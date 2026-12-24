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
