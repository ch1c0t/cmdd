require "file_utils"
require "process"
require "pty"
require "yaml"
require "yaml/serialization"

module CMDD

  module CMDD
    module Config
      # Compute the run timestamp once so both report files share the same name.
      @@now : Time = Time.local

      def self.target_dir : String
        home = ENV["HOME"]? || raise "HOME environment variable is not set"
        File.join(home, ".local", "state", "cmdd", "runs")
      end

      def self.timestamp : String
        calendar_str = @@now.to_s("%Y%m%d_%H%M%S")
        "#{calendar_str}.#{@@now.to_unix}.#{Process.pid}"
      end

      def self.output_yaml_path : String
        File.join(target_dir, "#{timestamp}.yaml")
      end

      def self.output_log_path : String
        File.join(target_dir, "#{timestamp}.visual_stream.log")
      end
    end
  end

  module CMDD
    struct CommandResult
      module YAMLBlockStringConverter
        def self.to_yaml(value : String, builder : YAML::Nodes::Builder)
          builder.scalar(value, style: YAML::ScalarStyle::LITERAL)
        end

        def self.from_yaml(ctx : YAML::ParseContext, node : YAML::Nodes::Node) : String
          String.new(node.as(YAML::Nodes::Scalar).value)
        end
      end

      include YAML::Serializable

      property command : String

      @[YAML::Field(converter: CommandResult::YAMLBlockStringConverter)]
      property output : String

      property exit_code : Int32

      def initialize(@command, @output, @exit_code)
      end
    end
  end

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

      @results : Array(CommandResult)
      @yaml_path : String
      @log_path : String
      @failed_exit_code : Int32? = nil

      def initialize(@commands : Array(String))
        FileUtils.mkdir_p(Config.target_dir)

        @yaml_path = Config.output_yaml_path
        @log_path = Config.output_log_path
        @results = [] of CommandResult
      end

      def run! : Int32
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

end

