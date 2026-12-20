require_relative 'helper'

describe 'cli' do
  it 'prints usage information for YAML command lists' do
    stdout, _stderr, status = cli '--help'

    expect(status.success?).to be true
    expect(stdout).to start_with 'cmdd is to execute sequences'
    expect(stdout).to include('list_of_commands.yml')
    expect(stdout).to include('~/.local/state/cmdd/runs/<run-id>/')
    expect(stdout).to include('visual_stream.log')
    expect(stdout).to include('results.yaml')
    expect(stdout).to include('unique run directory')
    expect(stdout).to include('prints its path to STDOUT')
  end

  it 'prints its version' do
    stdout, _stderr, status = cli '--version'

    expect(status.success?).to be true
    expect(stdout.strip).to eq('0.1.0')
  end

  it 'shows usage and fails when no command list is supplied' do
    _stdout, stderr, status = cli

    expect(status.exitstatus).to eq(1)
    expect(stderr).to include('Usage: cmdd list_of_commands.yml')
  end
end
