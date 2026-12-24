require_relative 'helper'

describe 'cmdd shared reports' do
  it 'writes reports below CMDD_RUNS_DIR when configured' do
    Dir.mktmpdir('cmdd-shared-') do |home|
      root = File.join(home, 'shared', 'cmdd', 'runs')
      out, err, status = cli(
        fixture('success.yml'), home: home, runs_dir: root
      )
      expect(status.exitstatus).to eq(0), err
      path = out.chomp
      expect(File.dirname(path)).to eq(root)
      expect(File.file?(File.join(path, 'results.yaml'))).to be true
      expect(File.file?(File.join(path, 'visual_stream.log'))).to be true
    end
  end
end
