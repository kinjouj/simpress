# frozen_string_literal: true

require "simpress/theme"

describe Simpress::Theme do
  after do
    Simpress::Theme.clear # rubocop:disable RSpec/DescribedClass
  end

  describe ".render" do
    before do
      allow(Simpress::Context).to receive(:to_h).and_return({ site_title: "Site", page_title: "Default" })
      allow(File).to receive(:binread).with("theme/page.erb").and_return(+"<p><%= @page_title %></p>")
      allow(File).to receive(:binread).with("theme/layout.erb").and_return(
        +"<html><title><%= @site_title %></title><main><%== @content %></main></html>"
      )
    end

    it "returns the template rendered inside the layout" do
      result = described_class.render("page", { page_title: "Entry" })
      expect(result).to eq "<html><title>Site</title><main><p>Entry</p></main></html>"
    end
  end

  describe ".render_partial" do
    before do
      allow(Simpress::Context).to receive(:to_h).and_return({ site_title: "Site" })
      allow(File).to receive(:binread).with("theme/part.erb").and_return(+"<%= @item %>:<%= @site_title.inspect %>")
    end

    it "returns the partial rendered with only the given data" do
      expect(described_class.render_partial("part", { item: "value" })).to eq "value:nil"
    end
  end

  describe ".clear" do
    before do
      allow(File).to receive(:binread).with("theme/part.erb").and_return(+"first", +"second")
    end

    it "reloads the template files" do
      described_class.render_partial("part", {})

      expect { described_class.clear }.to change { described_class.render_partial("part", {}) }.from("first").to("second")
    end
  end

  describe Simpress::Theme::Helper do
    describe ".included" do
      context "when included in a module" do
        it "makes the module methods available in templates" do
          Module.new do
            def test_helper
              "test_helper"
            end

            include Simpress::Theme::Helper
          end

          expect(Simpress::Theme.const_get(:Scope).new.test_helper).to eq "test_helper"
        end
      end
    end
  end
end
