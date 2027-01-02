# AGENTS.md

Guidance for coding agents working in this repository.

## Overview

Personal Jekyll blog served by GitHub Pages at https://www.ericschwabe.com (custom domain set in `CNAME`). Merging to `master` triggers the GitHub Pages build and updates the live site. CI builds the site on each pull request; there is no test suite or linter. Cloudflare Pages (project `eschwabe-github-io`) publishes a preview of each branch; it does not serve the live site.

## Commands

```sh
bundle install                 # install gems from Gemfile.lock
bundle exec jekyll serve       # local preview at http://localhost:4000 (rebuilds on change)
bundle exec jekyll build       # build into _site/ (gitignored)
```

`_config.yml` changes are not picked up by `jekyll serve` auto-regeneration — restart the server.

## Architecture

- **Theme**: hand-written, no gem theme. `_layouts/default.html` is the page shell (`{% seo %}`, header/footer includes, an inline pre-paint script that applies the saved light/dark choice). `assets/css/style.scss` imports partials from `_sass/` (`_tokens` holds all colors/type/spacing as CSS custom properties, redefined for dark mode). Sass is the old Ruby Sass converter from Jekyll 3.10: use `@import`, no `@use`, no native CSS nesting, and avoid bare `min()`/`max()` (Sass functions).
- **Layouts**: `default` ← `home` / `post` / `page`. Posts get `layout: post` and `comments: true` from `defaults` in `_config.yml`.
- **Home page**: `_layouts/home.html` shows the name, a tagline (`intro` in `index.html`), GitHub and LinkedIn links, the first 3 projects and the 3 most recent posts. Projects come from `_data/projects.yml`; the first gets the large tile. A tile opens the running project if there is one, with `code` as a separate link to its repo.
- **Header**: section tabs and the theme button. The name also appears there, linking home, on every page except the home page, which shows it in large type and has no tab.
- **Links**: one rule in `_sass/_base.scss`: accent color, text color on hover, no underline. Tile titles and the site name are the reverse. Only the section tabs have an underline, set in `_sass/_layout.scss`.
- **Project graphics**: SVGs in `_includes/graphics/`, inlined so they can use the theme's custom properties from `_tokens`. Moving parts carry `art-` classes, animated on hover in `_sass/_components.scss`.
- **Post diagrams**: [D2](https://d2lang.com) files in `_diagrams/`, in the same style as the diagrams in the Acute Peril docs. After a change, run `_diagrams/draw.sh` and commit the light and dark SVGs it writes to `images/diagrams/`. Add one to a post with `_includes/diagram.html`.
- **About page**: `about.md`. `photo` in its front matter shows beside the text. Strip metadata from photos before committing them. Its `profile` front matter fills the ProfilePage structured data in `_includes/profile-schema.html`.
- **Fonts**: Geist, self-hosted in `assets/fonts/`.
- **Share image**: `assets/preview.png`, set for every page in `_config.yml` defaults. A page can set its own `image`.
- **Projects page**: `projects/index.html` lists every project. It shares `_includes/project-tile.html` with the home page.
- **Blog index**: `blog/index.html` lists all posts as tiles, grouped by year. No pagination.
- **Includes**: `header`, `footer`, `social-links` (icons are in `_includes/icons/`), `post-tile` (home page, blog index and the end of each post), `theme-toggle`, `giscus`.
- **Comments**: giscus (GitHub Discussions). Renders only when `giscus.repo_id` and `giscus.category_id` are set in `_config.yml`.
- **Feed**: `feed.xml` is a hand-written Liquid RSS template (not the jekyll-feed plugin). `jekyll-sitemap` generates `sitemap.xml` and `robots.txt`.
- **Posts**: `_posts/YYYY-MM-DD-slug.markdown` with front matter `title`, `description` (shown on tiles and in the blog index), `date` (with `-0800` offset), `categories`, `tags`. Images live in `images/` named with the post's date prefix.

## Dependencies

The `github-pages` umbrella gem was intentionally removed (it pinned a vulnerable rubyzip via jekyll-remote-theme). The Gemfile lists only what the site uses: Jekyll 3.10, jekyll-seo-tag, jekyll-sitemap, kramdown-parser-gfm, plus `base64`/`bigdecimal`/`webrick` for Ruby 3.4+. Don't re-add `github-pages`. Most commits are Dependabot bumps to `Gemfile.lock`.

## Changes

Changes to `master` go through a pull request. Files in the repository root are published unless they are listed under `exclude` in `_config.yml`, so add new non-site files there.
