# inline_alert_filter

Markdown preprocessor plugin. Converts a blockquote line with a `[!NOTE]` style marker into an HTML alert block

## Overview

Converts lines starting with `> [!TYPE] ` into a `<div class="inline-alert" data-type="type">` element. TYPE is one of NOTE, TIP, IMPORTANT, WARNING and CAUTION

## Syntax

```
> [!NOTE] alert content
```

It must be at the start of a line. At least one space is required after the marker. Spaces before and after the marker are ignored, however many there are. The text after the marker is the alert text, up to the end of the line. It isn't converted in the middle of a line

Only the marker line is converted. A following `>` line isn't part of the note and stays a plain blockquote

This isn't the GFM alert syntax, which puts `[!NOTE]` alone on its own line. On GitHub it is shown as a plain blockquote

The conversion runs on the Markdown source, so it also applies inside a fenced code block. Markdown inside the alert isn't rendered

## Output

```html
<div class="inline-alert" data-type="note">
  <i class="fa-solid fa-circle-exclamation"></i>
  <span>alert content</span>
</div>
```

| marker | data-type |
| ------ | --------- |
| NOTE | note |
| TIP | tip |
| IMPORTANT | important |
| WARNING | warning |
| CAUTION | caution |

Styles are in scss/_inline_alert_filter.scss. Each type sets its color with `--inline-alert-color`
