# frozen_string_literal: true

require "simpress"

def create_filepath(path)
  File.expand_path(path, __dir__)
end

describe Simpress do
  before do
    Simpress::Taxonomy.clear
    allow(Simpress::Config).to receive(:taxonomies).and_return({ types: ["categories", "tags"] })
    allow(Simpress::Logger).to receive(:verbose)
    allow(Simpress::Logger).to receive(:debug)
    allow(Simpress::Config).to receive(:source_dir).and_return(create_filepath("source"))
    allow(Simpress::Config).to receive(:theme_dir).and_return(create_filepath("theme"))
    allow(Simpress::Config).to receive(:output_dir).and_return(create_filepath("public"))
    allow(Simpress::Config).to receive(:plugin_dir).and_return(create_filepath("plugins"))
    allow(Simpress::Config).to receive(:mode).and_return("html")
    allow(Simpress::Config).to receive(:plugins).and_return(["sample"])
    allow(Simpress::Config).to receive(:paginate).and_return(1)
  end

  after do
    Dir.glob(create_filepath("public/*")) {|file| FileUtils.rm_rf(file) }
    Simpress::Plugin.clear
    Simpress::Taxonomy.clear
    Simpress::Context.clear
  end

  it "generates entry pages, archives and plugin output" do
    described_class.build

    expect(Simpress::Logger).to have_received(:verbose).at_least(1).times
    expect(Simpress::Logger).to have_received(:debug).exactly(1).times
    expect(File).to exist(create_filepath("public/count.txt"))
    expect(File).to exist(create_filepath("public/test.html"))
    expect(File).to exist(create_filepath("public/test2.html"))
    expect(File).to exist(create_filepath("public/index.html"))
    expect(File).to exist(create_filepath("public/archives/page/index.html"))
    expect(File).to exist(create_filepath("public/archives/page/2.html"))
    expect(File).to exist(create_filepath("public/archives/2000/01/index.html"))
    expect(File).to exist(create_filepath("public/archives/2000/01/2.html"))
    expect(File).to exist(create_filepath("public/archives/categories/test/index.html"))
    expect(File).to exist(create_filepath("public/archives/categories/test/2.html"))
    expect(File).to exist(create_filepath("public/archives/tags/test/index.html"))
    expect(File.read(create_filepath("public/test.html"))).to match(%r{\A<html>test\s*</html>\s*\z})
    expect(File.read(create_filepath("public/test_page.html"))).to match(%r{\A<html>test page\s*</html>\s*\z})
    expect(File.read(create_filepath("public/index.html"))).to match(%r{\A<html>\s*test( page|2)?\s*</html>\s*\z})
  end
end
