require_relative 'helper'
require 'shellwords'
require 'tmpdir'
require 'yaml'

describe 'cmdd command runner' do
  it 'runs a YAML sequence in order and saves both reports' do
    Dir.mktmpdir('cmdd-e2e-') do |home|
      input_path = File.join(home, 'commands.yml')
      events_path = File.join(home, 'events.txt')
      escaped_events_path = Shellwords.escape(events_path)
      commands = [
        "printf 'first\\n' >> #{escaped_events_path}; printf 'FIRST_OUTPUT\\n'",
        "printf 'second\\n' >> #{escaped_events_path}; printf 'SECOND_OUTPUT\\n'"
      ]
      File.write(input_path, YAML.dump(commands))

      stdout, stderr, status = cli(input_path, home: home)

      expect(status.exitstatus).to eq(0), stderr
      expect(File.read(events_path)).to eq("first\nsecond\n")
      expect(stdout).to include('FIRST_OUTPUT', 'SECOND_OUTPUT')

      output_dir = File.join(home, '.local', 'state', 'cmdd', 'runs')
      yaml_paths = Dir.glob(File.join(output_dir, '*.yaml'))
      log_paths = Dir.glob(File.join(output_dir, '*.visual_stream.log'))

      expect(yaml_paths.length).to eq(1)
      expect(log_paths.length).to eq(1)

      results = YAML.safe_load_file(yaml_paths.fetch(0))
      expect(results.map { |result| result.fetch('command') }).to eq(commands)
      expect(results.map { |result| result.fetch('exit_code') }).to eq([0, 0])
      expect(results.fetch(0).fetch('output')).to include('FIRST_OUTPUT')
      expect(results.fetch(1).fetch('output')).to include('SECOND_OUTPUT')

      log = File.read(log_paths.fetch(0))
      expect(log).to include('[Running PTY]', 'FIRST_OUTPUT', 'SECOND_OUTPUT')
    end
  end

  it 'stops at the first failed command, saves its result and returns its status' do
    Dir.mktmpdir('cmdd-failure-') do |home|
      input_path = File.join(home, 'commands.yml')
      events_path = File.join(home, 'events.txt')
      escaped_events_path = Shellwords.escape(events_path)
      commands = [
        "printf 'first\\n' >> #{escaped_events_path}; printf 'BEFORE_FAILURE\\n'; exit 7",
        "printf 'second\\n' >> #{escaped_events_path}; printf 'MUST_NOT_RUN\\n'"
      ]
      File.write(input_path, YAML.dump(commands))

      stdout, stderr, status = cli(input_path, home: home)

      expect(status.exitstatus).to eq(7), stderr
      expect(File.read(events_path)).to eq("first\n")
      expect(stdout).to include('BEFORE_FAILURE')
      expect(stdout).not_to include('MUST_NOT_RUN')

      output_dir = File.join(home, '.local', 'state', 'cmdd', 'runs')
      yaml_path = Dir.glob(File.join(output_dir, '*.yaml')).fetch(0)
      log_path = Dir.glob(File.join(output_dir, '*.visual_stream.log')).fetch(0)
      results = YAML.safe_load_file(yaml_path)

      expect(results.length).to eq(1)
      expect(results.fetch(0).fetch('command')).to eq(commands.first)
      expect(results.fetch(0).fetch('exit_code')).to eq(7)
      expect(results.fetch(0).fetch('output')).to include('BEFORE_FAILURE')
      expect(File.read(log_path)).to include('Execution halted inside PTY')
    end
  end

  it 'rejects invalid YAML command lists without creating reports' do
    Dir.mktmpdir('cmdd-invalid-') do |home|
      input_path = File.join(home, 'commands.yml')
      File.write(input_path, "not-a-command-sequence\n")

      _stdout, stderr, status = cli(input_path, home: home)

      expect(status.exitstatus).to eq(1)
      expect(stderr).to include('unable to load command list')
      output_dir = File.join(home, '.local', 'state', 'cmdd', 'runs')
      expect(Dir.exist?(output_dir)).to be false
    end
  end
end
