# Updating Chaim Baskin's website

This file is for anyone who updates the site, human or AI agent. Everything a routine update
needs is here.

## The five rules

1. **Content lives in `data/*.yml`.** Edit those files. Never edit `dist/` (it is generated)
   and do not put content into `templates/`.
2. **Build after every change:** `python build.py`. It checks the data first and refuses to
   build if something is wrong, naming the file and entry. Fix what it reports.
3. **Look at the result:** `python build.py --serve`, then open http://localhost:8000.
4. **Publish by pushing to `main`.** GitHub Actions rebuilds and deploys in about a minute.
5. **Only write what a source supports.** Take titles, authors, venues, dates and links from
   the paper page, the CV or the announcement. If you do not know the month, give the year.
   Never guess a link. The bio is written in the first person: keep it factual and in his voice.

## Where things are

| To change | Edit |
| --- | --- |
| Photo, current roles, profile links, bio, research interests, Students text | `data/profile.yml` |
| News | `data/news.yml` |
| Publications | `data/publications.yml` |
| CV: positions, education, awards, service, teaching, talks, grants, patents | `data/cv.yml` |
| Invited talks (the Talks page and the CV) | `talks` in `data/cv.yml` |
| The CV as a PDF | `cv-pdf/Chaim_Baskin_CV.tex`, then `assets/Chaim_Baskin_CV.pdf` |
| Organisations shown as workplace badges | `data/orgs.yml` |
| Menu, lab links, contact, footer, old-address redirects | `data/site.yml` |
| Logos for the badges | `assets/img/logos/` |
| An organisation's own mark on a link button | `assets/img/icons/<icon>.svg` (see `SOURCES.md` there) |
| Layout and wording of a page | `templates/pages/`: `index.html` (home), `publications/`, `news/`, `talks/`, `cv/` |
| Colours, type, spacing | `assets/css/site.css` (variables at the top; see "Dark theme" below) |
| Hours of the dark theme | `data/site.yml` (`night`) |

The site has a page per menu item, like the lab's site:

| Menu | Page | Shows |
| --- | --- | --- |
| About | home (`/`) | profile, About, the five latest news items, Selected work, Recognition, Students, CV button, Contact |
| News | `news/` | every news item, by year |
| Publications | `publications/` | every publication, with search and filters |
| Talks | `talks/` | invited talks, by year |
| Students | home, `#students` | a short text and links to the lab's People page |
| CV | `cv/` | the full CV |

Keep the home page short. A list that grows (publications, news, talks) belongs on its own page,
with at most a short extract and a link on the home page. Old links that end in `#publications`
or `#talks` are sent on to the new pages (`data-moved` in `templates/pages/index.html`).

- **Profile** (the top): `themes` (the line above the name), `roles`, `lead` (the research statement
  beside the photo; `**bold**` marks what a reader should catch at a glance), `links` and `photo`,
  all in `data/profile.yml`. The photo is `assets/img/chaim-baskin.jpg`: a portrait, 4:5, about
  900 px wide, head in the upper third.
- **Selected work** shows every publication marked `featured: true` in `data/publications.yml`,
  newest first, as picture cards. The lab's home page shows the same papers under "Recent work",
  because both sites read the same file: keep `data/publications.yml` identical in the two
  repositories. To feature a paper, set `featured: true` on it (and make sure it has an `image`);
  nine cards fill three rows. `selected: true` is separate: it drives the "Selected" filter.
- **Recognition** is `awards` in `data/cv.yml`.
Invited talks come from `talks` in `data/cv.yml`, grouped by year. The CV section of the home page
is just a button to the CV page (`/cv/`), which shows everything in `data/cv.yml`. Students are not
listed here: the Students section links to the People page of the INSIGHT Lab website, which is
where students and alumni are kept (`people_url` in `data/site.yml`).

## Recipes

### Add a news item
Add it at the **top** of `data/news.yml`. The file is shown in file order, newest first.
The home page shows the first five under "Latest news"; the News page shows them all.

