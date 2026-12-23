# frozen_string_literal: true

require "simpress/parser/markdown/renderer"

describe Simpress::Parser::Markdown::Renderer do
  let(:renderer) do
    described_class.new
  end

  describe "#initialize" do
    it "initializes empty" do
      expect(renderer).to have_attributes(primary_image: nil, toc: [])
    end

    context "when an extension is registered" do
      let(:extension) do
        Module.new do
          def table_cell(content, _alignment, _header)
            "<x>#{content}</x>"
          end
        end
      end

      before do
        Simpress::Parser::Markdown::Renderer::Extension.clear
        Simpress::Parser::Markdown::Renderer::Extension.register_extensions << extension
      end

      after do
        Simpress::Parser::Markdown::Renderer::Extension.clear
      end

      it "extends the renderer with the extension" do
        expect(renderer.table_cell("1", nil, false)).to eq "<x>1</x>"
      end
    end
  end

  describe "#preprocess" do
    let(:filter) do
      Class.new do
        extend Simpress::Parser::Markdown::Filter

        def self.preprocess(data)
          "#{data} + enhanced"
        end
      end
    end

    before do
      Simpress::Parser::Markdown::Filter.register_filters << filter
    end

    after do
      Simpress::Parser::Markdown::Filter.clear
    end

    it "returns the preprocessed result" do
      expect(renderer.preprocess("# Hello")).to eq "# Hello + enhanced"
    end
  end

  describe "#postprocess" do
    let(:filter) do
      Class.new do
        extend Simpress::Parser::Markdown::Filter

        def self.postprocess(data)
          "#{data} + processed"
        end
      end
    end

    before do
      Simpress::Parser::Markdown::Filter.register_filters << filter
    end

    after do
      Simpress::Parser::Markdown::Filter.clear
    end

    it "returns the postprocessed result" do
      expect(renderer.postprocess("<p>Hello</p>")).to eq "<p>Hello</p> + processed"
    end
  end

  describe "#header" do
    context "when level is 1" do
      it "returns h1 without adding to the toc" do
        result = renderer.header("Title", 1)
        expect(result).to eq "<h1>Title</h1>"
        expect(renderer.toc).to be_empty
      end
    end

    context "when level is 2" do
      it "returns the heading with an id" do
        result = renderer.header("SubTitle", 2)
        expect(result).to eq '<h2 id="section-1">SubTitle</h2>'
        expect(renderer.toc).to eq [{ id: "section-1", text: "SubTitle", level: 2 }]
      end
    end

    context "when headings of several levels are given" do
      it "lists them in order with their levels" do
        renderer.header("A", 2)
        renderer.header("B", 3)
        renderer.header("C", 4)
        renderer.header("D", 2)

        expect(renderer.toc).to eq [
          { id: "section-1", text: "A", level: 2 },
          { id: "section-2", text: "B", level: 3 },
          { id: "section-3", text: "C", level: 4 },
          { id: "section-4", text: "D", level: 2 }
        ]
      end
    end
  end

  describe "#image" do
    it "returns an img tag" do
      result = renderer.image("first.png", nil, nil)
      expect(result).to eq '<img src="first.png" alt="" title="" />'
      expect(renderer.primary_image).to eq "first.png"
    end

    context "when alt and title are given" do
      it "returns an img tag with them" do
        result = renderer.image("first.png", "caption", "owl")
        expect(result).to eq '<img src="first.png" alt="owl" title="caption" />'
      end
    end

    context "when an image is already rendered" do
      it "keeps the first primary_image" do
        renderer.image("first.png", nil, nil)

        expect { renderer.image("second.png", nil, nil) }.not_to change(renderer, :primary_image)
      end
    end
  end

  describe "#block_code" do
    it "returns an escaped code block" do
      result = renderer.block_code('puts "Hello" < & >', "ruby")
      expect(result).to include('class="language-ruby"', "puts &quot;Hello&quot; &lt; &amp; &gt;")
    end

    context "when lang is nil" do
      it "falls back to text" do
        result = renderer.block_code("code", nil)
        expect(result).to include('class="language-text"')
      end
    end
  end

  describe Simpress::Parser::Markdown::Renderer::Extension do
    after do
      described_class.clear
    end

    describe ".clear" do
      it "clears the extensions" do
        described_class.register_extensions << Module.new

        expect { described_class.clear }.to change { described_class.register_extensions.empty? }.from(false).to(true)
      end
    end
  end
end
