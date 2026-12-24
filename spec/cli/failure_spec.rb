require_relative 'helper'

describe 'cmdd failure' do
  it 'logs and reports the first failed command' do
    Dir.mktmpdir('cmdd-failure-') do |home|
      out, err, status = cli(fixture('failure.yml'), home: home)
      expect(status.exitstatus).to eq(1)
      expect(err).to include('FAILED', 'exit 1')
      _path, rows, log = reports(out, home)
      expect(rows.size).to eq(2)
      expect(rows.map { |row| row.fetch('exit_code') }).to eq([0, 1])
      expect(log).to include('before failure')
      expect(rows.map { |row| row.fetch('command') })
        .not_to include("echo 'must not run'")
    end
  end
end
