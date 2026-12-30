# ericschwabe.com

Source for [www.ericschwabe.com](https://www.ericschwabe.com), a personal site and blog. It is built with [Jekyll](https://jekyllrb.com/) 3.10 and a hand-written theme, and hosted on GitHub Pages.

## Run locally

Requires Ruby and [Bundler](https://bundler.io/).

```sh
bundle install
bundle exec jekyll serve    # http://localhost:4000, rebuilds on change
bundle exec jekyll build    # writes the site to _site/
```

Restart `jekyll serve` after changing `_config.yml`.

## Layout

| Path | Contents |
| --- | --- |
| `_posts/` | Blog posts |
| `_data/projects.yml` | Projects, for the home and Projects pages |
| `_includes/graphics/` | Project graphics (SVG) |
| `_layouts/`, `_includes/` | Page templates |
| `_sass/`, `assets/` | Styles and fonts; colors, type and spacing are in `_sass/_tokens.scss` |
| `images/` | Post images |

To add a post, create `_posts/YYYY-MM-DD-slug.markdown` with `title`, `description`, `date`, `categories` and `tags` in the front matter.

## Deployment

Merging to `master` publishes the site through GitHub Pages. Pull requests are checked with a full site build.

Cloudflare Pages builds a preview of each branch pushed to this repository. The link is in the pull request's checks, and it updates with every push. Previews never change the live site. A copy of `master` is at [eschwabe-github-io.pages.dev](https://eschwabe-github-io.pages.dev). Links to `/graphics-webgl/` don't work in previews, because those pages come from another repository.

## License

The code and theme are available under the [MIT License](LICENSE). Posts and images are not covered by it.
