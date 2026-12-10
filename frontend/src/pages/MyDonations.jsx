import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { useNavigate } from "react-router";
import { Plus, Search, Building2, ChevronRight, PackageOpen, AlertCircle } from "lucide-react";
import { getDonations } from "../api/donations";
import { CATEGORIES, STATUSES } from "../utils/constants";
import { formatDate, timeLeft } from "../utils/format";
import Card from "../components/Card";
import PageHeader from "../components/PageHeader";
import Input from "../components/Input";
import StatusBadge from "../components/StatusBadge";
import ButtonLink from "../components/ButtonLink";
import EmptyState from "../components/EmptyState";
import { normalizeStatus } from "../utils/statuses";

const tabs = [{ key: "all", label: "All" }, ...STATUSES];

const categoryIcon = (category) => (CATEGORIES[category] ?? CATEGORIES.packaged).icon;

function MyDonations() {
  const navigate = useNavigate();
  const [status, setStatus] = useState("all");
  const [search, setSearch] = useState("");

  const { data = [], isLoading, isError } = useQuery({
    queryKey: ["donations"],
    queryFn: () => getDonations(),
  });

const count = (key) =>
  key === "all" ? data.length : data.filter((d) => normalizeStatus(d.status) === key).length;

  const q = search.trim().toLowerCase();
  const filtered = data.filter(
    (d) =>
      (status === "all" || normalizeStatus(d.status) === status) &&
      (!q || d.title.toLowerCase().includes(q) || d.charity?.name.toLowerCase().includes(q))
  );

  return (
    <div>
      <PageHeader
        title="My Donations"
        subtitle="Track every donation from pending to completed"
        action={
          <ButtonLink to="/restaurant/donations/new" variant="accent">
            <Plus size={18} /> Add Donation
          </ButtonLink>
        }
      />

      {/* Filters */}
      <div className="mb-5 flex flex-col gap-4 lg:flex-row lg:items-center lg:justify-between">
        <div className="-mx-4 flex gap-2 overflow-x-auto px-4 pb-1 lg:mx-0 lg:px-0">
          {tabs.map((t) => (
            <button
              key={t.key}
              onClick={() => setStatus(t.key)}
              className={`flex shrink-0 items-center gap-2 rounded-full px-4 py-2 text-sm font-medium transition ${
                status === t.key
                  ? "bg-primary text-on-primary shadow-md"
                  : "border border-line bg-card text-muted hover:text-ink"
              }`}
            >
              {t.label}
              <span className={`rounded-full px-2 text-xs ${status === t.key ? "bg-black/15" : "bg-elevated"}`}>
                {count(t.key)}
              </span>
            </button>
          ))}
        </div>
        <div className="lg:w-72">
          <Input
            icon={Search}
            placeholder="Search by food or charity"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
          />
        </div>
      </div>

      <Card className="overflow-hidden">
        {isLoading ? (
          <div className="space-y-3 p-5">
            {[...Array(5)].map((_, i) => <div key={i} className="h-16 animate-pulse rounded-xl bg-elevated" />)}
          </div>
        ) : isError ? (
          <EmptyState icon={AlertCircle} title="Couldn't load donations" text="Please refresh the page and try again." />
        ) : filtered.length === 0 ? (
          <EmptyState
            icon={PackageOpen}
            title="No donations found"
            text={data.length === 0 ? "You haven't added any donations yet." : "Try a different filter or search."}
            action={data.length === 0 && <ButtonLink to="/restaurant/donations/new">Add your first donation</ButtonLink>}
          />
        ) : (
          <>
            {/* Desktop table */}
            <table className="hidden w-full text-sm md:table">
              <thead className="bg-elevated text-start text-xs uppercase tracking-wide text-muted">
                <tr>
                  <th className="px-5 py-3 text-start font-semibold">Donation</th>
                  <th className="px-5 py-3 text-start font-semibold">Quantity</th>
                  <th className="px-5 py-3 text-start font-semibold">Charity</th>
                  <th className="px-5 py-3 text-start font-semibold">Expires</th>
                  <th className="px-5 py-3 text-start font-semibold">Status</th>
                  <th className="w-10" />
                </tr>
              </thead>
              <tbody className="divide-y divide-line">
                {filtered.map((d) => {
                  const Icon = categoryIcon(d.category);
                  return (
                    <tr
                      key={d.id}
                      onClick={() => navigate(`/restaurant/donations/${d.id}`)}
                      className="cursor-pointer transition hover:bg-elevated"
                    >
                      <td className="px-5 py-4">
                        <div className="flex items-center gap-3">
                          <div className="flex size-10 shrink-0 items-center justify-center rounded-xl bg-primary/15 text-brand">
                            <Icon size={20} />
                          </div>
                          <div>
                            <p className="font-medium">{d.title}</p>
                            <p className="text-xs text-muted">Added {formatDate(d.createdAt)}</p>
                          </div>
                        </div>
                      </td>
                      <td className="px-5 py-4">{d.quantity} {d.unit}</td>
                      <td className="px-5 py-4">
                        {d.charity ? (
                          <span className="flex items-center gap-1.5"><Building2 size={14} className="text-muted" />{d.charity.name}</span>
                        ) : (
                          <span className="text-muted">Not assigned</span>
                        )}
                      </td>
                      <td className="px-5 py-4 text-muted">{timeLeft(d.expiryTime)}</td>
                      <td className="px-5 py-4"><StatusBadge status={d.status} /></td>
                      <td className="pe-4 text-muted"><ChevronRight size={18} /></td>
                    </tr>
                  );
                })}
              </tbody>
            </table>

            {/* Mobile cards */}
            <ul className="divide-y divide-line md:hidden">
              {filtered.map((d) => {
                const Icon = categoryIcon(d.category);
                return (
                  <li key={d.id}>
                    <button
                      onClick={() => navigate(`/restaurant/donations/${d.id}`)}
                      className="flex w-full items-center gap-3 p-4 text-start transition hover:bg-elevated"
                    >
                      <div className="flex size-11 shrink-0 items-center justify-center rounded-xl bg-primary/15 text-brand">
                        <Icon size={20} />
                      </div>
                      <div className="min-w-0 flex-1">
                        <p className="truncate font-medium">{d.title}</p>
                        <p className="truncate text-sm text-muted">
                          {d.quantity} {d.unit} · {d.charity?.name ?? "Not assigned"}
                        </p>
                        <p className="text-xs text-muted">{timeLeft(d.expiryTime)}</p>
                      </div>
                      <StatusBadge status={d.status} />
                    </button>
                  </li>
                );
              })}
            </ul>
          </>
        )}
      </Card>
    </div>
  );
}

export default MyDonations;