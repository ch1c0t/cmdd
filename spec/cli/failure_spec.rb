require_relative 'helper'

describe 'cmdd failure' do
  it 'stops and reports the first failed command' do
    Dir.mktmpdir('cmdd-failure-') do |home|
      out, _err, status = cli(fixture('failure.yml'), home: home)
      expect(status.exitstatus).to eq(1)
      _path, rows, log = reports(out, home)
      expect(rows.size).to eq(2)
      codes = rows.map { |row| row.fetch('exit_code') }
      expect(codes).to eq([0, 1])
      expect(rows[0].fetch('output')).to include('before failure')
      commands = rows.map { |row| row.fetch('command') }
      expect(commands).not_to include("echo 'must not run'")
      expect(log).to include('before failure')
    end
  end
end
