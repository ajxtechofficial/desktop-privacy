# Desktop Privacy discoverability audit

Desktop Privacy answers a specific question for Linux Mint Cinnamon users who want to hide desktop icons before recording or sharing their screen. The project name alone does not identify the platform or the action. Lead with the platform and task in the GitHub description, README, and Pages site. Keep installation, compatibility, and recovery close to the download.

The audit inspected the local public checkout, owner-confirmed GitHub release, and tagged ZIP. GitHub's live About fields and Pages settings were unavailable from this session. The previously approved repository description and requested topics are the baseline. Search Console, Bing Webmaster Tools, GitHub traffic, and query-volume data were unavailable, so the query map reflects likely user intent without traffic or ranking estimates.

Sample search results for hiding Cinnamon icons primarily covered built-in Desktop settings and Nemo commands. The recording query also surfaced a recorder applet, which solves a different task. Desktop Privacy’s useful distinction is a repeatable panel toggle with restoration, so keep the GUI fallback and scope clear. [ArchWiki Cinnamon guide](https://wiki.archlinux.org/title/Cinnamon) · [Nemo desktop schema](https://github.com/linuxmint/nemo/blob/master/libnemo-private/org.nemo.gschema.xml) · [ScreenShot+Record Desktop listing](https://cinnamon-spices.linuxmint.com/applets/view/41)

## Findings and priorities

| Priority | Finding | Change |
| --- | --- | --- |
| High | The approved description explains the toggle, but the opening phrase “A lightweight” uses space without stating the task. | Lead with hide and restore, then name Nemo and Linux Mint Cinnamon. |
| High | The README had the required instructions, but generic headings made install, recording use, and recovery harder to find by scanning. | Use task-based headings, put the download and checksum early, and give common questions short standalone answers. |
| High | The audited checkout had no dedicated product page or crawl files. | Publish one canonical, buildless Pages product page after review. Keep GitHub as the source, release, and issue tracker. Add the live Pages address to GitHub About and the README after confirming it works. |
| High | “Desktop privacy” can imply broader protection or compatibility than this applet provides. | State the icon-only scope, explain that files stay in place and windows or notifications may remain visible, and keep tested and unverified behavior separate. |
| Medium | The existing topic list covers platform and recording. It omits Nemo and desktop icons, which identify the feature more precisely. | Add `nemo` and `desktop-icons`. Retain relevant existing topics. |
| Medium | The Spices listing is a separate discovery path. | State that [pull request #9432](https://github.com/linuxmint/cinnamon-spices-applets/pull/9432) is submitted and awaiting maintainer approval. Use GitHub Releases as the live download source. |

## GitHub About fields

**Recommended description**

> Hide and restore Nemo desktop icons in one click on Linux Mint Cinnamon. A free, open-source panel applet for screen recording and screen sharing.

**Recommended topics** · `linux`, `linux-mint`, `cinnamon`, `cinnamon-applet`, `nemo`, `desktop-icons`, `desktop-privacy`, `screen-recording`, `open-source`.

Use the verified Pages URL as the About website after launch. Preserve additional topics if they still describe the project. [GitHub topic guidance](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/classifying-your-repository-with-topics)

## Query and answer map

| User question or search | Answer to surface | Best destination |
| --- | --- | --- |
| hide desktop icons Linux Mint Cinnamon | Desktop Privacy adds a panel button that toggles the existing Nemo desktop layout. | Pages introduction and README |
| hide desktop icons before screen recording Linux Mint | Click the eye icon before capture and click again to restore. Review the recording preview for windows and notifications. | Pages overview and README recording instructions |
| Linux Mint Cinnamon applet download desktop icons | Download the v1.0.0 ZIP and checksum, run `./scripts/install.sh`, and add Desktop Privacy through Applets. | Pages installation and GitHub release |
| restore desktop icons Cinnamon after removing applet | Select a visible layout in System Settings → Desktop or run the primary-display restoration command. | Pages FAQ and README troubleshooting |
| does Desktop Privacy delete my files or work on Wayland | Files stay in place. The tested environment is Mint 22.3, Cinnamon 6.6.9, Nemo 6.6.3, and X11. Wayland is unverified. | FAQ and compatibility records |

For answer engines, put the first useful sentence immediately under each question. For generative search, keep the product name, UUID, supported setting, release, and test evidence consistent across sources. Link from claims to their technical detail and update both entry points when evidence changes. Google uses ordinary search eligibility for its generative features and does not require AI-specific markup. [Google generative search guidance](https://developers.google.com/search/docs/fundamentals/ai-optimization-guide)

## Search metadata and crawl access

- The canonical URL, sitemap, Open Graph URLs, and `SoftwareApplication` URL use `https://ajxtechofficial.github.io/desktop-privacy/`. Confirm this URL on deployment, especially if a custom domain is configured.
- The site uses native HTML for its main content and FAQ. The application markup lists the free offer, version, operating environment, MIT license, and GitHub download. Google requires a genuine rating or review for the software app rich result. The markup omits those fields. Google has deprecated its FAQ rich result, so keep the FAQ as readable HTML. [Google software app markup](https://developers.google.com/search/docs/appearance/structured-data/software-app) · [Google documentation updates](https://developers.google.com/search/updates)
- `site/robots.txt` allows crawling and lists the sitemap. On a GitHub project site it is served at `/desktop-privacy/robots.txt`, while crawler policy comes from `/robots.txt` at the host root. Check the host-root file and submit the project sitemap directly to Google Search Console and Bing Webmaster Tools. If account-level hosting permits it, add the sitemap reference to the host-root file. [Google robots.txt rules](https://developers.google.com/search/docs/crawling-indexing/robots/robots_txt) · [Bing sitemap guidance](https://blogs.bing.com/webmaster/2025/7/Keeping-Content-Discoverable-with-Sitemaps-in-AI-Powered-Search/)
- Review host-root rules for Googlebot, Bingbot, and OAI-SearchBot if you control that file. OpenAI lists OAI-SearchBot for search and GPTBot separately for potential model training. [OpenAI crawler documentation](https://developers.openai.com/api/docs/bots)

## Promotion plan

| Channel | Content | Execution | Measure |
| --- | --- | --- | --- |
| YouTube | **Hide desktop icons in Linux Mint Cinnamon before recording** | Record a two- to three-minute demo in a disposable X11 account with synthetic files. Show visible icons, one-click hide, restore, and the install route. Add captions and chapters using actual timestamps. Put the release or live site link early in the description. | Search terms, watch time through the hide and restore demonstration, and available link traffic. [YouTube description guidance](https://support.google.com/youtube/answer/12948449) |
| Reddit | **I built a Cinnamon panel toggle to hide desktop icons before screen recording** | If their current rules allow it, choose one relevant community such as r/linuxmint or r/CinnamonDE. Disclose that you are the author, explain the built-in Desktop settings alternative, share the tested versions, and invite feedback on a specific use case. Respond to questions in the thread. | Relevant questions and reproducible compatibility reports. [Reddit spam guidance](https://support.reddithelp.com/hc/en-us/articles/360043504051-Spam) |
| LinkedIn | **A small Linux Mint applet for cleaner screen shares** | Write in the first person and pair a brief product story with a captioned hide-and-restore clip. Link the GitHub release or live Pages site and invite feedback from Linux tutorial creators and presenters. | Post analytics and relevant conversations. [LinkedIn posting guidance](https://www.linkedin.com/help/linkedin/answer/a519931) · [LinkedIn post analytics](https://www.linkedin.com/help/linkedin/answer/a1466099) |

Use genuine recordings with cleared artwork and synthetic desktop items. Mention Cinnamon Spices as pending until maintainer approval is confirmed.

## Launch and measurement

1. Preview the static site from the repository root with `python3 -m http.server 8000 --directory site`. If the final hostname differs, update the canonical, Open Graph, structured data, sitemap, and crawler references together.
2. After approval, configure **Settings → Pages → Build and deployment → GitHub Actions** and manually run **Deploy Desktop Privacy site** on `main`. The workflow publishes only `site/` and runs only when dispatched. [GitHub Pages workflow guidance](https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages)
3. Check the final URL, canonical response, social preview image, sitemap, host-root robots policy, and both release downloads. Validate the JSON-LD vocabulary with Schema Markup Validator. Update the About description, topics, and website after the site resolves.
4. Verify the site in Google Search Console and Bing Webmaster Tools, submit the sitemap, and record an initial baseline. Review indexed status, relevant query impressions, and clicks after two and four weeks. If Bing AI Performance data is available, record cited URLs and grounding queries as diagnostic signals. [Bing AI Performance](https://blogs.bing.com/webmaster/2026/2/Introducing-AI-Performance-in-Bing-Webmaster-Tools-Public-Preview/)
5. Review which questions users actually ask and update the answers with verified information. Track GitHub referral traffic and public release download counts separately from search performance. Keep campaign links on the canonical page or GitHub release and use campaign parameters only for measurement.

## Publish and verify from a normal terminal

Run the following from Bash with GitHub CLI signed into `ajxtechofficial`. The preflight checks the target repository, verifies that the push is a fast-forward, and checks the files touched by each outgoing commit. The push sends only the public checkout’s `main` branch.

```bash
(
  set -euo pipefail
  cd "$HOME/Documents/projects/desktop-privacy/dist/desktop-privacy-public"
  repo=ajxtechofficial/desktop-privacy
  remote="https://github.com/$repo.git"
  site=https://ajxtechofficial.github.io/desktop-privacy/
  tag_commit=013c434862d7ca530651eb04973e653f639d2fb7

  test "$(gh api user --jq .login)" = ajxtechofficial
  test "$(gh api "repos/$repo" --jq '.full_name + " " + .visibility + " " + .default_branch')" = "$repo public main"
  test "$(git remote get-url origin)" = "$remote"
  test "$(git remote get-url --push origin)" = "$remote"
  test "$(git branch --show-current)" = main
  test -z "$(git status --porcelain)"
  git fetch --no-tags origin refs/heads/main:refs/remotes/origin/main
  git merge-base --is-ancestor origin/main HEAD
  test "$(git rev-parse 'v1.0.0^{commit}')" = "$tag_commit"
  test "$(git ls-remote "$remote" 'refs/tags/v1.0.0^{}' | cut -f1)" = "$tag_commit"
  git log --format= --name-only --no-renames --diff-merges=first-parent origin/main..HEAD |
    awk 'NF && $0 !~ /^(README\.md|docs\/(DISCOVERABILITY|PROJECT_STATUS|RELEASING)\.md|\.github\/workflows\/pages\.yml|site\/(\.nojekyll|LICENSE|index\.html|robots\.txt|sitemap\.xml|styles\.css|assets\/(icon\.png|social-card\.png|hidden-symbolic\.svg|visible-symbolic\.svg)))$/ {
      print "Unexpected outgoing path:", $0 > "/dev/stderr"; unexpected=1
    } END { exit unexpected }'

  if pages=$(gh api "repos/$repo/pages" 2>&1); then
    test -z "$(printf '%s' "$pages" | python3 -c 'import json, sys; print(json.load(sys.stdin).get("cname") or "")')"
    pages_method=PUT
  elif [[ "$pages" == *"(HTTP 404)"* ]]; then
    pages_method=POST
  else
    printf '%s\n' "$pages" >&2
    exit 1
  fi

  git push --no-follow-tags origin HEAD:refs/heads/main
  gh repo edit "$repo" \
    --description 'Hide and restore Nemo desktop icons in one click on Linux Mint Cinnamon. A free, open-source panel applet for screen recording and screen sharing.' \
    --add-topic linux,linux-mint,cinnamon,cinnamon-applet,nemo,desktop-icons,desktop-privacy,screen-recording,open-source
  gh api --method "$pages_method" "repos/$repo/pages" -f build_type=workflow >/dev/null

  commit=$(git rev-parse HEAD)
  previous=$(gh run list --repo "$repo" --workflow pages.yml --branch main \
    --event workflow_dispatch --commit "$commit" --limit 1 --json databaseId --jq '.[0].databaseId // empty')
  gh workflow run pages.yml --repo "$repo" --ref main
  run=
  for attempt in {1..12}; do
    run=$(gh run list --repo "$repo" --workflow pages.yml --branch main \
      --event workflow_dispatch --commit "$commit" --limit 1 --json databaseId --jq '.[0].databaseId // empty')
    if [[ -n "$run" && "$run" != "$previous" ]]; then
      break
    fi
    sleep 5
  done
  test -n "$run"
  test "$run" != "$previous"
  gh run watch "$run" --repo "$repo" --exit-status
  test "$(gh api "repos/$repo/pages" --jq .html_url)" = "$site"
)
```

If the preflight finds a custom domain, review the canonical and social URLs for that domain before deployment. If the CLI cannot write Pages settings, use **Settings → Pages → Build and deployment → GitHub Actions**. [GitHub Pages API](https://docs.github.com/en/rest/pages/pages)

After the workflow succeeds, download the live files anonymously. The comparisons cover the canonical link, Open Graph tags, JSON-LD, sitemap, and crawl file through the exact published bytes.

```bash
(
  set -euo pipefail
  cd "$HOME/Documents/projects/desktop-privacy/dist/desktop-privacy-public"
  repo=ajxtechofficial/desktop-privacy
  site=https://ajxtechofficial.github.io/desktop-privacy/
  release="https://github.com/$repo/releases"
  zip=desktop-privacy-1.0.0.zip
  check=$(mktemp -d)
  trap 'rm -r -- "$check"' EXIT

  curl -fsSL --retry 5 --retry-all-errors -D "$check/headers" \
    "${site}" -o "$check/index.html"
  cmp site/index.html "$check/index.html"
  if grep -Eiq '^x-robots-tag:.*(noindex|none)' "$check/headers"; then
    printf 'The live page returned a restrictive X-Robots-Tag header.\n' >&2
    exit 1
  fi
  for file in styles.css sitemap.xml robots.txt assets/icon.png assets/social-card.png \
    assets/visible-symbolic.svg assets/hidden-symbolic.svg; do
    curl -fsSL "${site}$file" -o "$check/asset"
    cmp "site/$file" "$check/asset"
  done
  curl -fsSL "$release/tag/v1.0.0" -o /dev/null
  curl -fsSL "$release/download/v1.0.0/$zip" -o "$check/$zip"
  curl -fsSL "$release/download/v1.0.0/$zip.sha256" -o "$check/$zip.sha256"
  cmp "dist/$zip.sha256" "$check/$zip.sha256"
  (cd "$check" && sha256sum -c "$zip.sha256")
  status=$(curl -sSL -o "$check/root-robots" -w '%{http_code}' \
    https://ajxtechofficial.github.io/robots.txt)
  case "$status" in
    200) cat "$check/root-robots" ;;
    404) printf 'The host has no root robots.txt.\n' ;;
    *) printf 'Host-root crawler policy could not be read (HTTP %s).\n' "$status" >&2; exit 1 ;;
  esac
  gh repo edit "$repo" --homepage "$site"
  gh api "repos/$repo" --jq '{description, homepage, topics}'
)
```

If a host-root crawler file exists, check its rules for the Pages path and the search crawlers before recording crawl access as verified. Inspect the live page on desktop and mobile and use URL inspection after launch to verify eligibility and discover any indexing issues.
