import { useQuery } from "@tanstack/react-query";
import { useParams, Link } from "react-router";
import {
  ArrowLeft, Hash, Boxes, Clock3, CalendarPlus, StickyNote, Building2, MapPin, Check, SearchX,
} from "lucide-react";
import { getDonation } from "../api/donations";
import { CATEGORIES, DONATION_FLOW } from "../utils/constants";
import { normalizeStatus } from "../utils/statuses";
import { formatDateTime, timeLeft } from "../utils/format";
import Card from "../components/Card";
import StatusBadge from "../components/StatusBadge";
import EmptyState from "../components/EmptyState";
import ButtonLink from "../components/ButtonLink";

function Info({ icon: Icon, label, children }) {
  return (
    <div className="flex items-start gap-3 rounded-xl bg-elevated p-4">
      <div className="flex size-10 shrink-0 items-center justify-center rounded-lg bg-card text-brand shadow-sm">
        <Icon size={18} />
      </div>
      <div className="min-w-0">
        <p className="text-xs font-medium uppercase tracking-wide text-muted">{label}</p>
        <div className="mt-0.5 font-semibold">{children}</div>
      </div>
    </div>
  );
}

function Timeline({ status }) {
  const key = normalizeStatus(status);
  const current = DONATION_FLOW.findIndex((s) => s.key === key);
  const finished = key === "delivered";
  return (
    <ol className="space-y-0">
      {DONATION_FLOW.map((s, i) => {
        const done = i < current;
        const active = i === current;
        return (
          <li key={s.key} className="flex gap-4">
            <div className="flex flex-col items-center">
              <span
                className={`flex size-8 items-center justify-center rounded-full text-sm font-bold ${
                  done || (active && finished)
                    ? "bg-primary text-on-primary"
                    : active
                    ? "bg-accent text-on-accent ring-4 ring-accent/25"
                    : "bg-elevated text-muted"
                }`}
              >
                {done || (active && finished) ? <Check size={16} /> : i + 1}
              </span>
              {i < DONATION_FLOW.length - 1 && (
                <span className={`my-1 w-0.5 flex-1 ${done ? "bg-primary" : "bg-line"}`} style={{ minHeight: 28 }} />
              )}
            </div>
            <div className="pb-5">
              <p className={`font-semibold ${i > current ? "text-muted" : ""}`}>{s.label}</p>
              {active && <p className="text-sm text-muted">Current status</p>}
            </div>
          </li>
        );
      })}
    </ol>
  );
}

function DonationDetails() {
  const { id } = useParams();
  const { data: d, isLoading, isError } = useQuery({
    queryKey: ["donation", id],
    queryFn: () => getDonation(id),
    retry: false,
  });

  const back = (
    <Link to="/restaurant/donations" className="mb-5 inline-flex items-center gap-2 text-sm font-medium text-muted transition hover:text-brand">
      <ArrowLeft size={18} /> Back to donations
    </Link>
  );

  if (isLoading) {
    return (
      <div>
        {back}
        <div className="grid gap-6 xl:grid-cols-3">
          <div className="h-80 animate-pulse rounded-2xl bg-card xl:col-span-2" />
          <div className="h-80 animate-pulse rounded-2xl bg-card" />
        </div>
      </div>
    );
  }

  if (isError) {
    return (
      <div>
        {back}
        <Card>
          <EmptyState
            icon={SearchX}
            title="Donation not found"
            text="It may have been removed, or the link is incorrect."
            action={<ButtonLink to="/restaurant/donations">Go to my donations</ButtonLink>}
          />
        </Card>
      </div>
    );
  }

  const category = CATEGORIES[d.category] ?? CATEGORIES.packaged;
  const CategoryIcon = category.icon;

  return (
    <div>
      {back}

      {/* Header */}
      <Card className="mb-6 flex flex-col gap-4 p-5 sm:flex-row sm:items-center md:p-6">
        <div className="flex size-16 shrink-0 items-center justify-center rounded-2xl bg-gradient-to-br from-primary/25 to-secondary/25 text-brand">
          <CategoryIcon size={30} />
        </div>
        <div className="min-w-0 flex-1">
          <h1 className="text-2xl font-bold tracking-tight">{d.title}</h1>
          <p className="text-sm text-muted">{category.label}</p>
        </div>
        <StatusBadge status={d.status} />
      </Card>

      <div className="grid gap-6 xl:grid-cols-3">
        <div className="space-y-6 xl:col-span-2">
          <Card className="p-5 md:p-6">
            <h2 className="mb-4 text-lg font-semibold">Donation details</h2>
            <div className="grid gap-3 sm:grid-cols-2">
              <Info icon={Hash} label="Donation ID">#{d.id}</Info>
              <Info icon={Boxes} label="Quantity">{d.quantity} {d.unit}</Info>
              <Info icon={CalendarPlus} label="Created">{formatDateTime(d.createdAt)}</Info>
              <Info icon={Clock3} label="Best before">
                {formatDateTime(d.expiryTime)}
                <span className="block text-xs font-medium text-accent">{timeLeft(d.expiryTime)}</span>
              </Info>
            </div>
            {d.notes && (
              <div className="mt-3">
                <Info icon={StickyNote} label="Notes">
                  <span className="font-medium">{d.notes}</span>
                </Info>
              </div>
            )}
          </Card>

          <Card className="p-5 md:p-6">
            <h2 className="mb-4 text-lg font-semibold">Assigned charity</h2>
            {d.charity ? (
              <div className="flex items-center gap-4">
                <div className="flex size-14 shrink-0 items-center justify-center rounded-2xl bg-primary/15 text-brand">
                  <Building2 size={26} />
                </div>
                <div>
                  <p className="text-lg font-semibold">{d.charity.name}</p>
                  <p className="flex items-center gap-1 text-sm text-muted">
                    <MapPin size={14} /> {d.charity.distanceKm} km away
                  </p>
                </div>
              </div>
            ) : (
              <p className="text-muted">No charity has been assigned to this donation yet.</p>
            )}
          </Card>
        </div>

        <Card className="h-fit p-5 md:p-6">
          <h2 className="mb-5 text-lg font-semibold">Progress</h2>
          <Timeline status={d.status} />
        </Card>
      </div>
    </div>
  );
}

export default DonationDetails;