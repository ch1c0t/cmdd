def progress(message : String) : Nil
  timestamp = Time.utc.to_s("%Y-%m-%dT%H:%M:%S.%6NZ")
  STDERR.puts "[cmdd] #{timestamp} INFO - #{message}"
  STDERR.flush
end

def progress_command(
  index : Int32,
  total : Int32,
  state : String,
  detail : String
) : Nil
  progress("[#{index + 1}/#{total}] #{state}: #{detail}")
end
