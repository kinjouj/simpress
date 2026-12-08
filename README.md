# Simpress

a simple static blog generator

## Requirement

* Ruby >= 3.2
* Node.js (optional, for the frontend)
* MeCab (required by the `natto` gem for Japanese morphological analysis)

## Installation

```bash
git clone https://github.com/kinjouj/simpress.git blog
cd blog
bundle install
npm install
cp config.yaml.orig config.yaml
./simpress build
```

> [!NOTE]
> In `mode: json` the frontend uses `BrowserRouter`, so the host must serve `/index.html` for paths that don't exist.
>
> 1. `./simpress server` does this automatically.
> 2. GitHub Pages: copy `index.html` to `404.html` when deploying.
> 3. nginx: `try_files $uri /index.html;`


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
