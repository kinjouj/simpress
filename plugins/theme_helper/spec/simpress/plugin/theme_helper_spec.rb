# frozen_string_literal: true

require "simpress/plugin/theme_helper"

describe Simpress::Plugin::ThemeHelper do
  let(:helper) do
    Class.new { include Simpress::Plugin::ThemeHelper }.new
  end

  describe "#render_partial" do
    before do
      allow(Simpress::Theme).to receive(:render_partial).and_return("<div>partial</div>")
    end

    it "returns the render result of the partial" do
      result = helper.render_partial("part", { item: "value" })
      expect(Simpress::Theme).to have_received(:render_partial).with("part", { item: "value" })
      expect(result).to eq "<div>partial</div>"
    end
  end

  describe "#encode_json" do
    it "returns a JSON string" do
      expect(helper.encode_json({ key: "value" })).to eq '{"key":"value"}'
    end

    it "escapes HTML characters" do
      expect(helper.encode_json({ html: "<script>" })).to eq '{"html":"\\u003cscript\\u003e"}'
    end
  end

  describe "#absolute_url" do
    before do
      allow(Simpress::Config).to receive(:host).and_return("https://example.com")
    end

    it "returns the absolute URL" do
      expect(helper.absolute_url("/images/cover.webp")).to eq "https://example.com/images/cover.webp"
    end

    context "when path is the root" do
      it "returns the host with a slash" do
        expect(helper.absolute_url("/")).to eq "https://example.com/"
      end
    end

    context "when path is from uri" do
      it "returns the .html URL" do
        expect(helper.absolute_url(helper.uri("/entry-1"))).to eq "https://example.com/entry-1.html"
      end
    end
  end

  describe "#uri" do
    it "returns the path with .html" do
      expect(helper.uri("/test").to_s).to eq "/test.html"
    end
  end
end
