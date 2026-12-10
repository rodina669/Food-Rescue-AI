import { useState } from "react";
import { useMutation, useQuery } from "@tanstack/react-query";
import { AlertCircle, Check, Copy, KeyRound, Users } from "lucide-react";
import { createResetToken, getUsers } from "../api/account";
import { getErrorMessage } from "../utils/errors";
import { formatDateTime } from "../utils/format";
import Card from "../components/Card";
import PageHeader from "../components/PageHeader";
import Select from "../components/Select";
import EmptyState from "../components/EmptyState";

const PAGE_SIZE = 10;
const ROLE_FILTERS = ["", "Restaurant", "Charity", "Volunteer", "Admin"];

function AdminUsers() {
  const [role, setRole] = useState("");
  const [page, setPage] = useState(1);
  const [issued, setIssued] = useState(null);
  const [copied, setCopied] = useState(false);

  const users = useQuery({
    queryKey: ["users", role, page],
    queryFn: () => getUsers({ role, page, pageSize: PAGE_SIZE }),
    placeholderData: (prev) => prev,
  });

  const reset = useMutation({
    mutationFn: (user) => createResetToken(user.id).then((r) => ({ ...r, user })),
    onSuccess: (r) => {
      setIssued(r);
      setCopied(false);
    },
  });

  const copy = async () => {
    try {
      await navigator.clipboard.writeText(issued.token);
      setCopied(true);
    } catch {
      /* المتصفح مانع النسخ: المستخدم ينسخ يدوي */
    }
  };

  const items = users.data?.items ?? [];
  const total = users.data?.totalCount ?? 0;
  const pages = Math.max(1, Math.ceil(total / PAGE_SIZE));

  return (
    <div>
      <PageHeader title="Users" subtitle="Manage accounts and issue password reset tokens" />

      <div className="space-y-6">
        {issued && (
          <Card className="border-accent/50 p-5">
            <h3 className="font-semibold">Reset token for {issued.user.name}</h3>
            <p className="mt-1 text-sm text-muted">
              Send this token to the user. It works once and expires at {formatDateTime(issued.expiresAt)}.
            </p>
            <div className="mt-3 flex flex-wrap items-center gap-3">
              <code className="rounded-lg bg-elevated px-3 py-2 text-sm break-all">{issued.token}</code>
              <button
                onClick={copy}
                className="inline-flex items-center gap-2 rounded-xl border border-line px-4 py-2 text-sm font-medium transition hover:bg-elevated"
              >
                {copied ? <Check size={16} /> : <Copy size={16} />} {copied ? "Copied" : "Copy"}
              </button>
            </div>
          </Card>
        )}

        <div className="max-w-xs">
          <Select
            id="roleFilter"
            label="Role"
            value={role}
            onChange={(e) => {
              setRole(e.target.value);
              setPage(1);
            }}
          >
            {ROLE_FILTERS.map((r) => (
              <option key={r} value={r}>{r || "All roles"}</option>
            ))}
          </Select>
        </div>

        <Card className="overflow-hidden">
          {users.isLoading ? (
            <div className="space-y-3 p-5">
              {[...Array(4)].map((_, i) => <div key={i} className="h-12 animate-pulse rounded-xl bg-elevated" />)}
            </div>
          ) : users.isError ? (
            <EmptyState icon={AlertCircle} title="Couldn't load users" text={getErrorMessage(users.error)} />
          ) : items.length === 0 ? (
            <EmptyState icon={Users} title="No users found" text="Try another role filter." />
          ) : (
            <table className="w-full text-sm">
              <thead className="bg-elevated text-xs uppercase tracking-wide text-muted">
                <tr>
                  <th className="px-5 py-3 text-start font-semibold">Name</th>
                  <th className="px-5 py-3 text-start font-semibold">Email</th>
                  <th className="px-5 py-3 text-start font-semibold">Role</th>
                  <th className="px-5 py-3 text-end font-semibold">Action</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-line">
                {items.map((u) => (
                  <tr key={u.id}>
                    <td className="px-5 py-3 font-medium">{u.name}</td>
                    <td className="px-5 py-3 text-muted">{u.email}</td>
                    <td className="px-5 py-3 capitalize">{u.role}</td>
                    <td className="px-5 py-3 text-end">
                      <button
                        onClick={() => reset.mutate(u)}
                        disabled={reset.isPending}
                        className="inline-flex items-center gap-2 rounded-lg border border-line px-3 py-1.5 text-xs font-semibold transition hover:bg-elevated disabled:opacity-60"
                      >
                        <KeyRound size={14} />
                        {reset.isPending && reset.variables?.id === u.id ? "Generating..." : "Reset password"}
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </Card>

        {reset.isError && <p className="text-sm text-red-500">{getErrorMessage(reset.error)}</p>}

        {pages > 1 && (
          <div className="flex items-center justify-between text-sm text-muted">
            <span>Page {page} of {pages}</span>
            <div className="flex gap-2">
              <button
                onClick={() => setPage((p) => p - 1)}
                disabled={page === 1}
                className="rounded-lg border border-line px-3 py-1.5 transition hover:bg-elevated disabled:opacity-50"
              >
                Previous
              </button>
              <button
                onClick={() => setPage((p) => p + 1)}
                disabled={page >= pages}
                className="rounded-lg border border-line px-3 py-1.5 transition hover:bg-elevated disabled:opacity-50"
              >
                Next
              </button>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}

export default AdminUsers;