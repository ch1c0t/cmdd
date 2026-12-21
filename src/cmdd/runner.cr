module CMDD
  class Runner
    include RunCommands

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
      File.open(@log_path, "w") { |log| run_commands(log) }
      File.write(@yaml_path, @results.to_yaml)
      puts @run_dir
      @failed_exit_code || 0
    end
  end
end
