import { useQuery } from "@tanstack/react-query";
import { useNavigate } from "react-router";
import { AlertCircle, Clock, PackageOpen, Store } from "lucide-react";
import { getAvailableDonations } from "../api/charity";
import useCharityDonations from "../hooks/useCharityDonations";
import { CATEGORIES } from "../utils/constants";
import { normalizeStatus } from "../utils/statuses";
import { timeLeft } from "../utils/format";
import Card from "../components/Card";
import PageHeader from "../components/PageHeader";
import StatusBadge from "../components/StatusBadge";
import EmptyState from "../components/EmptyState";
import SuggestedDonationCard from "../components/SuggestedDonationCard";

const categoryIcon = (category) => (CATEGORIES[category] ?? CATEGORIES.packaged).icon;

function CharityDashboard() {
  const navigate = useNavigate();

  const availableQuery = useQuery({ queryKey: ["charity-available"], queryFn: getAvailableDonations });
  const requests = useCharityDonations();

  const available = availableQuery.data ?? [];
  const suggested = requests.mine.filter((r) => normalizeStatus(r.requestStatus) === "pending");

  const isLoading = availableQuery.isLoading || requests.isLoading;
  const isError = availableQuery.isError || requests.isError;

  return (
    <div>
      <PageHeader
        title="Donations"
        subtitle="Review suggested matches and browse open donations"
      />

      {isLoading ? (
        <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
          {[...Array(3)].map((_, i) => (
            <div key={i} className="h-44 animate-pulse rounded-2xl bg-elevated" />
          ))}
        </div>
      ) : isError ? (
        <Card>
          <EmptyState
            icon={AlertCircle}
            title="Couldn't load donations"
            text="Please refresh the page and try again."
          />
        </Card>
      ) : (
        <div className="space-y-8">
          {suggested.length > 0 && (
            <section>
              <h2 className="mb-3 text-lg font-semibold">Suggested for you</h2>
              <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
                {suggested.map((r) => (
                  <SuggestedDonationCard key={r.id} request={r} />
                ))}
              </div>
            </section>
          )}

          <section>
            <h2 className="mb-3 text-lg font-semibold">Available donations</h2>
            {available.length === 0 ? (
              <Card>
                <EmptyState
                  icon={PackageOpen}
                  title="No donations available"
                  text="New donations will show up here as restaurants add them."
                />
              </Card>
            ) : (
              <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
                {available.map((d) => {
                  const Icon = categoryIcon(d.category);
                  return (
                    <Card
                      key={d.id}
                      onClick={() => navigate(`/charity/donations/${d.id}`)}
                      className="flex cursor-pointer flex-col p-5 transition hover:-translate-y-0.5 hover:border-primary"
                    >
                      <div className="mb-4 flex items-start justify-between gap-3">
                        <div className="flex size-11 items-center justify-center rounded-xl bg-primary/15 text-brand">
                          <Icon size={20} />
                        </div>
                        <StatusBadge status={d.status} />
                      </div>

                      <h3 className="font-semibold">{d.title}</h3>
                      <p className="mt-1 text-sm text-muted">
                        {d.quantity} {d.unit}
                      </p>

                      <div className="mt-4 space-y-2 text-sm text-muted">
                        <p className="flex items-center gap-2">
                          <Store size={15} /> {d.restaurant?.name}
                        </p>
                        <p className="flex items-center gap-2">
                          <Clock size={15} /> {timeLeft(d.expiryTime)}
                        </p>
                      </div>
                    </Card>
                  );
                })}
              </div>
            )}
          </section>
        </div>
      )}
    </div>
  );
}

export default CharityDashboard;