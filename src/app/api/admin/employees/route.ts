import { NextResponse } from "next/server";
import { z } from "zod";
import { createClient } from "@/lib/supabase/server";
import { createAdminClient } from "@/lib/supabase/admin";
import { employeeIdToAuthEmail } from "@/lib/employee-auth";

const employeeSchema = z.object({
  employeeId: z.string().min(2).max(32).regex(/^[A-Za-z0-9][A-Za-z0-9._-]*$/),
  fullName: z.string().trim().min(2).max(120),
  password: z.string().min(12).max(128),
  email: z.string().email().optional().or(z.literal(""))
});

export async function POST(request: Request) {
  const sessionClient = await createClient();
  const { data: { user } } = await sessionClient.auth.getUser();
  if (!user) return NextResponse.json({ error: "Unauthorized" }, { status: 401 });

  const { data: actor } = await sessionClient.from("profiles")
    .select("id,department_id,is_super_admin,status")
    .eq("id", user.id).maybeSingle();
  if (!actor || actor.status !== "active" || !actor.is_super_admin) {
    return NextResponse.json({ error: "Forbidden" }, { status: 403 });
  }

  const parsed = employeeSchema.safeParse(await request.json().catch(() => null));
  if (!parsed.success) return NextResponse.json({ error: "Invalid employee details. Password must be at least 12 characters." }, { status: 400 });

  const admin = createAdminClient();
  let authEmail: string;
  try { authEmail = employeeIdToAuthEmail(parsed.data.employeeId); }
  catch { return NextResponse.json({ error: "Invalid Employee ID" }, { status: 400 }); }

  const { data: created, error: createError } = await admin.auth.admin.createUser({
    email: authEmail,
    password: parsed.data.password,
    email_confirm: true,
    user_metadata: { employee_id: parsed.data.employeeId.trim(), full_name: parsed.data.fullName.trim() }
  });
  if (createError || !created.user) {
    return NextResponse.json({ error: createError?.message || "Could not create account" }, { status: 400 });
  }

  const { error: profileError } = await admin.from("profiles").insert({
    id: created.user.id,
    department_id: actor.department_id,
    employee_id: parsed.data.employeeId.trim(),
    full_name: parsed.data.fullName.trim(),
    email: parsed.data.email || authEmail,
    status: "active",
    is_super_admin: false
  });

  if (profileError) {
    await admin.auth.admin.deleteUser(created.user.id);
    return NextResponse.json({ error: "Account profile could not be created: " + profileError.message }, { status: 400 });
  }

  await admin.from("audit_logs").insert({
    department_id: actor.department_id, actor_id: user.id, action: "employee.created",
    target_type: "profile", target_id: created.user.id,
    details: { employee_id: parsed.data.employeeId.trim(), full_name: parsed.data.fullName.trim() }
  });

  return NextResponse.json({ success: true, employeeId: parsed.data.employeeId.trim(), userId: created.user.id }, { status: 201 });
}
