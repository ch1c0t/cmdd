require "file_utils"
require "process"
require "pty"
require "yaml"
require "yaml/serialization"

module CMDD
  module StripANSI
    def strip_ansi(text : String) : String
      text
        .gsub("\r\n", "\n")
        .gsub(/\e\[[0-9;]*[a-zA-Z]/, "")
    end
  end

  module RunCommand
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
  end

  module RunCommands
    include RunCommand
    
    private def run_commands(log : File)
      @commands.each_with_index do |cmd, index|
        run_command(cmd, index, log)
        break if @failed_exit_code
      end
    end
  end

  module YAMLBlockStringConverter
    def self.to_yaml(
      value : String,
      builder : YAML::Nodes::Builder
    )
      builder.scalar(value, style: YAML::ScalarStyle::LITERAL)
    end
    
    def self.from_yaml(
      ctx : YAML::ParseContext,
      node : YAML::Nodes::Node
    ) : String
      String.new(node.as(YAML::Nodes::Scalar).value)
    end
  end


  struct CommandResult
    include YAML::Serializable
    
    property command : String
    
    @[YAML::Field(converter: CMDD::YAMLBlockStringConverter)]
    property output : String
    
    property exit_code : Int32
    
    def initialize(@command, @output, @exit_code)
    end
  end

  module Config
    @@now : Time = Time.local
    
    def self.target_dir : String
      return File.expand_path(path) if path = ENV["CMDD_RUNS_DIR"]?
      home = ENV["HOME"]? || raise "HOME is not set"
      File.join(home, ".local", "state", "cmdd", "runs")
    end
    
    def self.timestamp : String
      date = @@now.to_s("%Y%m%d_%H%M%S")
      "#{date}.#{@@now.to_unix}.#{Process.pid}"
    end
    
    def self.create_run_dir : String
      FileUtils.mkdir_p(target_dir)
      base = timestamp
      suffix = 0
      loop do
        name = suffix == 0 ? base : "#{base}.#{suffix}"
        path = File.join(target_dir, name)
        begin
          Dir.mkdir(path)
          return path
        rescue ex : File::AlreadyExistsError
          suffix += 1
        end
      end
    end
    
    def self.output_yaml_path(run_dir : String) : String
      File.join(run_dir, "results.yaml")
    end
    
    def self.output_log_path(run_dir : String) : String
      File.join(run_dir, "visual_stream.log")
    end
  end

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