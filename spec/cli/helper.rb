require 'open3'

def cli(*arguments, home: nil, environment: {})
  child_environment = environment.dup
  child_environment['HOME'] = home if home
  Open3.capture3(child_environment, './bin/cmdd', *arguments)
end
