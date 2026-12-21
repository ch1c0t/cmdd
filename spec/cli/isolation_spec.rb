require_relative 'helper'

describe 'cmdd shell isolation' do
  it 'starts each command in a fresh shell' do
    Dir.mktmpdir('cmdd-isolation-') do |home|
      out, err, status = cli(fixture('isolated-shells.yml'), home: home)
      expect(status.exitstatus).to eq(0), err
      _path, rows, _log = reports(out, home)
      codes = rows.map { |row| row.fetch('exit_code') }
      expect(codes).to eq([0, 0])
      expect(rows.first.fetch('output')).to include('temporary')
    end
  end
end
