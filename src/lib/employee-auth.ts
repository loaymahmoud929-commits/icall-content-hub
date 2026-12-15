/**
 * Employee IDs are mapped to an internal, non-deliverable email identifier
 * because Supabase password auth uses an email/phone identity. Employees do
 * not need mailboxes. Never display this synthetic address in the UI.
 */
export function employeeIdToAuthEmail(employeeId: string) {
  const normalized = employeeId.trim().toLowerCase();
  if (!/^[a-z0-9][a-z0-9._-]{1,31}$/.test(normalized)) {
    throw new Error("Invalid Employee ID format");
  }
  const domain = process.env.EMPLOYEE_AUTH_DOMAIN || "employees.icall.internal";
  return normalized + "@" + domain;
}