# Project Management Department Portal

Private employee workspace for one department: **Project Management Department**.

## Current implementation

- Next.js App Router + TypeScript.
- Supabase Auth password sign-in using Employee ID mapped to a private internal auth identifier. Employees do not need personal or work mailboxes.
- Server-side session handling.
- Initial dashboard and protected employee provisioning endpoint.
- Supabase PostgreSQL schema for department profiles, granular permissions, documents, discussions, replies, and audit logs.
- Row Level Security and private Storage bucket policies.
- No public registration.

## Employee sign-in model

Employee IDs are normalized and mapped to `<employee-id>@employees.icall.internal` for Supabase Auth. This identifier is internal only and is not an employee mailbox. Each employee gets an individual password. The Super Admin provisions accounts; employees cannot self-register.

## Setup

1. Create a Supabase project.
2. Run `supabase/schema.sql` in the SQL Editor.
3. Run `supabase/bootstrap.sql` after reviewing it. Follow its instructions to create the initial Super Admin Auth user and profile.
4. Disable public sign-ups in Supabase Authentication settings.
5. Copy `.env.example` to `.env.local` and fill in:
   - `NEXT_PUBLIC_SUPABASE_URL`
   - `NEXT_PUBLIC_SUPABASE_ANON_KEY`
   - `SUPABASE_SERVICE_ROLE_KEY` (server-side only; never use a NEXT_PUBLIC prefix)
   - `EMPLOYEE_AUTH_DOMAIN=employees.icall.internal`
6. Install dependencies with `npm install`, then run `npm run dev`.

## Provision employees

The protected `POST /api/admin/employees` endpoint requires an authenticated active Super Admin. It creates a Supabase Auth user with a confirmed internal identity, creates the department profile, and records an audit event. Request JSON:

```json
{
  "employeeId": "PM001",
  "fullName": "Employee Name",
  "password": "Use-a-unique-password-12+",
  "email": ""
}
```

The optional email field is for a contact address only; it is not required for login.

## Security notes and remaining work

- Never expose the service-role key in browser code or commit secrets.
- Test RLS using separate Super Admin and employee accounts before real employee data is added.
- The employee provisioning endpoint currently supports creation; UI-based role assignment, permission editing, suspension, password reset, document workflows, discussion workflows, and audit viewer are still to be completed.
- The application has not yet had a dependency install or production build executed in this environment. Do not treat it as production-ready until build and security tests pass.
