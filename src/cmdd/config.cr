module CMDD
  module Config
    @@now : Time = Time.local

    def self.target_dir : String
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
end
