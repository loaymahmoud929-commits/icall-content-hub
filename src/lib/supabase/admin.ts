import { createClient } from "@supabase/supabase-js";

/** Server-only privileged client. Import only inside protected server handlers. */
export function createAdminClient() {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const serviceKey = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!url || !serviceKey) throw new Error("Supabase admin environment variables are missing");
  return createClient(url, serviceKey, { auth: { autoRefreshToken: false, persistSession: false } });
}