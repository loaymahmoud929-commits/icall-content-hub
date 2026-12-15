# Department Management Portal

A private, department-scoped employee portal built with Next.js and Supabase.

## Scope
- One department workspace; no cross-department access.
- Super Admin-managed employee invitations and account lifecycle.
- Server-enforced permissions for dashboard, documents, discussions, and administration.
- Shared PostgreSQL data and private file storage.
- Audit trail for administrative and employee activity.

## Security baseline
- No public sign-up.
- No shared demo passwords or client-side role checks as an authorization boundary.
- Supabase Row Level Security (RLS) on every department data table.
- Supabase service-role credentials must remain server-only.

## Planned stack
- Next.js App Router + TypeScript
- Supabase Auth, PostgreSQL, and private Storage
- Vercel deployment

The application must not be considered production-ready until the Supabase project is configured, the first Super Admin is securely provisioned, RLS policies are tested with separate employee accounts, and the production build passes.
