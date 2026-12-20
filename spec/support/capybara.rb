require 'capybara/rspec'
require 'capybara/cuprite'

# Configure Capybara
Capybara.default_max_wait_time = 5

# Headless Chrome over the DevTools protocol (no Selenium or chromedriver)
Capybara.register_driver :cuprite do |app|
  Capybara::Cuprite::Driver.new(
    app,
    window_size: [1920, 1080],
    browser_options: { 'no-sandbox' => nil, 'disable-dev-shm-usage' => nil }
  )
end

# Use headless Chrome for JavaScript tests
Capybara.javascript_driver = :cuprite

# Configure server
Capybara.server = :puma, { Silent: true }
