import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { Bell, CheckCheck } from "lucide-react";
import { getNotifications, getUnreadCount, markAllRead, markRead } from "../api/account";
import { formatDateTime } from "../utils/format";

function NotificationBell() {
  const [open, setOpen] = useState(false);
  const qc = useQueryClient();

  const count = useQuery({ queryKey: ["notifications-count"], queryFn: getUnreadCount, refetchInterval: 30000 });
  const list = useQuery({ queryKey: ["notifications"], queryFn: () => getNotifications(), enabled: open });

  const refresh = () => {
    qc.invalidateQueries({ queryKey: ["notifications"] });
    qc.invalidateQueries({ queryKey: ["notifications-count"] });
  };
  const read = useMutation({ mutationFn: markRead, onSuccess: refresh });
  const readAll = useMutation({ mutationFn: markAllRead, onSuccess: refresh });

  const unread = count.data ?? 0;

  return (
    <div className="relative">
      <button
        onClick={() => setOpen((o) => !o)}
        aria-label="Notifications"
        className="relative flex size-10 items-center justify-center rounded-xl border border-line bg-card text-muted transition hover:text-ink"
      >
        <Bell size={18} />
        {unread > 0 && (
          <span className="absolute -end-1 -top-1 flex min-w-5 items-center justify-center rounded-full bg-accent px-1 text-[11px] font-bold text-on-accent">
            {unread > 9 ? "9+" : unread}
          </span>
        )}
      </button>

      {open && (
        <>
          <div className="fixed inset-0 z-40" onClick={() => setOpen(false)} />
          <div className="absolute end-0 top-full z-50 mt-2 w-80 overflow-hidden rounded-2xl border border-line bg-card shadow-card">
            <div className="flex items-center justify-between border-b border-line px-4 py-3">
              <h3 className="font-semibold">Notifications</h3>
              <button
                onClick={() => readAll.mutate()}
                disabled={unread === 0 || readAll.isPending}
                className="inline-flex items-center gap-1 text-xs font-medium text-brand hover:underline disabled:opacity-50"
              >
                <CheckCheck size={14} /> Mark all read
              </button>
            </div>

            <ul className="max-h-80 divide-y divide-line overflow-y-auto">
              {list.isLoading ? (
                <li className="p-4 text-sm text-muted">Loading...</li>
              ) : (list.data ?? []).length === 0 ? (
                <li className="p-6 text-center text-sm text-muted">You're all caught up</li>
              ) : (
                list.data.map((n) => (
                  <li
                    key={n.id}
                    onClick={() => !n.read && read.mutate(n.id)}
                    className={`cursor-pointer px-4 py-3 transition hover:bg-elevated ${n.read ? "" : "bg-primary/5"}`}
                  >
                    <div className="flex items-start gap-2">
                      {!n.read && <span className="mt-1.5 size-2 shrink-0 rounded-full bg-accent" />}
                      <div className="min-w-0">
                        <p className="text-sm font-medium">{n.title}</p>
                        {n.message && <p className="mt-0.5 text-sm text-muted">{n.message}</p>}
                        {n.createdAt && <p className="mt-1 text-xs text-muted">{formatDateTime(n.createdAt)}</p>}
                      </div>
                    </div>
                  </li>
                ))
              )}
            </ul>
          </div>
        </>
      )}
    </div>
  );
}

export default NotificationBell;