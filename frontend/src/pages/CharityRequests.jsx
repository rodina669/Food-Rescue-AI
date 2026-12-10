import { useNavigate } from "react-router";
import { AlertCircle, ClipboardList, Clock, Store } from "lucide-react";
import useCharityDonations from "../hooks/useCharityDonations";
import { timeLeft } from "../utils/format";
import { normalizeStatus } from "../utils/statuses";
import Card from "../components/Card";
import PageHeader from "../components/PageHeader";
import StatusBadge from "../components/StatusBadge";
import EmptyState from "../components/EmptyState";
import DeliveryProgress from "../components/DeliveryProgress";



function CharityRequests() {
  const navigate = useNavigate();
  const { mine, isLoading, isError } = useCharityDonations();

  const active = mine.filter(
    (d) => normalizeStatus(d.requestStatus) === "accepted" && normalizeStatus(d.donationStatus) !== "delivered"
  );

  return (
    <div>
      <PageHeader title="My Requests" subtitle="Track your pickup requests until they arrive" />

      <Card className="overflow-hidden">
        {isLoading ? (
          <div className="space-y-3 p-5">
            {[...Array(3)].map((_, i) => (
              <div key={i} className="h-24 animate-pulse rounded-xl bg-elevated" />
            ))}
          </div>
        ) : isError ? (
          <EmptyState icon={AlertCircle} title="Couldn't load requests" text="Please refresh the page and try again." />
        ) : active.length === 0 ? (
          <EmptyState
            icon={ClipboardList}
            title="No active requests"
            text="Request a donation and you'll be able to follow it here."
          />
        ) : (
          <ul className="divide-y divide-line">
            {active.map((d) => (
              <li
                key={d.id}
                onClick={() => navigate(`/charity/donations/${d.donationId}`)}
                className="cursor-pointer space-y-4 p-5 transition hover:bg-elevated"
              >
                <div className="flex items-start justify-between gap-3">
                  <div>
                    <p className="font-semibold">{d.title}</p>
                    <p className="mt-1 text-sm text-muted">
                      {d.quantity} {d.unit}
                    </p>
                  </div>
                  <StatusBadge status={d.status} />
                </div>

                <div className="flex flex-wrap gap-x-6 gap-y-1 text-sm text-muted">
                  <span className="flex items-center gap-2">
                    <Store size={15} /> {d.restaurant?.name}
                  </span>
                  <span className="flex items-center gap-2">
                    <Clock size={15} /> {timeLeft(d.expiryTime)}
                  </span>
                </div>

                <DeliveryProgress status={d.progress} />
              </li>
            ))}
          </ul>
        )}
      </Card>
    </div>
  );
}

export default CharityRequests;