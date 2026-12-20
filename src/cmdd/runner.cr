module CMDD
  class Runner
  class Runner
    module StripANSI
      def strip_ansi(text : String) : String
        text
          .gsub("\r\n", "\n")
          .gsub(/\e\[[0-9;]*[a-zA-Z]/, "")
      end
    end
  
    include StripANSI
  
    @commands : Array(String) = [] of String
    @results : Array(CommandResult) = [] of CommandResult
    @yaml_path : String = ""
    @log_path : String = ""
    @failed_exit_code : Int32? = nil
  
    def run!(commands : Array(String)) : Int32
      @commands = commands
      FileUtils.mkdir_p(Config.target_dir)
  
      @yaml_path = Config.output_yaml_path
      @log_path = Config.output_log_path
      @results = [] of CommandResult
      @failed_exit_code = nil
      File.open(@log_path, "w") do |log|
        run_commands(log)
      end
  
      File.write(@yaml_path, @results.to_yaml)
  
      puts "\nHigh-precision PTY serialization complete: #{@yaml_path}"
      puts "Human-readable output saved: #{@log_path}"
  
      @failed_exit_code || 0
    end
  
    private def run_commands(log : File)
      @commands.each_with_index do |cmd_str, index|
        puts "Processing inside PTY #{index + 1}/#{@commands.size}: '#{cmd_str}'"
  
        log.puts "\n\e[1;34m[Running PTY]: #{cmd_str}\e[0m"
        log.flush
  
        command = PTY::Command.new(cmd_str)
        raw_pty_output, exit_code = command.execute_inside_pty do |live_chunk|
          STDOUT.print(live_chunk)
          STDOUT.flush
  
          log.write(live_chunk.to_slice)
          log.flush
        end
  
        @results << CommandResult.new(
          command: cmd_str,
          output: strip_ansi(raw_pty_output),
          exit_code: exit_code
        )
  
        if exit_code != 0
          puts "\n[!] PTY Command broke with code #{exit_code}. Terminating automation."
          log.puts "\n\e[1;31m[cmdd] Execution halted inside PTY. Skipped remaining steps.\e[0m\n"
          log.flush
  
          @failed_exit_code = exit_code
          break
        end
      end
    end
  end
end
