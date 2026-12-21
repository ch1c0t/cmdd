require_relative 'helper'

describe 'cmdd input validation' do
  it 'rejects invalid YAML without creating a run directory' do
    Dir.mktmpdir do |home|
      input = File.join(home, 'commands.yml')
      File.write(input, "not-a-command-sequence\n")
      out, err, status = cli(input, home: home)
      expect(status.exitstatus).to eq(1)
      expect(out).to be_empty
      expect(err).to include('unable to load command list')
      root = File.join(home, '.local', 'state', 'cmdd', 'runs')
      expect(Dir.exist?(root)).to be false
    end
  end
end
