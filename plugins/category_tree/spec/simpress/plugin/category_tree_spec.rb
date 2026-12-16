# frozen_string_literal: true

require "simpress/plugin/category_tree"

describe Simpress::Plugin::CategoryTree do
  let(:ruby) do
    build(:term, name: "Ruby")
  end

  let(:rails) do
    build(:term, name: "Rails")
  end

  let(:jruby) do
    build(:term, name: "JRuby")
  end

  let(:life) do
    build(:term, name: "Life")
  end

  let(:tech) do
    build(:term, name: "Tech")
  end

  before do
    allow(File).to receive(:exist?).and_call_original
    allow(File).to receive(:exist?).with("category_indexes.json").and_return(false)
  end

  after do
    Simpress::Taxonomy.clear
  end

  describe ".run" do
    context "when mode is html" do
      before do
        allow(Simpress::Config).to receive(:mode).and_return("html")
        allow(Simpress::Taxonomy.fetch("categories")).to receive(:terms).and_return({ "ruby" => ruby })
        allow(File).to receive(:binread).with("theme/sidebar_categories.erb").and_return(
          +"<% @categories.each do |category| %><%= category.name %><% end %>"
        )
      end

      after do
        Simpress::Theme.clear
        Simpress::Context.clear
      end

      it "binds data to the context" do
        expect { described_class.run }.to change(Simpress::Context, :to_h).to({ sidebar_categories_content: "Ruby" })
      end
    end

    context "when mode is json" do
      before do
        allow(Simpress::Config).to receive(:mode).and_return("json")
        allow(Simpress::Writer).to receive(:write)
        allow(Simpress::Taxonomy.fetch("categories")).to receive(:terms).and_return({ "ruby" => ruby })
      end

      it "outputs categories.json" do
        described_class.run

        expect(Simpress::Writer).to have_received(:write) do |path, json|
          expect(path).to eq "categories.json"

          data = Simpress::JSON.load(json)
          expect(data.map {|category| category["key"] }).to eq ["ruby"]
          expect(data.first.keys).to match_array(Simpress::Taxonomy::Term::ALLOWED_JSON_KEYS.map(&:to_s))
        end
      end
    end

    context "when mode is unknown" do
      before do
        allow(Simpress::Config).to receive(:mode).and_return("unknown")
      end

      it "raises an error" do
        expect { described_class.run }.to raise_error("Unknown mode: unknown")
      end
    end

    context "when category_indexes.json exists" do
      before do
        allow(File).to receive(:exist?).and_return(true)
        allow(Simpress::Config).to receive(:mode).and_return("html")
        allow(Simpress::Theme).to receive(:render_partial).and_return("")
        allow(Simpress::Context).to receive(:update)
      end

      context "when a parent has children" do
        before do
          allow(Simpress::JSON).to receive(:load_file).and_return({ "ruby" => ["rails"] })
          allow(Simpress::Taxonomy.fetch("categories")).to receive(:terms).and_return({ "ruby" => ruby, "rails" => rails })
        end

        it "nests child categories under parents" do
          described_class.run

          expect(File).to have_received(:exist?).with("category_indexes.json")
          expect(Simpress::JSON).to have_received(:load_file).with("category_indexes.json")
          expect(Simpress::Theme).to have_received(:render_partial).with(
            "sidebar_categories",
            categories: match([have_attributes(key: "ruby", children: match([have_attributes(key: "rails")]))])
          )
        end
      end

      context "when keys don't exist" do
        before do
          allow(Simpress::JSON).to receive(:load_file).and_return({ "ruby" => ["missing"], "unknown" => ["ruby"] })
          allow(Simpress::Taxonomy.fetch("categories")).to receive(:terms).and_return({ "ruby" => ruby })
        end

        it "skips them" do
          described_class.run

          expect(Simpress::Theme).to have_received(:render_partial).with(
            "sidebar_categories",
            categories: match([have_attributes(key: "ruby", children: [])])
          )
        end
      end

      context "when orders key exists" do
        before do
          allow(Simpress::Taxonomy.fetch("categories")).to receive(:terms).and_return({ "life" => life, "tech" => tech })
          allow(Simpress::JSON).to receive(:load_file).and_return({ "orders" => ["tech", "life"] })
        end

        it "reorders the root categories" do
          described_class.run

          expect(Simpress::Theme).to have_received(:render_partial).with(
            "sidebar_categories",
            categories: match([have_attributes(key: "tech"), have_attributes(key: "life")])
          )
        end
      end

      context "when nesting and orders exist" do
        before do
          allow(Simpress::JSON).to receive(:load_file).and_return({ "ruby" => ["jruby", "rails"], "orders" => ["rails", "jruby"] })
          allow(Simpress::Taxonomy.fetch("categories")).to receive(:terms).and_return(
            {
              "ruby" => ruby,
              "rails" => rails,
              "jruby" => jruby,
              "life" => life
            }
          )
        end

        it "reorders nested children" do
          described_class.run

          expect(Simpress::Theme).to have_received(:render_partial).with(
            "sidebar_categories",
            categories: match(
              [
                have_attributes(key: "ruby", children: match([have_attributes(key: "rails"), have_attributes(key: "jruby")])),
                have_attributes(key: "life")
              ]
            )
          )
        end
      end
    end
  end
end
