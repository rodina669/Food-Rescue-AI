import { useNavigate } from "react-router";
import { AlertCircle, History, Store } from "lucide-react";
import useCharityDonations from "../hooks/useCharityDonations";
import { formatDate } from "../utils/format";
import { normalizeStatus } from "../utils/statuses";
import Card from "../components/Card";
import PageHeader from "../components/PageHeader";
import StatusBadge from "../components/StatusBadge";
import EmptyState from "../components/EmptyState";

function CharityHistory() {
  const navigate = useNavigate();
  const { mine, isLoading, isError } = useCharityDonations();

  const completed = mine.filter(
    (d) => normalizeStatus(d.requestStatus) === "accepted" && normalizeStatus(d.donationStatus) === "delivered"
  );

  return (
    <div>
      <PageHeader title="Donation History" subtitle="Donations your charity has received" />

      <Card className="overflow-hidden">
        {isLoading ? (
          <div className="space-y-3 p-5">
            {[...Array(3)].map((_, i) => (
              <div key={i} className="h-16 animate-pulse rounded-xl bg-elevated" />
            ))}
          </div>
        ) : isError ? (
          <EmptyState icon={AlertCircle} title="Couldn't load history" text="Please refresh the page and try again." />
        ) : completed.length === 0 ? (
          <EmptyState
            icon={History}
            title="No history yet"
            text="Completed donations will appear here."
          />
        ) : (
          <ul className="divide-y divide-line">
            {completed.map((d) => (
              <li
                key={d.id}
                onClick={() => navigate(`/charity/donations/${d.donationId}`)}
                className="flex cursor-pointer items-center justify-between gap-3 p-5 transition hover:bg-elevated"
              >
                <div className="min-w-0">
                  <p className="truncate font-medium">{d.title}</p>
                  <p className="mt-1 flex flex-wrap items-center gap-x-4 text-sm text-muted">
                    <span>{d.quantity} {d.unit}</span>
                    <span className="flex items-center gap-1.5">
                      <Store size={14} /> {d.restaurant?.name}
                    </span>
                    <span>{formatDate(d.createdAt)}</span>
                  </p>
                </div>
                <StatusBadge status={d.status} />
              </li>
            ))}
          </ul>
        )}
      </Card>
    </div>
  );
}

export default CharityHistory;