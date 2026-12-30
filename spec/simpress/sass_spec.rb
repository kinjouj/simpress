# frozen_string_literal: true

require "simpress/sass"

describe Simpress::Sass do
  describe ".build_plugins" do
    before do
      allow(Simpress::Config).to receive_messages(plugin_dir: "plugins", plugins: ["test1", "test2"])
      allow(File).to receive(:exist?).and_return(false)
      allow(File).to receive(:exist?).with("plugins/test1/scss/_test1.scss").and_return(true)
      allow(File).to receive(:write)
    end

    it "outputs _plugins.scss with the existing SCSS files" do
      described_class.build_plugins

      expect(File).to have_received(:write).with("scss/_plugins.scss", match(%r{\A@forward "\.\./plugins/test1/scss/_test1\.scss";\n\z}))
    end
  end

  describe ".build" do
    before do
      allow(Simpress::Writer).to receive(:write)
    end

    context "when compilation succeeds" do
      before do
        allow(Sass).to receive(:compile).and_return(Sass::CompileResult.new("a {}", nil, []))
      end

      it "outputs css/style.css" do
        described_class.build

        expect(Sass).to have_received(:compile).with("scss/style.scss", any_args)
        expect(Simpress::Writer).to have_received(:write).with("css/style.css", "a {}")
      end
    end

    context "when compilation fails" do
      before do
        allow(Sass).to receive(:compile).and_raise(Sass::CompileError.new("broken", "Error: broken", nil, nil, []))
      end

      it "raises an error" do
        expect { described_class.build }.to raise_error(RuntimeError, /broken/)
      end
    end
  end
end
