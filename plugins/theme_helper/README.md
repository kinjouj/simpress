# theme_helper

Plugin that provides the helpers used in templates

## Overview

Defines the methods of `Simpress::Plugin::ThemeHelper` in lib/simpress/plugin/theme_helper.rb as helpers. They can be called directly from templates

| method | Description |
| ------ | ----------- |
| render_partial(template, data) | Renders another template with data bound as instance variables. Variables of the caller are not inherited, so pass everything the partial needs in data |
| encode_json(data) | Returns data as a JSON string that is safe to embed in HTML (escaped for XSS) |
| absolute_url(path) | Returns the absolute URL of path, which is host in config.yaml followed by path as is. Use uri(path) to get the .html URL of an entry |
| uri(path) | Returns path with the extension replaced by .html |
| flatten_toc(toc) | Flattens Entry toc into an array of Hash with id, text and depth (0 for headings, 1 for their children) |

## Usage

Add theme_helper to plugins in config.yaml

```yaml
plugins:
  - theme_helper
```

Add methods to lib/simpress/plugin/theme_helper.rb to define your own helpers

```ruby
module Simpress
  module Plugin
    module ThemeHelper
      include Simpress::Theme::Helper

      def format_date(date)
        date.strftime("%Y/%m/%d")
      end
    end
  end
end
```

Call it in a template like this

```erb
<%= format_date(entry.date) %>
```
