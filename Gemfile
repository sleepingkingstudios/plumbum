# frozen_string_literal: true

source 'https://rubygems.org'

gemspec

gem 'sleeping_king_studios-tasks', '~> 0.4', '>= 0.4.1'

group :development, :test do
  gem 'byebug', '>= 12.0', '< 14'

  gem 'cuprum-cli', '~> 0.2'

  gem 'rspec', '~> 3.13'
  gem 'rspec-sleeping_king_studios', '~> 2.8.0', '>= 2.8.6'

  gem 'rubocop',       '~> 1.92'
  gem 'rubocop-rspec', '~> 3.10'

  gem 'simplecov', '~> 0.22'
end

group :docs do
  gem 'bigdecimal'
  gem 'irb'
  gem 'readline'

  if RUBY_VERSION >= '4.1'
    gem 'eventmachine', git: 'https://github.com/eventmachine/eventmachine'
  end

  gem 'jekyll', '~> 4.4'
  gem 'jekyll-theme-dinky', '~> 0.2'

  # Use Kramdown to parse GFM-dialect Markdown.
  gem 'kramdown-parser-gfm', '~> 1.1'

  gem 'logger', '~> 1.7'

  gem 'sleeping_king_studios-docs', '~> 0.3'

  # Use Webrick as local content server.
  gem 'webrick', '~> 1.9'

  gem 'yard', '~> 0.9', require: false
end
