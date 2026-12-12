# Chaim Baskin's website

Personal academic website of Chaim Baskin (Ben-Gurion University of the Negev, INSIGHT Lab,
Decart). A static site: content in YAML files, a small Python script that turns it into HTML,
and a GitHub Actions workflow that publishes it on GitHub Pages.

To update content (news, papers, CV), read **[AGENTS.md](AGENTS.md)**.

## Run it locally

```
pip install -r requirements.txt
python build.py --serve        # builds into dist/ and serves http://localhost:8000
```

`python build.py --check` validates the data without building.

## Publishing

The repository publishes itself with GitHub Pages: every push to `main` runs
`.github/workflows/deploy.yml`, which builds the site and deploys it. Two settings have to be
right, once, in the repository on GitHub:

- **Settings → Pages → Build and deployment → Source: GitHub Actions** (not "Deploy from a
  branch", which would publish this README instead of the site).
- The repository is public, or its owner is on a paid plan.

To publish by hand: the **Actions** tab → Build and deploy → Run workflow.

### Addresses

Nothing in `data/` spells out the address of this site or of the lab's site:

- **This site.** On GitHub the build asks GitHub Pages where the repository is served, so the
  address follows the repository when it moves to another owner or gets its own domain. `url` in
  `data/site.yml` is what a build on your own computer uses; keep it true and https.
- **The other site.** `sites` in `data/site.yml` gives its domain (`insight.bgu.ac.il`), and links go
  to `https://` that domain. Without `domain` the build falls back to the GitHub Pages address
  of its repository (`insight-bgu.github.io`) under the same owner as this one. In `data/`, links to it are
  written with the placeholder `{lab}`.

All links inside the site are relative, so it works at any address.

### Moving the repository to another owner

Move this repository and `insight-bgu.github.io` together (**Settings → General → Transfer**), keeping
their names. Then, in each: check that **Settings → Pages → Source** still says GitHub Actions,
and run the workflow once. Both sites come up at the new owner's address with every link right.
A repository named `<owner>.github.io` is served at `https://<owner>.github.io/`; any other at
`https://<owner>.github.io/<repository>/`.

### chaimbaskin.bgu.ac.il

This site is served at `https://chaimbaskin.bgu.ac.il`. Three things hold that up:

1. A DNS record at BGU IT: `chaimbaskin.bgu.ac.il` is a **CNAME** for `<owner>.github.io`, where `<owner>` is
   the organisation that owns this repository (no repository name in it).
2. **Settings → Pages → Custom domain** in this repository says `chaimbaskin.bgu.ac.il`, with **Enforce HTTPS**
   ticked (GitHub offers the tick once its certificate for the domain is ready, which can take
   up to an hour). From then on the github.io address forwards here. Only an owner or admin of
   the organisation sees these settings. To be safe, the owner can also verify the domain
   (the owner's **Settings → Pages → Add a domain**; it needs a TXT record from BGU IT), so
   that nobody else can claim the address.
3. In the repository `insight-bgu.github.io`, `data/site.yml` has `domain: chaimbaskin.bgu.ac.il` under `sites`, so its
   links come straight here. In this repository `url` is `https://chaimbaskin.bgu.ac.il`.

If the address ever has to change: update the DNS record and the custom domain first, then
`url` here and `domain` in the other repository, and push both.

The old addresses `/about-me/`, `/talks/`, `/teaching/` and `/contact-me/` redirect to the
matching part of the new site (see `redirects` in `data/site.yml`).

## Getting found

The site is built to be read by search engines and AI assistants (see "Search engines and AI
assistants" in AGENTS.md). These steps are outside the repository and need a person:

1. **Make the site public.** Nothing is indexed while GitHub Pages is off.
2. **Move the bgu.ac.il address here** (section above). The old site holds the search ranking
   today; the same address with the new pages keeps it. `robots.txt` and `llms.txt` are only
   read at the root of a domain, so they start to count once the site has its own address.
3. **Google Search Console** (search.google.com/search-console): add the site, paste the
   verification code under `verification:` in `data/site.yml`, then submit `sitemap.xml`.
   Do the same in **Bing Webmaster Tools**; Bing's index is also what several AI assistants search.
4. **Point the profiles at the new address**: Google Scholar (homepage field), ORCID, DBLP, OpenReview, GitHub, LinkedIn, X, and the university's faculty page.
   Links from these pages are how search engines learn that the site is the official one.
5. **Abstracts.** `python scripts/fetch_pub_images.py --abstracts`, run in the lab repository, adds
   the arXiv abstract to every paper that lacks one (62 papers have one as of December 2026). Run
   it again after adding papers, then copy `data/publications.yml` to the other repository.
6. Check a page with Google's Rich Results Test and the Schema Markup Validator after launch.
7. **Count visits.** Sign up at goatcounter.com (free for a site like this; no cookies, so no
   consent banner), choose a code such as `chaimbaskin`, and write it under `analytics:` in
   `data/site.yml`. The dashboard at `https://<code>.goatcounter.com` then shows pages, referring
   sites (including search engines and AI assistants) and which paper links people click.

## What is where

```
data/            content (YAML). The only place routine updates touch.
templates/       page layouts (Jinja2). base.html is the frame, pages/ mirrors the URLs.
assets/          stylesheet, script, fonts, images. Copied to the site as is.
scripts/         validate.py (data checks), localize_images.py (copy remote images in)
build.py         data + templates -> dist/
dist/            the generated site. Not committed.
```

## Design notes

- Same design system as the INSIGHT Lab site (shared `assets/css/site.css`, `build.py`,
  `templates/base.html` and `templates/_macros.html`), so the two read as a pair.
- Workplace badges use the logo files in `assets/img/logos/` (BGU, INSIGHT, Decart, Technion and
  Bosch are there). An organisation without a file shows a monogram.
- `assets/Chaim_Baskin_CV.pdf` is the public CV, typeset from `cv-pdf/Chaim_Baskin_CV.tex`
  (`sh cv-pdf/build.sh`). It is the public version: no home address, private phone or date
  of birth.
- The CV page has a print stylesheet: "Print or save as PDF" gives a clean document.
- Type is Bitter (headings) and Fira Sans (text), both under the SIL Open Font License and
  served from `assets/fonts/`.
- The page works without JavaScript; the script adds the publication search and filters.
