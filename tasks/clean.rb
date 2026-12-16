# frozen_string_literal: true

require "simpress/config"

class SimpressCLI < Thor
  desc "clean", "Clean output directory"
  def clean
    FileUtils.rm_r(Dir.glob("#{Simpress::Config.output_dir}/*"))
  end
end
