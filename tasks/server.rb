# frozen_string_literal: true

require "webrick"
require "simpress/config"

class SimpressCLI < Thor
  class SpaFileHandler < WEBrick::HTTPServlet::FileHandler
    def service(req, res)
      super
    rescue WEBrick::HTTPStatus::NotFound
      page = File.join(@root, "index.html")
      raise unless File.file?(page)

      res.status = 404
      res["Content-Type"] = "text/html"
      res.body = File.read(page)
    end
  end

  desc "server", "Build and start server on public/"
  def server
    invoke :build
    httpd = WEBrick::HTTPServer.new(BindAddress: "127.0.0.1", Port: 4000, DocumentRoot: Simpress::Config.output_dir)
    httpd.mount("/", SpaFileHandler, Simpress::Config.output_dir, FancyIndexing: true)
    trap("INT") { httpd.shutdown }
    httpd.start
  end
end
