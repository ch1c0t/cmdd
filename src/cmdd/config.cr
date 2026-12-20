module CMDD
  module Config
    # Compute the run timestamp once so every artifact in this run shares one directory.
    @@now : Time = Time.local

    def self.target_dir : String
      home = ENV["HOME"]? || raise "HOME environment variable is not set"
      File.join(home, ".local", "state", "cmdd", "runs")
    end

    def self.timestamp : String
      calendar_str = @@now.to_s("%Y%m%d_%H%M%S")
      "#{calendar_str}.#{@@now.to_unix}.#{Process.pid}"
    end

    def self.create_run_dir : String
      FileUtils.mkdir_p(target_dir)

      base_name = timestamp
      suffix = 0

      loop do
        name = suffix == 0 ? base_name : "#{base_name}.#{suffix}"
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
end
