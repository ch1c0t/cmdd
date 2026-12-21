require_relative 'helper'
require 'tmpdir'
require 'yaml'

def run_directory_from(stdout)
  prefix = 'Run directory: '
  line = stdout.lines.find { |candidate| candidate.start_with?(prefix) }
  raise 'cmdd did not print its run directory' unless line

  line.delete_prefix(prefix).strip
end

def command_fixture(name)
  File.expand_path("../fixtures/commands/#{name}", __dir__)
end

describe 'cmdd command runner' do
  it 'runs a YAML sequence in order and saves both reports in its run directory' do
    Dir.mktmpdir('cmdd-e2e-') do |home|
      input_path = command_fixture('success.yml')
      stdout, stderr, status = cli(input_path, home: home)

      expect(status.exitstatus).to eq(0), stderr
      expect(stdout).to include('first', 'second')

      output_root = File.join(home, '.local', 'state', 'cmdd', 'runs')
      run_dir = run_directory_from(stdout)
      expect(File.read(File.join(run_dir, 'sequence.txt'))).to eq("first\nsecond\n")
      expect(File.dirname(run_dir)).to eq(output_root)
      expect(stdout).to include("Run directory: #{run_dir}")
      expect(Dir.children(output_root)).to eq([File.basename(run_dir)])

      yaml_path = File.join(run_dir, 'results.yaml')
      log_path = File.join(run_dir, 'visual_stream.log')
      expect(File.file?(yaml_path)).to be true
      expect(File.file?(log_path)).to be true
      expect(Dir.children(run_dir).sort).to eq(%w[results.yaml sequence.txt visual_stream.log])

      results = YAML.safe_load_file(yaml_path)
      expect(results.map { |result| result.fetch('command') }).to eq(YAML.safe_load_file(input_path))
      expect(results.map { |result| result.fetch('exit_code') }).to eq([0, 0, 0, 0])
      expect(results.fetch(2).fetch('output')).to include('first', 'second')

      # Output uses literal block style; the chomping indicator reflects the
      # exact trailing-newline behavior of the PTY dependency version.
      yaml_text = File.read(yaml_path)
      expect(yaml_text).to match(/output: \|[-+]?\n/)

      log = File.read(log_path)
      expect(log).to include('[Running PTY]', 'first', 'second')
    end
  end

  it 'creates a distinct directory and prints its path for every run' do
    Dir.mktmpdir('cmdd-unique-runs-') do |home|
      input_path = command_fixture('success.yml')
      first_stdout, first_stderr, first_status = cli(input_path, home: home)
      second_stdout, second_stderr, second_status = cli(input_path, home: home)

      expect(first_status.exitstatus).to eq(0), first_stderr
      expect(second_status.exitstatus).to eq(0), second_stderr

      first_run_dir = run_directory_from(first_stdout)
      second_run_dir = run_directory_from(second_stdout)

      expect(first_run_dir).not_to eq(second_run_dir)
      expect(Dir.exist?(first_run_dir)).to be true
      expect(Dir.exist?(second_run_dir)).to be true
      expect(Dir.children(File.dirname(first_run_dir)).sort).to eq([
        File.basename(first_run_dir),
        File.basename(second_run_dir)
      ].sort)
      [first_run_dir, second_run_dir].each do |run_dir|
        expect(File.file?(File.join(run_dir, 'results.yaml'))).to be true
        expect(File.file?(File.join(run_dir, 'visual_stream.log'))).to be true
        expect(File.read(File.join(run_dir, 'sequence.txt'))).to eq("first\nsecond\n")
      end
    end
  end

  it 'stops at the first failed command, saves its result and returns its status' do
    Dir.mktmpdir('cmdd-failure-') do |home|
      input_path = command_fixture('failure.yml')
      stdout, stderr, status = cli(input_path, home: home)

      expect(status.exitstatus).to eq(7), stderr
      expect(stdout).to include('intentional failure')
      expect(stdout).not_to include('MUST_NOT_EXECUTE')

      run_dir = run_directory_from(stdout)
      expect(File.read(File.join(run_dir, 'events.txt'))).to eq("started\n")
      yaml_path = File.join(run_dir, 'results.yaml')
      log_path = File.join(run_dir, 'visual_stream.log')
      results = YAML.safe_load_file(yaml_path)

      expect(results.length).to eq(2)
      expect(results.map { |result| result.fetch('exit_code') }).to eq([0, 7])
      expect(results.fetch(1).fetch('output')).to include('intentional failure')
      expect(File.read(log_path)).to include('Execution halted inside PTY')
    end
  end

  it 'starts each command in an independent shell environment' do
    Dir.mktmpdir('cmdd-isolated-shells-') do |home|
      stdout, stderr, status = cli(command_fixture('isolated-shells.yml'), home: home)

      expect(status.exitstatus).to eq(0), stderr
      expect(stdout).to include('present')

      run_dir = run_directory_from(stdout)
      results = YAML.safe_load_file(File.join(run_dir, 'results.yaml'))
      expect(results.map { |result| result.fetch('exit_code') }).to eq([0, 0])
      expect(results.first.fetch('output')).to include(run_dir)
    end
  end

  it 'rejects invalid YAML command lists without creating reports or run directories' do
    Dir.mktmpdir('cmdd-invalid-') do |home|
      input_path = File.join(home, 'commands.yml')
      File.write(input_path, "not-a-command-sequence\n")

      _stdout, stderr, status = cli(input_path, home: home)

      expect(status.exitstatus).to eq(1)
      expect(stderr).to include('unable to load command list')
      output_root = File.join(home, '.local', 'state', 'cmdd', 'runs')
      expect(Dir.exist?(output_root)).to be false
    end
  end
end
