# frozen_string_literal: true

require "tmpdir"
require "simpress/plugin"

describe Simpress::Plugin do
  before do
    allow(Simpress::Logger).to receive(:debug)
  end

  after do
    Simpress::Context.clear
    Simpress::Plugin.clear # rubocop:disable RSpec/DescribedClass
  end

  describe ".dir" do
    it "returns the path under the plugin directory" do
      expect(described_class.dir("test1", "scss")).to eq "plugins/test1/scss"
    end
  end

  describe ".dirs" do
    let(:plugin_dir) do
      Dir.mktmpdir
    end

    before do
      allow(Simpress::Config).to receive_messages(plugin_dir: plugin_dir, plugins: ["test1", "test2"])
      FileUtils.mkdir_p(File.join(plugin_dir, "test1", "static"))
    end

    after do
      FileUtils.remove_entry(plugin_dir)
    end

    it "returns only the existing directories of the enabled plugins" do
      expect(described_class.dirs("static")).to eq [File.join(plugin_dir, "test1", "static")]
    end
  end

  describe ".load" do
    let(:plugin_dir) do
      Dir.mktmpdir
    end

    let(:plugin_name) do
      "test1"
    end

    let(:source) do
      <<~RUBY
        module Simpress
          module Plugin
            class Test1 < Simpress::Plugin::Base
              def self.run(entries); end
            end
          end
        end
      RUBY
    end

    before do
      plugin_file = File.join(plugin_dir, plugin_name, "lib", "simpress", "plugin", "#{plugin_name}.rb")
      allow(Simpress::Config).to receive(:plugin_dir).and_return(plugin_dir)
      FileUtils.mkdir_p(File.dirname(plugin_file))
      File.write(plugin_file, source)
    end

    after do
      FileUtils.remove_entry(plugin_dir)
    end

    context "when plugin is in config" do
      before do
        allow(Simpress::Config).to receive(:plugins).and_return([plugin_name])
      end

      it "registers the plugin" do
        expect { described_class.load }.to change { described_class.registered_plugins.map(&:name) }.to(["Simpress::Plugin::Test1"])
      end

      context "when a Markdown filter" do
        let(:plugin_name) do
          "test2"
        end

        let(:source) do
          <<~RUBY
            module Simpress
              module Plugin
                class Test2 < Simpress::Parser::Markdown::Filter::Base; end
              end
            end
          RUBY
        end

        it "registers the Markdown filter" do
          expect {
            described_class.load
          }.to change {
            Simpress::Parser::Markdown::Filter.registered_filters.map(&:name)
          }.to(["Simpress::Plugin::Test2"])
        end
      end

      context "when plugin contains a filter" do
        let(:plugin_name) do
          "test3"
        end

        let(:source) do
          <<~RUBY
            module Simpress
              module Plugin
                class Test3 < Simpress::Plugin::Base
                  class Filter < Simpress::Parser::Markdown::Filter::Base; end
                end
              end
            end
          RUBY
        end

        it "registers plugin and filter" do
          expect {
            described_class.load
          }.to change {
            described_class.registered_plugins.map(&:name)
          }.to(["Simpress::Plugin::Test3"]).and change {
            Simpress::Parser::Markdown::Filter.registered_filters.map(&:name)
          }.to(["Simpress::Plugin::Test3::Filter"])
        end
      end

      context "when a theme helper" do
        let(:plugin_name) do
          "test4"
        end

        let(:source) do
          <<~RUBY
            module Simpress
              module Plugin
                module Test4
                  include Simpress::Theme::Helper
                end
              end
            end
          RUBY
        end

        before do
          allow(Simpress::Theme::Helper).to receive(:register_helper)
        end

        it "registers the theme helper" do
          described_class.load

          expect(Simpress::Theme::Helper).to have_received(:register_helper).with(have_attributes(name: "Simpress::Plugin::Test4"))
        end
      end

      context "when not a module" do
        let(:plugin_name) do
          "test5"
        end

        let(:source) do
          <<~RUBY
            module Simpress
              module Plugin
                Test5 = "value"
              end
            end
          RUBY
        end

        it "registers nothing" do
          expect {
            described_class.load
          }.not_to(
            change { [described_class.registered_plugins.to_a, Simpress::Parser::Markdown::Filter.registered_filters.to_a] }
          )
        end
      end

      context "when something else" do
        let(:plugin_name) do
          "test6"
        end

        let(:source) do
          <<~RUBY
            module Simpress
              module Plugin
                class Test6; end
              end
            end
          RUBY
        end

        it "registers nothing" do
          expect {
            described_class.load
          }.not_to(
            change { [described_class.registered_plugins.to_a, Simpress::Parser::Markdown::Filter.registered_filters.to_a] }
          )
        end
      end
    end

    context "when plugin isn't in config" do
      before do
        allow(Simpress::Config).to receive(:plugins).and_return([])
      end

      it "doesn't register the plugin" do
        expect { described_class.load }.not_to change(described_class.registered_plugins, :size)
      end
    end
  end

  describe ".clear" do
    it "also clears the Markdown filters" do
      filter_class = Class.new(Simpress::Parser::Markdown::Filter::Base)
      Simpress::Parser::Markdown::Filter.registered_filters << filter_class

      expect { described_class.clear }.to change { Simpress::Parser::Markdown::Filter.registered_filters.to_a }.from([filter_class]).to([])
    end
  end

  describe ".process" do
    context "when there is one plugin" do
      before do
        test_plugin = Class.new(Simpress::Plugin::Base)
        stub_const("Simpress::Plugin::Test", test_plugin)
        described_class.registered_plugins << test_plugin
        allow(Simpress::Plugin::Test).to receive(:run)
      end

      it "runs the plugin" do
        described_class.process([])

        expect(Simpress::Plugin::Test).to have_received(:run).with([])
      end
    end

    context "when there are multiple plugins" do
      it "runs in registration order" do
        calls = []
        plugin_classes = Array.new(10) do |i|
          Class.new(Simpress::Plugin::Base) do
            define_singleton_method(:run) {|_entries| calls << i }
          end
        end

        plugin_classes.each {|plugin| described_class.registered_plugins << plugin }
        described_class.process([])

        expect(calls).to eq((0...10).to_a)
      end
    end
  end

  describe Simpress::Plugin::Base do
    describe ".bind_context" do
      it "updates the context" do
        klass = Class.new(described_class)
        expect { klass.bind_context(plugin_key: "value") }.to change(Simpress::Context, :to_h).to({ plugin_key: "value" })
      end
    end

    describe ".run" do
      it "raises NotImplementedError" do
        klass = Class.new(described_class)
        expect { klass.run }.to raise_error(NotImplementedError)
      end
    end
  end
end
