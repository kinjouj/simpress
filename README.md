# Simpress

a simple static blog generator

## Requirement

* Ruby >= 3.2
* MeCab (required by the `natto` gem for Japanese morphological analysis)

## Installation

```bash
git clone https://github.com/kinjouj/simpress.git blog
cd blog
bundle install
cp config.yaml.orig config.yaml
./simpress build
```

## JSON Mode

With `mode: json`, Simpress writes JSON files instead of HTML.
A React frontend demo is on the [react-frontend-demo](https://github.com/kinjouj/simpress/tree/react-frontend-demo) branch.

1. Entry: `/{permalink}.json` (keys: id, title, date, lastmod, permalink, taxonomies, cover, description, content, toc, prev, next)
2. Entry list: `/archives/page/{n}.json`
3. Category list: `/archives/categories/{key}/{n}.json`
4. Monthly list: `/archives/{yyyy}/{mm}/{n}.json`

Every list has the same shape.
The entries have the keys id, title, date, permalink, taxonomies, cover and description.

```json
{
  "total_pages": 2,
  "entries": []
}
```

## Configuration(config.yaml)

```yaml
default:
  mode: html
  logging: false
  host: https://example.com
  paginate: 10
  plugins:
    - recent_entries
```

## Markdown Format

```markdown
---
title: title
permalink: /test
date: 2000-01-01 00:00:00
cover: /images/test.jpg
description: optional
categories:
  - test
---


TEST BODY
```

## SEE ALSO

- [Simpress::Entry Object Specification](docs/entry.md)
- [Parameters](docs/parameters.md)
- [taxonomies.yaml](docs/taxonomies.md)
- [Theme Variables](docs/theme.md)
- [Plugin](docs/plugins.md)
