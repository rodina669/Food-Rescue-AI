import { useQuery } from "@tanstack/react-query";
import { Link } from "react-router";
import {
  HeartHandshake, Soup, Clock3, CheckCircle2, Plus, Sparkles, ArrowUpRight, PackageOpen, Building2,
} from "lucide-react";
import { getStats, getPredictions } from "../api/restaurant";
import { getDonations } from "../api/donations";
import { formatDate, formatDay } from "../utils/format";
import Card from "../components/Card";
import StatCard from "../components/StatCard";
import StatusBadge from "../components/StatusBadge";

function Dashboard() {
  const stats = useQuery({ queryKey: ["stats"], queryFn: getStats });
  const donations = useQuery({ queryKey: ["donations"], queryFn: () => getDonations() });
  const predictions = useQuery({ queryKey: ["predictions"], queryFn: getPredictions });

  const s = stats.data;
  const recent = donations.data?.slice(0, 5) ?? [];
  const forecast = (predictions.data ?? []).slice(-7);
  const max = Math.max(...forecast.map((p) => p.surplus ?? 0), 1);

  return (
    <div className="space-y-6">
      {/* Hero */}
      <section className="relative overflow-hidden rounded-3xl bg-gradient-to-br from-[#245C45] to-[#163D2E] p-6 text-white shadow-card md:p-8">
        <div className="absolute -end-12 -top-12 size-56 rounded-full bg-white/10 blur-2xl" />
        <div className="absolute -bottom-16 end-1/3 size-40 rounded-full bg-accent/20 blur-3xl" />
        <div className="relative max-w-xl">
          <p className="mb-3 inline-flex items-center gap-2 rounded-full bg-white/15 px-3 py-1 text-xs font-medium">
            <Sparkles size={14} /> Zero-waste kitchen
          </p>
          <h1 className="text-2xl font-bold leading-tight md:text-3xl">
            Turn today's surplus into meals for people in need
          </h1>
          <p className="mt-2 text-sm text-white/75 md:text-base">
            Add a donation and we'll suggest the best-matched charities near you.
          </p>
          <Link
            to="/restaurant/donations/new"
            className="mt-5 inline-flex items-center gap-2 rounded-xl bg-accent px-5 py-2.5 font-semibold text-on-accent shadow-lg shadow-black/20 transition hover:bg-accent-dark"
          >
            <Plus size={18} /> Add Donation
          </Link>
        </div>
      </section>

      {/* Stats */}
      <section className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <StatCard label="Total Donations" value={s?.totalDonations} icon={HeartHandshake} loading={stats.isLoading} />
        <StatCard label="Meals Donated" value={s?.totalMeals} icon={Soup} tone="sage" loading={stats.isLoading} />
        <StatCard label="Active Donations" value={s?.activeDonations} icon={Clock3} tone="orange" loading={stats.isLoading} />
        <StatCard label="Delivered" value={s?.deliveredDonations} icon={CheckCircle2} loading={stats.isLoading} />
      </section>

      <section className="grid grid-cols-1 gap-6 xl:grid-cols-3">
        {/* Recent donations */}
        <Card className="p-5 xl:col-span-2">
          <div className="mb-4 flex items-center justify-between">
            <h2 className="text-lg font-semibold">Recent Donations</h2>
            <Link to="/restaurant/donations" className="inline-flex items-center gap-1 text-sm font-medium text-brand hover:underline">
              View all <ArrowUpRight size={16} />
            </Link>
          </div>

          {donations.isLoading ? (
            <div className="space-y-3">
              {[...Array(4)].map((_, i) => <div key={i} className="h-16 animate-pulse rounded-xl bg-elevated" />)}
            </div>
          ) : recent.length === 0 ? (
            <div className="flex flex-col items-center gap-2 py-10 text-muted">
              <PackageOpen size={36} />
              <p>No donations yet</p>
            </div>
          ) : (
            <ul className="divide-y divide-line">
              {recent.map((d) => (
                <li key={d.id}>
                  <Link to={`/restaurant/donations/${d.id}`} className="-mx-2 flex items-center gap-4 rounded-xl px-2 py-3 transition hover:bg-elevated">
                    <div className="flex size-11 shrink-0 items-center justify-center rounded-xl bg-primary/15 text-brand">
                      <Soup size={20} />
                    </div>
                    <div className="min-w-0 flex-1">
                      <p className="truncate font-medium">{d.title}</p>
                      <p className="flex items-center gap-1.5 truncate text-sm text-muted">
                        <Building2 size={14} className="shrink-0" />
                        {d.charity?.name ?? "Waiting for a charity"} · {d.quantity} {d.unit}
                      </p>
                    </div>
                    <div className="flex flex-col items-end gap-1">
                      <StatusBadge status={d.status} />
                      <span className="text-xs text-muted">{formatDate(d.createdAt)}</span>
                    </div>
                  </Link>
                </li>
              ))}
            </ul>
          )}
        </Card>

        {/* Forecast */}
        <Card className="p-5">
          <div className="mb-1 flex items-center justify-between">
            <h2 className="text-lg font-semibold">Surplus Forecast</h2>
            <Link to="/restaurant/predictions" className="text-sm font-medium text-brand hover:underline">Details</Link>
          </div>
          <p className="text-sm text-muted">Your latest predictions</p>

          {predictions.isLoading ? (
            <div className="mt-6 h-40 animate-pulse rounded-xl bg-elevated" />
          ) : forecast.length === 0 ? (
            <div className="mt-6 flex h-40 flex-col items-center justify-center gap-2 text-center text-sm text-muted">
              <Sparkles size={28} />
              <p>No predictions yet</p>
              <Link to="/restaurant/predictions" className="font-medium text-brand hover:underline">Make one</Link>
            </div>
          ) : (
            <div className="mt-6 flex h-44 items-end gap-2">
              {forecast.map((p, i) => (
                <div key={p.id ?? i} className="flex flex-1 flex-col items-center justify-end gap-1.5">
                  <span className="text-xs font-medium text-muted">{p.surplus ?? "—"}</span>
                  <div
                    className="w-full rounded-t-lg bg-gradient-to-t from-primary to-secondary transition-all"
                    style={{ height: `${((p.surplus ?? 0) / max) * 110}px` }}
                  />
                  <span className="text-xs text-muted">{formatDay(p.date)}</span>
                </div>
              ))}
            </div>
          )}
        </Card>
      </section>
    </div>
  );
}

export default Dashboard;