```yaml
- date: "2027-01"          # 2027, "2027-01" or 2027-01-23
  text: >-
    [Paper title](https://arxiv.org/abs/XXXX.XXXXX) was accepted to ICLR 2027.
```

### Add a publication
Add an entry to `data/publications.yml`, at the top of its year.

```yaml
- id: short-unique-name            # lowercase, hyphens
  title: "Full Title of the Paper"
  authors: [A. Student, B. Coauthor, C. Baskin]   # paper order; "C. Baskin" is shown in bold
  venue: ICLR 2027
  year: 2027
  type: conference                 # conference | journal | workshop | preprint | thesis | patent
  areas: [foundation-models]       # used by the lab site; [] if none fits
  links: {arxiv: "https://arxiv.org/abs/XXXX.XXXXX", code: "https://github.com/..."}
  note: Oral                       # optional honour: Oral, Spotlight, Best Paper Award
  selected: true                   # optional: include in the "Selected" view
```

Link types: `paper`, `arxiv`, `pdf`, `openreview`, `project`, `code`, `data`, `model`,
`video`, `slides`, `poster`.

**This file is shared with the INSIGHT Lab site.** Edit it in one repository and copy it to the
other unchanged. (`featured: true` and `areas` are used there.)

### Publication links and pictures
Every publication should have its `arxiv` link, a `code` link and a `project` link when they
exist, and a picture (`image`, shown beside the entry). One command gathers the material:

```
python3 scripts/fetch_pub_images.py --figures        # add --only <id>,<id> for a few papers
```

It installs what it needs on its first run (into `.venv-pubs/`, not committed), takes about ten
minutes for the whole list, can be stopped and restarted, and never replaces a link or picture
that is already set. It does two things:

- **Links.** It looks the title up on arXiv, then looks for a GitHub repository and a project
  page in the arXiv record, on the first page of the paper (as a link or as plain text), behind
  the code button of the project page, and in the repository's website field.
- **Figures.** It saves every figure of the main paper (not the appendix) in
  `pub-figures/<id>/`, with the captions in `figures.json`. When fewer than two figures are
  recognised it saves the pages themselves, so that a figure can be cut out by hand.

At the end it offers to publish: the link changes go to the current branch, the figures to a
side branch called `pub-figures` (they are many and most are not used, so they stay off `main`).

Then choose one picture per paper: the figure that shows the idea of the paper (a method
overview or a teaser) rather than a plot or a table, readable when small, wider than tall.
Save it as `assets/img/pubs/<id>.jpg` (at most 760 px wide) and set
`image: assets/img/pubs/<id>.jpg`. Copy `data/publications.yml` and `assets/img/pubs/` to the
other site's repository afterwards.

Without `--figures` the script picks a picture by itself for entries that have none (the
project page's preview image, otherwise the paper's first figure). That is only a stopgap.

### A preprint is accepted
Edit the existing entry (`venue`, `year`, `type`, `note`); keep its `id`. Then add a news item.

### A new position, award, talk, grant or course
Add a grant only when Prof. Baskin asks for it. Do not copy grants over from another document.

Add a line to the matching list in `data/cv.yml`, newest first. If the position is a current role, add it to
`roles` in `data/profile.yml` as well, and mention it in the bio if it matters.

A position can say what the role involved: add `details`, a short list of plain statements,
and it is shown under the position on the CV page (see the Decart entry in `data/cv.yml`).
A role that has ended leaves `roles` in `data/profile.yml`, the first paragraph of the bio and
`works_for` in `data/site.yml`, and stays in `data/cv.yml` with its end date.

A talk can carry links, all optional:

```yaml
  - {years: "2027", title: "Talk title", where: "Keynote, Some Workshop at CVPR", url: "https://event-page", slides: "https://...", video: "https://..."}
```

Anything added here also belongs in the PDF (next recipe but one).

### A new workplace
Add the organisation to `data/orgs.yml` (`id`, `name`, `short` for the monogram, `url`), then
use the `id` as `org:` in `data/cv.yml` or `data/profile.yml`.

