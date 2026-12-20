require 'open3'

def cli(*arguments, home: nil)
  env = home ? {"HOME" => home} : {}
  Open3.capture3(env, "./bin/cmdd", *arguments)
end
