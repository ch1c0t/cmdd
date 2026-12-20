module YAMLBlockStringConverter
  def self.to_yaml(value : String, builder : YAML::Nodes::Builder)
    builder.scalar(value, style: YAML::ScalarStyle::LITERAL)
  end

  def self.from_yaml(ctx : YAML::ParseContext, node : YAML::Nodes::Node) : String
    String.new(node.as(YAML::Nodes::Scalar).value)
  end
end
