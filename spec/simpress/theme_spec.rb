# frozen_string_literal: true

require "simpress/theme"

describe Simpress::Theme do
  after do
    Simpress::Theme.clear # rubocop:disable RSpec/DescribedClass
  end

  let(:tilt_template) do
    instance_double(Tilt::ErubiTemplate)
  end

  describe ".render" do
    before do
      allow(Simpress::Context).to receive(:to_h).and_return({ site_title: "title", page_title: "Default" })
      allow(described_class.const_get(:Scope)).to receive(:new).and_call_original
      allow(Tilt::ErubiTemplate).to receive(:new).and_return(tilt_template)
      allow(tilt_template).to receive(:render).and_return("<html>My Blog</html>")
    end

    it "renders the template inside the layout" do
      result = described_class.render("page", { page_title: "Entry" })
      expect(result).to eq "<html>My Blog</html>"
      expect(Tilt::ErubiTemplate).to have_received(:new).with("theme/page.erb", escape: true, default_encoding: "UTF-8")
      expect(Tilt::ErubiTemplate).to have_received(:new).with("theme/layout.erb", escape: true, default_encoding: "UTF-8")
      expect(described_class.const_get(:Scope)).to have_received(:new).with({ site_title: "title", page_title: "Entry" })
      expect(described_class.const_get(:Scope)).to have_received(:new).with(
        { site_title: "title", page_title: "Entry", content: "<html>My Blog</html>" }
      )
    end
  end

  describe ".render_partial" do
    before do
      allow(Tilt::ErubiTemplate).to receive(:new).and_return(tilt_template)
      allow(tilt_template).to receive(:render).and_return("<div>partial</div>")
    end

    it "returns the render result" do
      result = described_class.render_partial("part", { item: "value" })
      expect(Tilt::ErubiTemplate).to have_received(:new).with("theme/part.erb", any_args)
      expect(result).to eq "<div>partial</div>"
    end
  end

  describe ".clear" do
    before do
      allow(Tilt::ErubiTemplate).to receive(:new).and_return(tilt_template)
      allow(tilt_template).to receive(:render).and_return("content")
    end

    it "resets the cache" do
      described_class.render("test", {})
      described_class.clear
      described_class.render("test", {})

      expect(Tilt::ErubiTemplate).to have_received(:new).exactly(4).times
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
