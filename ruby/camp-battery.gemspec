# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name = "camp-battery"
  spec.version = "1.0.0"
  spec.summary = "How many days a battery lasts at a campsite"
  spec.authors = ["Justas Arbatauskis"]
  spec.homepage = "https://aktyviam.lt/"
  spec.license = "MIT"
  spec.metadata = { "source_code_uri" => "https://github.com/ello-lithuania/camp-battery" }
  spec.required_ruby_version = ">= 2.7"
  spec.files = Dir.chdir(__dir__) { Dir["lib/**/*.rb", "README.md", "LICENSE"] }
end