### Workplace logos
A badge shows the file `assets/img/logos/<id>.svg` (or `.png`, `.webp`, `.jpg`), where `<id>` is
the id in `data/orgs.yml`. Logos are in place for `bgu`, `insight`, `decart`, `technion` and
`bosch`. Still missing, and shown as monograms: `ctu`, `reichman`, `intel`, `braude`. Drop a
square mark with the right name into the folder and the badge switches by itself.

### Update the CV PDF
The download button serves `assets/Chaim_Baskin_CV.pdf` (set as `cv_pdf` in `data/profile.yml`).
Its source is `cv-pdf/Chaim_Baskin_CV.tex`, a single LaTeX file. To change the PDF:

1. Edit the `.tex` file. The sections are, in order: Education, Professional Experience, Awards,
   Research Grants, Publications, Talks, Professional Activities, Research Students.
   Publications are numbered lists, newest first (`J` journals, `C` conferences, `W` workshops,
   `P` preprints): add a new paper as the first `\item` of its list and the numbers follow.
2. Run `sh cv-pdf/build.sh` (needs `pdflatex` from TeX Live 2023 or later, with `lmodern`,
   `enumitem` and `tagpdf`). It compiles three times and copies the result to
   `assets/Chaim_Baskin_CV.pdf`.
3. Open the PDF and check the pages you changed.

The PDF is tagged, so a screen reader gets its headings, reading order and links. That comes
from `\DocumentMetadata` on the first line of the `.tex` file and the heading tags inside
`\cvsection` and `\cvsub`: keep them, and check with `pdfinfo assets/Chaim_Baskin_CV.pdf` that
the result still says `Tagged: yes`.

The website's CV page comes from `data/cv.yml`, not from this file: change both.

Only a public version may go there. Before publishing it, make sure the file has:

- no home address, private phone number or date of birth;
- the same grants as `grants` in `data/cv.yml`, and no others.

Check the result by searching the PDF's text for those details, not only by looking at it.

### Link buttons, contact
The buttons under the name are `links` in `data/profile.yml`; each has an `icon` (the list of
names is in that file). An icon is a simple drawn sign unless `assets/img/icons/<icon>.svg`
exists, which is then used instead: that is how the alphaXiv button shows alphaXiv's own mark.
Put only an organisation's own file there, unchanged, and note where it came from in
`assets/img/icons/SOURCES.md`. The Contact section shows `contact.email` from `data/site.yml` and, if
set, a second address in `contact.email_other`. There is deliberately no phone number on the
site; it is only in the CV PDF.

### Change the photo
Put the picture in `assets/img/` and set `photo: assets/img/<file>.jpg` in `data/profile.yml`.

## Dark theme

