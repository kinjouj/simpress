# frozen_string_literal: true

require "simpress/parser/markdown/processor"

describe Simpress::Parser::Markdown::Processor do
  let(:markdown1) do
    <<~MD
      ## Hello

      ![alt](cover.png)

      some content

      ### Sub

      more content
    MD
  end

  let(:markdown2) do
    <<~MD
      ## World

      some content
    MD
  end

  describe ".render" do
    it "returns content, toc and cover" do
      result = described_class.render(markdown1)
      expect(result).to have_attributes(
        content: include("Hello"),
        cover: "cover.png",
        toc: [{ id: "section-1", text: "Hello", level: 2 }, { id: "section-2", text: "Sub", level: 3 }]
      )
    end

    it "doesn't keep previous state" do
      described_class.render(markdown1)

      result = described_class.render(markdown2)
      expect(result).to have_attributes(content: include("World"), cover: nil, toc: [{ id: "section-1", text: "World", level: 2 }])
    end
  end
end
