require_relative 'helper'

describe 'cmdd success' do
  it 'records commands and output in both reports' do
    Dir.mktmpdir('cmdd-success-') do |home|
      out, err, status = cli(fixture('success.yml'), home: home)
      expect(status.exitstatus).to eq(0), err
      _path, rows, log = reports(out, home)
      commands = YAML.safe_load_file(fixture('success.yml'))
      expect(rows.map { |row| row.fetch('command') }).to eq(commands)
      codes = rows.map { |row| row.fetch('exit_code') }
      expect(codes).to eq([0, 0, 0, 0])
      expect(rows[0].fetch('output')).to include('src.source')
      expect(rows[2].fetch('output')).to include('Success')
      expect(log).to include('[1] ls --color=always -la', 'Success')
    end
  end
end
