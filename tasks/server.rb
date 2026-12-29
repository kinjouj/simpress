# frozen_string_literal: true

require "webrick"
require "simpress/config"

class SimpressCLI < Thor
  class FallbackFileHandler < WEBrick::HTTPServlet::FileHandler
    def service(req, res)
      res["Cache-Control"] = "no-store"
      super
    rescue WEBrick::HTTPStatus::NotFound
      page = File.join(@root, "404.html")
      raise unless File.file?(page)

      res.status = 404
      res["Content-Type"] = "text/html"
      res.body = File.read(page)
    end
  end

  desc "server", "Build and start server"
  def server
    invoke :build
    httpd = WEBrick::HTTPServer.new(BindAddress: "127.0.0.1", Port: 4000)
    httpd.mount("/", FallbackFileHandler, Simpress::Config.output_dir, FancyIndexing: true)
    trap("INT") { httpd.shutdown }
    httpd.start
  end
end
