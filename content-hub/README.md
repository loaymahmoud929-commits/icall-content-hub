# Dynamic Content Hub

Next.js App Router, TypeScript, Tailwind CSS v4 and Supabase CMS starter. Includes SSR pages, dynamic category and item URLs, protected admin create/edit/delete, media upload, page-level SEO, JSON-LD, breadcrumbs, sitemap and robots.

## Run locally

Requirements: Node.js 20.9+. Change directory to content-hub, copy .env.example to .env.local, install packages with npm install, then run npm run dev.

## Supabase setup

1. Create a Supabase project and add its URL and Publishable key to .env.local.
2. Run supabase/schema.sql in Supabase SQL Editor.
3. Create an administrator user in Supabase Authentication.
4. Copy its UUID and run the commented INSERT at the end of schema.sql after replacing AUTH_USER_UUID. Never let public signup assign the admin role.
5. The SQL creates the public content-assets bucket and policies.

## Site settings

Set NEXT_PUBLIC_SITE_NAME, NEXT_PUBLIC_SITE_DESCRIPTION, NEXT_PUBLIC_SITE_URL, NEXT_PUBLIC_DEFAULT_LOCALE and NEXT_PUBLIC_DEFAULT_DIRECTION. Defaults are Arabic and RTL. Set locale to en and direction to ltr for English.

## Content workflow

Sign in at /admin/login. Supabase session refresh runs through the Next.js 16 proxy.ts convention. Create or edit content with title, category, slug, body, sections, publish status, SEO title, meta description, canonical URL, Open Graph image, indexing switch and alt text. Upload one image, PDF or MP4/WebM file up to 50 MB. Use sections JSON as an array of heading/body records; each section renders an H2 and a jump link. Public URLs are /category-slug/page-slug.

## Database model

profiles stores role; categories stores navigation and slugs; pages stores content, publish state and SEO fields; media_assets stores uploaded file metadata. Public queries only see published pages. Server-side role checks and Supabase RLS enforce admin writes.

## Deploy to Vercel

Import the repository, set Root Directory to content-hub, add all environment variables, set the production canonical site URL, add the domain to Supabase Auth URL Configuration, and deploy with npm run build.

## SEO verification

Open /sitemap.xml and /robots.txt. The sitemap includes published records with indexing enabled; robots blocks /admin and /api/admin. Use Google Search Console URL Inspection and submit the sitemap. Run Lighthouse on mobile and desktop; inspect LCP, INP, CLS, accessibility and SEO. Validate Article and BreadcrumbList JSON-LD with Google's Rich Results Test. Verify canonical URL, unique title/description, one H1, image alt text and internal links. Test as a signed-out visitor to confirm drafts are not exposed.

Search engines decide when to crawl and index. A refreshed sitemap and crawl request do not guarantee immediate indexing or rankings. This starter should be hardened before high-traffic use with rate limiting, malware scanning, backups, audit logs, pagination/search, video transcoding and resumable large-file uploads.
