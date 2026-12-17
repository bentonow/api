require "yaml"

spec = YAML.safe_load_file(File.expand_path("../bento-api.yaml", __dir__))
names = {}
spec.fetch("paths").each do |path, item|
  item.slice(*%w[get put post delete options head patch trace]).each do |method, operation|
    label = "#{method.upcase} #{path}"
    name = operation["operationId"]
    abort "#{label}: missing or invalid operationId" unless name.is_a?(String) && name.match?(/\A[a-z][a-zA-Z0-9]{0,63}\z/)
    abort "#{label} shares #{name} with #{names[name]}" if names.key?(name)
    abort "#{label}: missing responses" if operation.fetch("responses").empty?
    names[name] = label
  end
end
abort "No operations found" if names.empty?
puts "#{names.size} distinct operation IDs"
