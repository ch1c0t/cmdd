FILES = Dir.glob(['spec/**/*', 'src.source/**/*'])
FILES.select! { |path| File.file?(path) }

describe 'specification and source file limits' do
  it 'keeps every file below 37 lines' do
    FILES.each do |path|
      expect(File.readlines(path).size).to be < 37, path
    end
  end

  it 'keeps every line below 76 characters' do
    FILES.each do |path|
      File.readlines(path).each_with_index do |line, index|
        expect(line.chomp.length).to be < 76,
          "#{path}:#{index + 1}"
      end
    end
  end
end
