import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";
import { signOut } from "@/app/login/actions";

export default async function DashboardPage() {
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) redirect("/login");
  const { data: profile } = await supabase.from("profiles").select("full_name,employee_id,is_super_admin,status").eq("id", user.id).maybeSingle();
  if (!profile || profile.status !== "active") {
    await supabase.auth.signOut();
    redirect("/login?error=invalid");
  }
  const { count: docsCount } = await supabase.from("documents").select("*", { count: "exact", head: true });
  const { count: discussionsCount } = await supabase.from("discussions").select("*", { count: "exact", head: true });
  return <main className="min-h-screen">
    <header className="bg-white border-b border-slate-200 px-6 py-4 flex items-center justify-between">
      <div><p className="text-xs font-bold tracking-widest text-blue-700 uppercase">ICall Workspace</p><h1 className="font-bold text-xl">Project Management Department</h1></div>
      <form action={signOut}><button className="rounded-lg border px-4 py-2 text-sm font-semibold">Sign out</button></form>
    </header>
    <div className="mx-auto max-w-6xl p-6 md:p-10">
      <section className="rounded-3xl bg-slate-900 p-8 text-white">
        <p className="text-sm text-slate-300">{profile.is_super_admin ? "Super Admin" : "Department Member"}</p>
        <h2 className="mt-2 text-3xl font-bold">Welcome, {profile.full_name}</h2>
        <p className="mt-2 text-slate-300">Employee ID: {profile.employee_id}</p>
      </section>
      <section className="mt-6 grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
        {[["Shared Documents", docsCount ?? 0],["Discussions", discussionsCount ?? 0],["Department","Project Management"],["Account Status",profile.status]].map(([label,value]) => <div key={String(label)} className="rounded-2xl border border-slate-200 bg-white p-6"><p className="text-sm text-slate-500">{label}</p><p className="mt-3 text-2xl font-bold">{value}</p></div>)}
      </section>
      <p className="mt-8 text-sm text-slate-500">The secure account foundation is in place. Document management, discussions, and employee administration will be enabled in the next implementation stage.</p>
    </div>
  </main>;
}