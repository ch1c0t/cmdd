require "file_utils"
require "process"
require "pty"
require "yaml"
require "./cmdd/*"

VERSION = "0.1.0"

case ARGV.size
when 1
  case ARGV[0]
  when "-v", "version", "--version"
    puts VERSION
    exit
  when "-h", "help", "--help"
    print_help
    exit
  end
end

if ARGV.size != 1
  STDERR.puts "Usage: cmdd list_of_commands.yml"
  exit 1
end

commands_path = ARGV[0]

commands = begin
  Array(String).from_yaml(File.read(commands_path))
rescue ex
  STDERR.puts "cmdd: unable to load command list '#{commands_path}': #{ex.message}"
  exit 1
end

if commands.empty?
  STDERR.puts "cmdd: the command list must not be empty."
  exit 1
end

if commands.any? { |command| command.strip.empty? }
  STDERR.puts "cmdd: commands must not be empty strings."
  exit 1
end

exit Runner.new(commands).run!
