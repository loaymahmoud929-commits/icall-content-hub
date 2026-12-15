"use server";
import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";
import { employeeIdToAuthEmail } from "@/lib/employee-auth";

export async function signIn(formData: FormData) {
  const employeeId = String(formData.get("employeeId") || "").trim();
  const password = String(formData.get("password") || "");
  if (!employeeId || password.length < 8) redirect("/login?error=invalid");
  let email: string;
  try { email = employeeIdToAuthEmail(employeeId); } catch { redirect("/login?error=invalid"); }
  const supabase = await createClient();
  const { error } = await supabase.auth.signInWithPassword({ email, password });
  if (error) redirect("/login?error=invalid");
  redirect("/dashboard");
}

export async function signOut() {
  const supabase = await createClient();
  await supabase.auth.signOut();
  redirect("/login");
}