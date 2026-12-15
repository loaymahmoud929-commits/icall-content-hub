import { signIn } from "./actions";

export default async function LoginPage({ searchParams }: { searchParams: Promise<{ error?: string }> }) {
  const { error } = await searchParams;
  return <main className="min-h-screen grid place-items-center p-5">
    <section className="w-full max-w-md rounded-3xl bg-white p-8 shadow-sm border border-slate-200">
      <div className="mb-8">
        <div className="text-xs font-bold tracking-[.18em] text-blue-700 uppercase">ICall • Private Workspace</div>
        <h1 className="text-3xl font-bold mt-3">Project Management</h1>
        <p className="text-slate-500 mt-2">Department Portal</p>
      </div>
      <form action={signIn} className="space-y-4">
        <label className="block text-sm font-semibold">Employee ID
          <input name="employeeId" required autoComplete="username" placeholder="e.g. PM001" className="mt-2 w-full rounded-xl border border-slate-300 px-4 py-3 outline-none focus:border-blue-700" />
        </label>
        <label className="block text-sm font-semibold">Password
          <input name="password" type="password" required minLength={8} autoComplete="current-password" placeholder="Enter your password" className="mt-2 w-full rounded-xl border border-slate-300 px-4 py-3 outline-none focus:border-blue-700" />
        </label>
        {error && <p role="alert" className="rounded-lg bg-red-50 p-3 text-sm text-red-700">Employee ID or password is incorrect.</p>}
        <button className="w-full rounded-xl bg-slate-900 py-3 font-semibold text-white hover:bg-slate-800">Sign in</button>
      </form>
      <p className="mt-6 text-xs leading-5 text-slate-500">Accounts are created and managed by your department administrator. Public registration is disabled.</p>
    </section>
  </main>;
}