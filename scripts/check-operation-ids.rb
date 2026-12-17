require "yaml"

spec = YAML.safe_load_file(File.expand_path("../bento-api.yaml", __dir__))
expected = File.readlines(File.join(__dir__, "expected-endpoints.txt"), chomp: true)

# Keep the published file self-contained for clients that load it offline.
def check_refs(value)
  case value
  when Hash
    if value.key?("$ref") && !value["$ref"].start_with?("#/")
      abort "Only local OpenAPI references are allowed"
    end
    value.each_value { |item| check_refs(item) }
  when Array
    value.each { |item| check_refs(item) }
  end
end

check_refs(spec)
names = {}
spec.fetch("paths").each do |path, item|
  item.slice(*%w[get put post delete options head patch trace]).each do |method, operation|
    label = "#{method.upcase} #{path}"
    name = operation["operationId"]
    abort "#{label}: missing or invalid operationId" unless name.is_a?(String) && name.match?(/\A[a-z][a-zA-Z0-9]{0,63}\z/)
    abort "#{label} shares #{name} with #{names[name]}" if names.key?(name)
    unless operation.fetch("responses").keys.any? { |code| code.match?(/\A2\d\d\z/) }
      abort "#{label}: missing success response"
    end
    names[name] = label
  end
end
abort "No operations found" if names.empty?
actual = names.values.sort
unless expected == actual
  warn "Missing from OpenAPI: #{(expected - actual).join(', ')}"
  warn "Missing from generated inventory: #{(actual - expected).join(', ')}"
  abort "Regenerate the sorted inventory from the Rails routes."
end
puts "#{names.size} distinct operation IDs match the Rails inventory"
