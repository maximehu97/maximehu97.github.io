# MaximeHu's Blog — Agent Instructions (`AGENTS.md`)

This repository hosts **MaximeHu's bilingual personal & technical blog** deployed via GitHub Actions to **https://maximehu97.github.io/**.

## Tech Stack & Directory Layout

- **Generator**: Hugo `0.173.2` (standard edition, no npm/Node runtime needed for rendering).
- **Theme**: `themes/hugo-theme-icy` (Git submodule — **never modify files inside `themes/hugo-theme-icy/`**; put all overrides in `layouts/`, `assets/css/custom.css`, or `i18n/`).
- **Languages**: Simplified Chinese (`zh-cn`, default at `/`, `index.md`) and English (`en`, at `/en/`, `index.en.md`).
- **Customizations**:
  - Top-left wordmark logo: `static/brand/wordmark.png` rendered via CSS `mask-image` in `layouts/_partials/site-brand.html`.
  - Top-right `中 / Eng` language pill: `layouts/_partials/header.html`.
  - Left-rail enlarged TOC, Catppuccin Latte/Mocha syntax highlighting & visual polish: `assets/css/custom.css`.
  - Visitor & page-view stats (Vercount): `layouts/_partials/extend/head.html`, `layouts/_partials/article-meta.html`, `layouts/_partials/footer.html`.
  - Quick-index tags (max 2 per post on `/posts/`): `layouts/_partials/entry-list.html`.

## Editorial & Visual Conventions (Always Follow)

1. **Naming**: The main post section is named **「博客」** (English: **Blog**), not 「报告」.
2. **Tags (Strictly 2 per post)**: Pick exactly **2** tags from the streamlined tag taxonomy for Chinese posts:
   `Linux`, `工具配置`, `编程`, `C++`, `深度学习`, `科研写作`, `博客`, `硬件装机`, `机械键盘`, `软路由与NAS`, `Mac`, `读书笔记`, `影评`, `哲学与社科`, `随笔思考`, `生活`, `摄影`.
3. **Full Text Visible (No Collapsible Blocks)**:
   - **NEVER** use `{{< details >}}` collapsible blocks in post bodies. Keep full content visible and organize long posts with crisp `##` / `###` headings so the sticky left-rail TOC provides instant navigation.
4. **Writing Voice (First-Person, Cool-Headed & Understated — Always Follow)**:
   - Write every post in a natural **first-person（「我」）** personal-blog voice: **restrained, cool-headed, concise, and wryly humorous** (in the spirit of Han Han's crisp essays—短句利落、克制留白、稳健幽默、不啰嗦).
   - **NEVER** use stiff second-person tutorial / AI-style phrasing such as 「有时你」「只要你」「当你需要」「如果你希望」「本文将带你」.
   - **AVOID** overly colloquial rambling, melodramatic emotional venting (e.g., 「心里还是很烦很不甘心」), awkward clichés (e.g., 「一头扎进」「盯着 loss 曲线脑子都是木的」), or corny self-labeling by job title (e.g., 「作为一名 AI 算法工程师…」).
   - Keep post titles and paragraphs concise and sharp.
5. **Rich Post Components** (consistent with `hugo-theme-icy`):
   - For technical notes, start with a concise `> [!NOTE]` or `> [!TIP]` summary callout and use Mermaid (` ```pele `), Markdown tables, `{{< tabs >}}`, `{{< kbd >}}`, and `{{< repo url="..." >}}` cards where genuinely helpful.
   - For personal essays, reflections, and year-end summaries (`随笔思考`), prioritize natural flowing prose and crisp headings rather than forcing tables or diagrams.
   - Ensure reference links/items under `## 参考` are separated by blank lines or formatted as bullet lists so `eastAsianLineBreaks` does not merge lines.
6. **Unified Cover Art (`cover.webp`)**:
   - Every post in `content/posts/<slug>/` must have `images = ['cover.webp']` with a bespoke **rice-paper risograph / dry-brush charcoal + terracotta editorial illustration**:
     - Warm handmade cream rice paper background (`#F3EEE5` / `#F4EFE6`), matte charcoal sumi ink (`#282725`), muted warm grey (`#BCB6AD`), and single warm terracotta accent (`#B75133`).
     - Centered conceptual metaphor, **zero text/letters/watermarks**, 3:2 landscape (`1536x1024` or `1248x832`).
     - **Never** extract inline body screenshots/photos as the post cover image.
7. **Content Guardrails**:
   - Do **not** mention 「常驻北京」/ Beijing residency or 「内生安全世界模型」 anywhere on the site.

## Local & Cloud Workflow

- **Preview (in-memory, avoids colliding with `public/`)**:
  ```bash
  hugo server -D --bind 127.0.0.1 --port 1313 --disableFastRender --renderToMemory
  ```
- **Production Build Check (matches `.github/workflows/deploy.yml`)**:
  ```bash
  hugo --gc --minify --cleanDestinationDir --baseURL "https://maximehu97.github.io/"
  node themes/hugo-theme-icy/tools/protect/seal.mjs public
  node themes/hugo-theme-icy/tools/protect/verify.mjs public
  ```
- **Deploy**: Commit and push to `main`; GitHub Actions automatically builds and deploys to `https://maximehu97.github.io/`.
