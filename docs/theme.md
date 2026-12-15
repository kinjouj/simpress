# Theme Variables

## layout.erb

Wraps index.erb and the entry templates. Receives the same variables as the wrapped template.

| variable | Description |
| -------- | ----------- |
| @content | Rendered template |

## index.erb

| variable   | Description   |
| ---------- | ------------- |
| @entries   | Array[Simpress::Entry] |
| @paginator | Simpress::Paginator |
| @key       | String optional |

## page.erb

| variable | Description  |
| -------- | -------------|
| @entry   | Simpress::Entry |

See [entry.md](./entry.md) for the properties available on `Simpress::Entry`

## SEE ALSO

- [theme_helper](../plugins/theme_helper/README.md)
