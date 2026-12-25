# quarto-footer [![deploy](https://github.com/royfrancis/quarto-footer/actions/workflows/main.yml/badge.svg)](https://github.com/royfrancis/quarto-footer/actions/workflows/main.yml)

A Quarto extension to add a footer with rows and columns to HTML documents and websites

![](preview.webp)

## Features

- Any number of rows and columns, with equal or custom widths
- Logo, brand, title, text, links, badges and social icons
- At the bottom of the window on short pages, and below the content on long ones
- Fewer columns side by side on narrow screens
- Follows the theme, and the light and dark switch
- Colors, borders and an image behind the footer
- Custom HTML and shortcodes anywhere in the footer
- One footer for a whole website, and other footers or none on single pages

## Install

- Requires Quarto >= 1.4.0
- In the root of the Quarto project, run in the terminal:

```bash
quarto add royfrancis/quarto-footer
```

## Usage

Add the filter and the footer to `_quarto.yml` for the whole website, or to the YAML of a page:

```yaml
filters:
  - footer

page:
  footer:
    row-1:
      widths: "2 1"
      column-1:
        brand: My Project
        text: A short description
        socials:
          - { icon: github, href: "https://github.com", label: GitHub }
      column-2:
        title: Links
        links:
          - { text: Docs, href: docs.qmd }
          - { text: Blog, href: blog.qmd }
    row-2:
      border-top: 1
      column-1:
        text: "© 2027 My Project"
```

To remove the footer from a page, set `page: footer: false` in its YAML.

For more examples, see the [documentation](https://royfrancis.github.io/quarto-footer/usage.html) and the [playground](https://royfrancis.github.io/quarto-footer/playground.html).

## Options

### Footer options

| Option | Type | Default | Description |
|---|---|---|---|
| `row-1`, `row-2`, ... | map | none | Rows, in the order of their numbers |
| `background` | color | from the theme | Background color |
| `color` | color | from the theme | Text color |
| `link-color` | color | same as the text | Link color |
| `border-top` | border | none | Line above the footer |
| `image` | path | none | Image behind the footer |
| `image-overlay` | color | none | Color over the image, such as `rgba(0,0,0,0.5)` |
| `image-position` | string | `center` | CSS `object-position` of the image |
| `image-fit` | string | `cover` | CSS `object-fit` of the image |
| `breakpoint` | string | `lg` | `sm`, `md`, `lg` or `xl`. Screen size from which all columns are side by side |
| `container` | string | `fixed` | `fixed` or `fluid` (full width) |
| `max-width` | length | `1140px` | Width of the content when `container` is `fixed` |
| `html-before`, `html-after` | HTML | none | Custom HTML above the first row and below the last row |

Colors and images can differ in light and dark mode: `{ light: "#ffffff", dark: "#111827" }`. A border is a width, or a map: `{ width: 3, color: teal, style: dashed }`.

### Row options

| Option | Type | Default | Description |
|---|---|---|---|
| `column-1`, `column-2`, ... | map | none | Columns, in the order of their numbers |
| `widths` | string | equal | One width for each column, such as `"2 1 1"` or `"300px 1 1"` |
| `background`, `color`, `link-color` | color | from the footer | Colors of this row |
| `border-top`, `border-bottom` | border | none | Lines above and below the row |
| `padding` | length | `2.5rem 0` | Space above and below the content |
| `gap` | length | `2rem` | Space between the columns |
| `align` | string | `left` | `left`, `center` or `right` |
| `valign` | string | `top` | `top`, `center`, `bottom` or `stretch` |
| `html-before`, `html-after` | HTML | none | Custom HTML above and below the columns |

### Column options

| Option | Type | Default | Description |
|---|---|---|---|
| `image` | path or map | none | Logo. The map can have `src`, `dark`, `alt`, `width` and `height` |
| `brand` | text | none | Name next to the logo |
| `image-href`, `brand-href` | link | none | Link of the logo and the name |
| `title` | text | none | Heading |
| `text` | text | none | Text |
| `links` | list | none | [Links](#links-badges-and-socials) |
| `links-layout` | string | `stacked` | `stacked` or `inline` (on one line) |
| `badges` | list | none | [Badges](#links-badges-and-socials) |
| `socials` | list | none | [Social icons](#links-badges-and-socials) |
| `socials-style` | string | `plain` | `plain`, `circle` or `square` |
| `width` | length | from `widths` | Width of this column |
| `align`, `valign` | string | from the row | Alignment of this column |
| `html` | HTML | none | Custom HTML between the text and the links |
| `html-before`, `html-after` | HTML | none | Custom HTML at the start and end of the column |

Texts can have markdown, such as `**bold**` and links.

### Links, badges and socials

| Option | Used in | Description |
|---|---|---|
| `text` | links, badges | Text |
| `href` | all | Link |
| `icon` | all | Name of a [Bootstrap icon](https://icons.getbootstrap.com/), or the classes of another icon font |
| `image` | links, socials | Image instead of an icon. A path, or a map as for the logo |
| `label` | socials | Text for screen readers and the tooltip |
| `badge` | links | Small label after the text, such as `New` |
| `dot` | badges | Color of a dot before the text |
| `html` | links, socials | Custom HTML in the item |
| `target` | all | `_blank` opens a new tab |

## Limitations

- The footer is only added to HTML documents, websites and dashboards, not to slides or PDF
- Icons come with the themes of Quarto. They are missing with `theme: none` and `minimal: true`
- Write `widths` as a string in `_quarto.yml`. Quarto removes repeated items from lists there, so `[2, 1, 1]` becomes `[2, 1]`
- For the same reason, two identical links in a list are shown once
- In a dashboard, set `scrolling: true` when the rows have fixed heights that are taller than the window. Otherwise the rows can continue behind the footer

## Development

Run `./build-site.sh` to build the website and all [test sites](tests/README.md) into `docs/`.

## Acknowledgements

- [Quarto](https://quarto.org/)
- [Bootstrap Icons](https://icons.getbootstrap.com/)

---

2027 • Roy Francis
