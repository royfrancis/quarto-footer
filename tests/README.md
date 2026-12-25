# Test sites

Each folder is a small Quarto project. `_extensions` in each folder is a link to `../../_extensions`, so the tests always use the current extension. `brand: false` turns off the kelp theme.

| Folder | Tests |
|---|---|
| `01-basic` | 1 to 6 columns with the same width |
| `02-widths` | Columns with custom widths |
| `03-links-socials` | Text links, two icon fonts, image links, badges, social icons and a logo |
| `04-rows` | Number, order and style of rows |
| `05-cover-image` | Image behind the footer |
| `06-border-theme` | Borders and colors in light and dark mode |
| `06b-theme-single` | Theme with a SCSS file and without dark mode |
| `07-page-overrides` | Other footers on single pages, together with the page-footer of Quarto |
| `08-newsletter` | Complete example with five columns and round social icons |
| `09-company` | Complete example with a badge and a last row in another color |
| `10-edge-cases` | Unusual content and settings |
| `11-custom-html` | HTML in all places |
| `12-shortcodes` | Shortcodes in all texts and links |
| `13-warnings` | Misspelled options and values that are not possible. The warnings are shown in the terminal when the site is built |
| `14-documents` | Documents that are not part of a website |

The expected result of each page is in `test.qmd`.

## Build

```bash
./build-site.sh                      # website and all tests, into docs/
tests/render-all.sh                  # only the tests, and show warnings and errors
tests/render-all.sh 09-company       # one test
```

**← Project site** in the navbar only works in the website that `build-site.sh` builds.

There should only be warnings in `10-edge-cases` and `13-warnings`.
