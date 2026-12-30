# frozen_string_literal: true

require "simpress/config"
require "simpress/logger"
require "simpress/plugin"
require "simpress/sass"
require "simpress/sitemap"

class SimpressCLI < Thor
  desc "build", "Build the site"
  def build
    invoke :clean
    result = Benchmark.realtime do
      copy_static
      Simpress::Logger.debug("MODE: #{Simpress::Config.mode}")
      Simpress::Sass.build_plugins
      Simpress.build { send("build_#{Simpress::Config.mode}") }
    end

    Simpress::Logger.debug("build time: #{result}")
  end

  private

  def copy_static
    ["static", *Simpress::Plugin.dirs("static")].each do |dir|
      FileUtils.cp_r("#{dir}/.", Simpress::Config.output_dir, preserve: true, verbose: false) if Dir.exist?(dir)
    end
  end

  def build_html
    Simpress::Sass.build
    build_sitemap
  end

  def build_sitemap
    output_dir = Simpress::Config.output_dir
    paths = Dir.glob("**/*.html", base: output_dir).reject {|f| f == "index.html" || f.start_with?("archives/") }
    files = paths.map {|f| [f, File.mtime(File.join(output_dir, f))] }.sort_by(&:last)
    Simpress::Sitemap.build(Simpress::Config.host) do
      url(file: "/", lastmod: Time.now.iso8601)
      files.each {|file, mtime| url(file: file, lastmod: mtime.iso8601) }
    end
  end

  def build_json
    # sh "npm run build"
  end
end
