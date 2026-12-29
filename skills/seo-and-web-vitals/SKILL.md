---
name: seo-and-web-vitals
description: >-
  Technical SEO, social metadata, semantic document structure, and Core Web
  Vitals (LCP, CLS, INP) optimization for public-facing web pages. Use when
  building or auditing landing pages, blogs, marketing sites, or SSR web apps
  for search visibility and load speed. Don't use for private internal admin
  dashboards or backend-only services.
---

# SEO & Core Web Vitals

Make public web pages discoverable, shareable, and fast under real network and mobile CPU conditions.

---

## 1. Technical SEO & Metadata Baseline

- **Unique `<title>` & meta description** per indexable route.
- **Canonical URL** (`<link rel="canonical">`) to avoid duplicate-content penalties across query params/trailing slashes.
- **Open Graph & Twitter Cards**: `og:title`, `og:description`, `og:image` (absolute URL, proper aspect ratio), `og:type`, `twitter:card`.
- **Semantic heading hierarchy**: One clear `<h1>` per page; logical `<h2>` → `<h3>` nesting without skipping levels for styling.
- **Crawlability**: Valid `robots.txt`, dynamic `sitemap.xml`, meaningful anchor text (`Read pricing` instead of `Click here`), and SSR/prerendered HTML for key indexable content.
- **Structured Data**: Add valid JSON-LD (`Organization`, `Article`, `Product`, `BreadcrumbList`, `FAQPage`) matching visible page content.

---

## 2. Core Web Vitals Checklist

| Metric | Target | High-Impact Fixes |
| :--- | :--- | :--- |
| **LCP** (Largest Contentful Paint) | `<= 2.5s` | Preload hero image/font, add `fetchpriority="high"` on LCP image, **never** lazy-load above-the-fold hero media, optimize TTFB/SSR. |
| **CLS** (Cumulative Layout Shift) | `<= 0.1` | Set explicit `width`/`height` or `aspect-ratio` on images, videos, and iframes; reserve space for async banners/ads/skeletons; use `font-display: swap` with fallback metrics. |
| **INP** (Interaction to Next Paint) | `<= 200ms` | Break up long main-thread tasks, defer non-critical third-party scripts, avoid heavy synchronous work inside click/input handlers. |

---

## 3. Media & Asset Hygiene

- Serve modern compressed image formats (`avif`/`webp`) with responsive `srcset`/`sizes`.
- Self-host or subset critical fonts; avoid shipping unused weights.
- Verify real rendered HTML tags and metadata via live browser inspection or `curl` on SSR output (confirm crawlers receive populated meta tags, not empty shells).
