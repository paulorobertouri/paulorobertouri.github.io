# paulorobertouri.github.io

Personal portfolio and live browser tools host for Paulo R. Pereira Jr., Senior Full Stack Developer and AI Software Engineer.

## Local Preview & Validation

Open `index.html` directly in a browser, or run:

```bash
make serve   # Start local static server on http://localhost:8080
make check   # Validate site files, local asset links, sitemap, and published app bundles
```

## Published Browser Tools

- [`/curriculum-tools/`](https://paulorobertouri.github.io/curriculum-tools/): built and published from [paulorobertouri/curriculum-tools](https://github.com/paulorobertouri/curriculum-tools) via `make publish` or its `Deploy GitHub Pages` workflow.
- [`/ai-image-detector/`](https://paulorobertouri.github.io/ai-image-detector/): built and published from [paulorobertouri/ai-image-detector](https://github.com/paulorobertouri/ai-image-detector) via `make publish` or its `Deploy GitHub Pages` workflow.
- [`/blog/`](https://paulorobertouri.github.io/blog/): generated from the private `paulorobertouri/sqlfromhell` source repository and published by its Pages bundle workflow.

## GitHub Actions

- [`.github/workflows/ci.yml`](.github/workflows/ci.yml): validates site structure, published app entrypoints, HTML markup, and external links on pushes to `main` and pull requests.
- [`.github/workflows/deploy-pages.yml`](.github/workflows/deploy-pages.yml): publishes the static site via official GitHub Pages Actions (`actions/configure-pages`, `actions/upload-pages-artifact`, `actions/deploy-pages`).
- [`.github/dependabot.yml`](.github/dependabot.yml): weekly grouped GitHub Actions updates.

## Contents

- `index.html`: Main portfolio page
- `assets/`: Images, icons, and `profile.js`
- `curriculum-tools/`: Published Curriculum Tools SPA bundle
- `ai-image-detector/`: Published AI Image Detector SPA bundle
- `blog/`: Published four-language engineering publication (`en`, `pt-br`, `es`, `fr`) plus standalone reproducible Docker labs under `blog/labs/`
- `scripts/validate-site.mjs`: Local and CI static site validation script
- `AGENTS.md`: Site-specific workflow and publication rules
