# Theme Variables

## home.erb

| variable | Description |
| -------- | ----------- |
| @entries | Array[Simpress::Entry] latest entries up to paginate |
| @paginator | Simpress::Paginator optional |

## layout.erb

Wraps index.erb and the entry templates. Receives the same variables as the wrapped template.

| variable | Description |
| -------- | ----------- |
| @content | Rendered template. Output with <%== |
| @key     | String optional. Page name (entry title, month or term name) |

## index.erb

| variable   | Description   |
| ---------- | ------------- |
| @entries   | Array[Simpress::Entry] |
| @paginator | Simpress::Paginator |

## page.erb

| variable | Description  |
| -------- | -------------|
| @entry   | Simpress::Entry |

See [entry.md](./entry.md) for the properties available on `Simpress::Entry`

## SEE ALSO

- [theme_helper](../plugins/theme_helper/README.md)
