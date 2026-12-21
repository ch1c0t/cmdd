require_relative 'helper'

describe 'cmdd CLI' do
  it 'documents the command and report contract' do
    Dir.mktmpdir do |home|
      out, _err, status = cli('--help', home: home)
      expect(status.success?).to be true
      expect(out).to include('CMDD_RUN_DIR', 'results.yaml')
      expect(out).to include('only the absolute run-directory path')
    end
  end

  it 'prints its version' do
    Dir.mktmpdir do |home|
      out, _err, status = cli('--version', home: home)
      expect(status.success?).to be true
      expect(out.strip).to eq('0.1.0')
    end
  end
end
