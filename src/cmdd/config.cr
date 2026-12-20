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
