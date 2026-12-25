# footer (developer guide)

How the extension works inside. For how to use it, see the README of the repository.

## Files

| File | Purpose |
|---|---|
| `footer.lua` | Entry point of the filter |
| `_modules/config.lua` | Reads `page: footer:` and sorts the rows and columns by number |
| `_modules/check.lua` | Lists all options and values, and warns about others |
| `_modules/html.lua` | Writes the HTML of the footer, its rows and the image behind it |
| `_modules/blocks.lua` | Writes the content of a column |
| `_modules/layout.lua` | Turns `widths` and `width` into CSS grid columns |
| `_modules/icons.lua` | Writes icons |
| `_modules/utils.lua` | Reads metadata, checks CSS values, resolves paths and other helpers |
| `_modules/dependencies.lua` | Adds the styles to the page. Holds the version of the extension |
| `footer.css` | Styles |

## From metadata to footer

1. The filter runs at `post-quarto`, after Quarto has replaced the shortcodes in the metadata.
2. `footer.lua` does nothing if the format isn't HTML, or is RevealJS.
3. `config.lua` reads the footer. The footer of a page replaces the one of the website, because Quarto does not combine them.
4. `html.lua` writes the footer, and it is added after the body of the page.
5. A small script moves it above the `page-footer` of Quarto, if there is one.

## Styles

- Options become CSS variables on the elements: `--ft-*` for the footer and `--ftr-*` for a row. Values for dark mode end with `-dark`.
- Without options, the colors come from Bootstrap variables such as `--bs-body-bg`. They are not taken from `--bs-tertiary-bg`, because it stays light in the dark themes of Quarto.
- Dark mode is the class `quarto-dark` on the body.

## Add an option

Read it in `html.lua` or `blocks.lua`, and add it to the list in `check.lua`. Without that, it gives a warning. Add it to the tables in `README.md` and `usage.qmd`, and to a test site.

## Release a new version

Set the version in `_extension.yml`, in `_modules/dependencies.lua` and in `changelog.md`. The version is part of the file paths, so that browsers don't use old styles.
