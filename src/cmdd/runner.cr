module CMDD
  class Runner
    module StripANSI
      def strip_ansi(text : String) : String
        text
          .gsub("\r\n", "\n")
          .gsub(/\e\[[0-9;]*[a-zA-Z]/, "")
      end
    end

    include StripANSI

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
      puts "Run directory: #{@run_dir}"

      File.open(@log_path, "w") do |log|
        run_commands(log)
      end

      File.write(@yaml_path, @results.to_yaml)

      puts "\nCommand results saved: #{@yaml_path}"
      puts "Human-readable output saved: #{@log_path}"

      @failed_exit_code || 0
    end

    private def run_commands(log : File)
      @commands.each_with_index do |cmd_str, index|
        puts "Processing inside PTY #{index + 1}/#{@commands.size}: '#{cmd_str}'"

        log.puts "\n\e[1;34m[Running PTY]: #{cmd_str}\e[0m"
        log.flush

        # Each command gets a fresh shell, but the run directory is shared through
        # an explicit environment variable so commands can exchange run-local files.
        session = PTY::Session.new(env: {"CMDD_RUN_DIR" => @run_dir})
        begin
          command = PTY::Command.new(cmd_str, session)
          raw_pty_output, exit_code = command.execute_inside_pty do |live_chunk|
            STDOUT.print(live_chunk)
            STDOUT.flush

            log.write(live_chunk.to_slice)
            log.flush
          end
        ensure
          session.terminate if session.started?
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