The pages turn dark in the evening and at night, so that they do not glare. `night` in
`data/site.yml` sets the hours (`{from: 19, until: 7}`, on the visitor's own clock). The pages are
also dark for visitors whose device asks for dark pages, and the button at the top of every page
switches by hand; that choice is kept for twelve hours, then the clock decides again. Delete the
`night` block to keep the site light at all hours.

- **Only colours change.** The dark colours are the block headed "dark theme" in
  `assets/css/site.css`; they override the variables at the top of the file.
- **Never write a fixed colour for text or a background** in a template or a new rule. Use the
  variables: `--paper` and `--wash` for surfaces, `--ink` and `--ink-soft` for text, `--link`,
  `--rule` and `--edge` for lines, `--field` inside a form control, `--on-ink` for text on an
  ink-coloured button, `--on-signal` for text on the signal colour, `--plate` for the white card
  behind a figure or a logo. A fixed colour looks right in one theme and breaks in the other.
- **Figures and logos stay as they are.** They are drawn for white paper, so in the dark theme
  they sit on a white card that is dimmed a little. No second version of a picture is needed.
- After changing a colour, build and run `python scripts/check_accessibility.py`: it tests the
  contrast of every page in both themes.

## Visit counting

`analytics` in `data/site.yml` holds the GoatCounter code. Empty means nothing is counted. With a
code, every page view is counted without cookies, clicks on paper links and on the CV download
are counted as events, and the accessibility statement gains a short privacy note.

## Addresses

Never write the address of this site or of the lab's site into `data/` or a template.
Links inside the site are relative (`cv/`, `accessibility-info/`). A link to the lab's
site is written `{lab}/...`; the build fills in the address from `sites` in `data/site.yml`.
This site's own address comes from GitHub Pages when the site is published, so both keep working
when the repositories move to another owner or to their own domains (see "Publishing" in the
README).

Every address is https. Links in `data/` are written with `https://`; the build stops on a
plain `http://` link and names it. `sites.lab.domain` in `data/site.yml` makes links to
the lab's site go straight to its https address. A visitor who arrives on this site over http
is moved to https by one line at the top of `templates/base.html`, and canonical links and the
sitemap always say https (`url` in `data/site.yml`).

## Accessibility

The site has an accessibility statement (`accessibility-info/`, wording in
`templates/_accessibility.html`, facts under `accessibility` in `data/site.yml`). It says the
pages meet Israeli Standard 5568 at level AA (WCAG 2.0, plus the level AA criteria WCAG 2.1
added) and gives the day they were last checked. Keep it true:

- After changing a template, `assets/css/site.css` or `assets/js/site.js`, build and run
  `python scripts/check_accessibility.py`. It tests every page at desktop size and at 320 pixels
  wide, in the light and in the dark theme, and goes through the main pages with the keyboard. Fix what it reports. When it passes,
  set `accessibility.checked` and `accessibility.updated` to today's date.
- A picture that carries information needs `alt` text that says what it shows. A picture that
  only decorates gets `alt=""`. A portrait on a person's own page is described ("Portrait of
  ..."); in a list where the name stands next to it, it stays silent.
- A link says where it goes. Links that repeat for every paper or person already carry the
  title or name for screen readers; keep the `visually-hidden` span when editing those macros.
- Text needs a contrast of 4.5:1 against its background (3:1 for large text and for the outline
  of a form control). The grey hint inside an empty search field counts as text: its colour is
  set in `assets/css/site.css` (`::placeholder`), because the browser's own grey is too faint
  in the dark theme, and the check measures it. Do not remove the focus outline, and do not add anything that moves by
  itself without a pause button.
- Do not paste a third-party accessibility widget or any other outside script into the pages
  unless Prof. Baskin asks for it.
- If something becomes inaccessible and cannot be fixed at once, say so under "Known
  limitations" in the statement, with the alternative.

## Search engines and AI assistants

The build writes everything they read, from the same data as the page. Nothing to edit by hand:
structured data (schema.org JSON-LD) describing Chaim Baskin, his affiliations, awards and
publications; `llms.txt` and `llms-full.txt` (the site as plain text for AI assistants);
`sitemap.xml`, `robots.txt`, a title and description for every page, and the sharing picture
(`social_image` in `data/site.yml`). Each paper's own page lives on the lab site; the
"Details" button next to a paper leads there.

What you do keep up to date:

- **`bio_short` in `data/profile.yml`**: the third-person paragraph under About ("Short bio, for
  talk announcements"). It is what search engines and AI assistants quote, so keep it in step
  with `bio`.
- **`schema:` in `data/site.yml`** when the job title or a workplace changes.
- **`summary` on a paper** (`data/publications.yml`, the same file as the lab site's).

**One rule: everything a search engine or an AI assistant reads here is also on the visible
page.** No hidden text, no text written only for crawlers, no instructions addressed to AI
systems.

## A periodic update, start to finish

1. Check Google Scholar, DBLP and arXiv for papers missing from `data/publications.yml`, and
   for entries whose status changed.
2. Add news for acceptances, awards, talks, grants and new roles.
3. Bring `data/cv.yml` up to date (service, teaching terms, talks).
4. `python build.py`, look at the page, commit, push.
5. Copy `data/publications.yml` to the lab-site repository and push there too.

## Writing style

Sentence case. Plain statements, no superlatives. Venue names as the community writes them.
