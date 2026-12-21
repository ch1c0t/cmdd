require_relative 'helper'

describe 'cmdd run directories' do
  it 'prints a distinct report directory for every run' do
    Dir.mktmpdir('cmdd-runs-') do |home|
      outputs = 2.times.map do
        out, err, status = cli(fixture('success.yml'), home: home)
        expect(status.exitstatus).to eq(0), err
        out
      end
      runs = outputs.map { |out| reports(out, home) }
      paths = runs.map(&:first)
      expect(paths.uniq.size).to eq(2)
      names = paths.map { |path| File.basename(path) }.sort
      expect(Dir.children(File.dirname(paths.first)).sort).to eq(names)
      runs.each { |_path, rows, _log| expect(rows.size).to eq(4) }
    end
  end
end
