require "../cmdd"

if ARGV.size != 1
  STDERR.puts "Usage: cmdd list_of_commands.yml"
  exit 1
end

commands_path = ARGV[0]
commands = begin
  Array(String).from_yaml(File.read(commands_path))
rescue ex
  STDERR.puts "cmdd: unable to load command list"
  STDERR.puts commands_path
  STDERR.puts ex.message
  exit 1
end

if commands.empty?
  STDERR.puts "cmdd: the command list must not be empty."
  exit 1
end

if commands.any? { |cmd| cmd.strip.empty? }
  STDERR.puts "cmdd: commands must not be empty strings."
  exit 1
end

exit CMDD::Runner.new(commands).run!
