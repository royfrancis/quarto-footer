---
title: Versions
format: html
toc: true
---

## v1.2.0

- 23-Dec-2026
- Warnings for misspelled options and for values that are not possible
- The `badge` of a link uses the text color, so that it is easier to read
- All classes start with `quarto-footer`. The class to align custom HTML with the rows is `quarto-footer-container`
- The footer is at the bottom of the window on short pages, in websites and in single documents
- Added a playground
- Fix: colors such as `var(--bs-primary)` were ignored, and `--` in links was changed to a dash
- Shortcodes now work anywhere in the footer definition (`{{{< var >}}}`, `{{{< meta >}}}`, project and extension shortcodes), in `_quarto.yml` and in page front matter. The filter now runs at the `post-quarto` stage, after Quarto resolves shortcodes
- Fix: the default footer background is derived from `--bs-body-bg` and `--bs-body-color` instead of `--bs-tertiary-bg`. Quarto's dark stylesheets keep `--bs-tertiary-bg` light, which gave a light footer with light text in dark mode

## v1.1.0

- Custom HTML anywhere: `html-before` and `html-after` on the footer, on a row and on a column
- New `html` content block on a column (between text and links)
- `html` on link items and social items (custom content or icon)
- HTML can be read from a file with `html: { file: snippet.html }`
- A footer can consist of custom HTML only (no rows)
- New helper class `ext-footer-container` for custom HTML that should align with the rows

## v1.0.0

- Initial release
- Multi-row, multi-column responsive footer for HTML formats and websites
- Any number of rows (`row-1`, `row-2`, ...) and columns (`column-1`, `column-2`, ...), optional and ordered numerically
- Equal column split by default, with `widths` per row and `width` per column (`fr` numbers, `%`, `px`, `auto`)
- Collapses to 2 columns and then 1 column on narrow screens (configurable `breakpoint`)
- Column content: logo image, brand text, title, markdown text, links, badges and socials
- Link items support text, Bootstrap Icons, FontAwesome class passthrough, images and pill badges
- Background cover image for the whole footer with overlay, position and fit, including light/dark variants
- Top border with adjustable width and color (default: none), also per row (top and bottom)
- Works with Quarto themes and light/dark mode through Bootstrap CSS variables; `{light, dark}` values for colors and images
- Configured with `page: footer:` in `_quarto.yml` or page front matter; `page: footer: false` disables it per page
- Native `website.page-footer` is kept and rendered below the footer
- Modular Lua code (`_modules/`), unsafe CSS values are rejected with a warning
