# frozen_string_literal: true

require "axe-rspec"
require "capybara/cuprite"

# axe-core-api only speaks Selenium. Two bridges make it work with Cuprite:
#
# 1. legacy_mode: the default runPartial flow drives Selenium-specific APIs
#    (timeouts.page_load, window handles). Legacy mode runs axe.run in-page,
#    which is all Cuprite can do - and all we need (no cross-origin frames).
# 2. execute_async_script: Selenium's name for what Capybara drivers call
#    evaluate_async_script; both wrap the script in a function that receives
#    `arguments` with a completion callback last, so a rename suffices.
Axe::Configuration.instance.legacy_mode = true

Ferrum::Browser.class_eval do
  def execute_async_script(script, *args)
    evaluate(<<~JS, *args, timeout: 30)
      function(...args) {
        return new Promise((resolve) => {
          (function() { #{script} }).apply(this, [...args, resolve]);
        });
      }
    JS
  end
end
