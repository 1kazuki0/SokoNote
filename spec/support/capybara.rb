require "socket"

# Chrome 158以降で、テスト後の後片付け（Capybara.reset_sessions!）が失敗する問題への対応
# capybara 3.40.0はテストごとに Storage.clearDataForOrigin を origin: "*"（全オリジン）で呼ぶが、
# Chrome 158から "*" が受け付けられなくなり「* is not a valid URL」エラーになる
# そのため、同じ後片付けをCookieの全削除（Network.clearBrowserCookies）に置き換える
# （元の処理はlocalStorageも消すが、本アプリはlocalStorage・sessionStorageを使っていないためCookieの削除で足りる）
# capybara側で修正されたら、このパッチは削除する
module ChromeResetStorageClearPatch
  private

  def execute_cdp(cmd, params = {})
    return super unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    super("Network.clearBrowserCookies")
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeResetStorageClearPatch)

# :remote_chrome ドライバーを登録する
Capybara.register_driver :remote_chrome do |app|
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument("--headless")
  options.add_argument("--no-sandbox")
  options.add_argument("--disable-dev-shm-usage")

  Capybara::Selenium::Driver.new(
    app,
    browser: :remote,
    url: "http://chrome:4444",
    options: options
  )
end

RSpec.configure do |config|
  config.before(:each, type: :system) do
    if ENV['CI']
      driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ]
    else
      driven_by :remote_chrome
      Capybara.server_host = "0.0.0.0"
      Capybara.app_host = "http://#{IPSocket.getaddress(Socket.gethostname)}"
    end
  end
end
