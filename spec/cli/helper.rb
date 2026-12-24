require 'open3'
require 'tmpdir'
require 'yaml'

def cli(*args, home:, runs_dir: nil)
  env = {'HOME' => home}
  env['CMDD_RUNS_DIR'] = runs_dir if runs_dir
  Open3.capture3(env, './bin/cmdd', *args)
end

def fixture(name)
  File.expand_path("../fixtures/commands/#{name}", __dir__)
end

def reports(stdout, home)
  path = stdout.chomp
  expect(stdout).to eq("#{path}\n")
  root = File.join(home, '.local', 'state', 'cmdd', 'runs')
  expect(File.dirname(path)).to eq(root)
  files = Dir.children(path).sort
  expect(files).to eq(%w[results.yaml visual_stream.log])
  rows = YAML.safe_load_file(File.join(path, 'results.yaml'))
  log = File.read(File.join(path, 'visual_stream.log'))
  [path, rows, log]
end
