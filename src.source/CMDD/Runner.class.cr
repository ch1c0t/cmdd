include RunCommands
include ProgressLogger

@run_dir : String
@results : Array(CommandResult)
@yaml_path : String
@log_path : String
@failed_exit_code : Int32? = nil

def initialize(@commands : Array(String))
  @run_dir = Config.create_run_dir
  @yaml_path = Config.output_yaml_path(@run_dir)
  @log_path = Config.output_log_path(@run_dir)
  @results = [] of CommandResult
end

def run! : Int32
  progress("Starting run with #{@commands.size} commands")
  progress("Reports directory: #{@run_dir}")
  File.open(@log_path, "w") { |log| run_commands(log) }
  File.write(@yaml_path, @results.to_yaml)
  report_summary
  puts @run_dir
  @failed_exit_code || 0
end

private def report_summary : Nil
  failed = @failed_exit_code
  state = failed ? "failed (exit #{failed})" : "completed"
  progress("Run #{state}: #{@results.size}/#{@commands.size} commands")
  progress("Results: #{@yaml_path}")
  progress("Transcript: #{@log_path}")
end
