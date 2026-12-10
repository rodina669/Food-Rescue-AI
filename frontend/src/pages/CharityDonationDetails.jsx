import { useParams, Link } from "react-router";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { AlertCircle, ArrowLeft, Check, Clock, HandHeart, Store, Timer, X } from "lucide-react";
import { approveRequest, declineRequest, getCharityDonation, requestDonation } from "../api/charity";
import { CATEGORIES } from "../utils/constants";
import { normalizeStatus } from "../utils/statuses";
import { getErrorMessage } from "../utils/errors";
import { formatDate, timeLeft } from "../utils/format";
import Card from "../components/Card";
import PageHeader from "../components/PageHeader";
import StatusBadge from "../components/StatusBadge";
import EmptyState from "../components/EmptyState";

function CharityDonationDetails() {
  const { id } = useParams();
  const queryClient = useQueryClient();

  const { data: donation, isLoading, isError } = useQuery({
    queryKey: ["charity-donation", id],
    queryFn: () => getCharityDonation(id),
  });

  const refresh = () => {
    queryClient.invalidateQueries({ queryKey: ["charity-requests"] });
    queryClient.invalidateQueries({ queryKey: ["charity-available"] });
    queryClient.invalidateQueries({ queryKey: ["charity-donation", id] });
  };

  const request = useMutation({ mutationFn: () => requestDonation(id), onSuccess: refresh });
  const approve = useMutation({ mutationFn: () => approveRequest(donation.myRequest.id), onSuccess: refresh });
  const decline = useMutation({ mutationFn: () => declineRequest(donation.myRequest.id), onSuccess: refresh });

  const busy = request.isPending || approve.isPending || decline.isPending;
  const error = request.error ?? approve.error ?? decline.error;

  const back = (
    <Link
      to="/charity/dashboard"
      className="mb-4 inline-flex items-center gap-2 text-sm font-medium text-muted hover:text-ink"
    >
      <ArrowLeft size={16} /> Back to donations
    </Link>
  );

  if (isLoading) {
    return (
      <div>
        {back}
        <div className="h-64 animate-pulse rounded-2xl bg-elevated" />
      </div>
    );
  }

  if (isError || !donation) {
    return (
      <div>
        {back}
        <Card>
          <EmptyState
            icon={AlertCircle}
            title="Donation not found"
            text="It may have been removed or taken by another charity."
          />
        </Card>
      </div>
    );
  }

  const Icon = (CATEGORIES[donation.category] ?? CATEGORIES.packaged).icon;
  const mine = donation.myRequest;
  const mineKey = normalizeStatus(mine?.requestStatus);
  const canRequest = !mine && normalizeStatus(donation.status) === "available";

  return (
    <div>
      {back}
      <PageHeader title={donation.title} subtitle={`Added ${formatDate(donation.createdAt)}`} />

      <Card className="max-w-2xl p-6">
        <div className="mb-6 flex items-center justify-between">
          <div className="flex size-12 items-center justify-center rounded-xl bg-primary/15 text-brand">
            <Icon size={24} />
          </div>
          <StatusBadge status={donation.status} />
        </div>

        <dl className="grid gap-5 sm:grid-cols-2">
          <div>
            <dt className="text-xs font-semibold uppercase tracking-wide text-muted">Quantity</dt>
            <dd className="mt-1 font-medium">
              {donation.quantity} {donation.unit}
            </dd>
          </div>
          <div>
            <dt className="text-xs font-semibold uppercase tracking-wide text-muted">Restaurant</dt>
            <dd className="mt-1 flex items-center gap-2 font-medium">
              <Store size={16} className="text-muted" /> {donation.restaurant?.name}
            </dd>
          </div>
          <div>
            <dt className="text-xs font-semibold uppercase tracking-wide text-muted">Expires</dt>
            <dd className="mt-1 flex items-center gap-2 font-medium">
              <Clock size={16} className="text-muted" /> {timeLeft(donation.expiryTime)}
            </dd>
          </div>
          <div>
            <dt className="text-xs font-semibold uppercase tracking-wide text-muted">Shelf life</dt>
            <dd className="mt-1 flex items-center gap-2 font-medium">
              <Timer size={16} className="text-muted" /> {donation.shelfLifeHours} hours
            </dd>
          </div>
        </dl>

        <div className="mt-6 border-t border-line pt-5">
          {mineKey === "pending" ? (
            <div>
              <p className="mb-3 text-sm text-muted">This restaurant suggested the donation to your charity.</p>
              <div className="flex gap-3">
                <button
                  onClick={() => decline.mutate()}
                  disabled={busy}
                  className="inline-flex items-center gap-2 rounded-xl border border-line px-5 py-2.5 text-sm font-semibold text-muted transition hover:bg-elevated hover:text-ink disabled:opacity-60"
                >
                  <X size={16} /> {decline.isPending ? "Rejecting..." : "Reject"}
                </button>
                <button
                  onClick={() => approve.mutate()}
                  disabled={busy}
                  className="inline-flex items-center gap-2 rounded-xl bg-primary px-5 py-2.5 text-sm font-semibold text-on-primary shadow-md transition hover:bg-primary-dark disabled:opacity-60"
                >
                  <Check size={16} /> {approve.isPending ? "Accepting..." : "Accept"}
                </button>
              </div>
            </div>
          ) : mineKey === "accepted" ? (
            <p className="text-sm text-muted">
              You accepted this donation.{" "}
              <Link to="/charity/requests" className="font-medium text-brand hover:underline">
                Track the delivery
              </Link>
            </p>
          ) : mine ? (
            <p className="text-sm text-muted">You didn't take this donation.</p>
          ) : canRequest ? (
            <button
              onClick={() => request.mutate()}
              disabled={busy}
              className="inline-flex items-center gap-2 rounded-xl bg-primary px-5 py-2.5 text-sm font-semibold text-on-primary shadow-md transition hover:bg-primary-dark disabled:opacity-60"
            >
              <HandHeart size={18} />
              {request.isPending ? "Sending request..." : "Request Pickup"}
            </button>
          ) : (
            <p className="text-sm text-muted">This donation is no longer available.</p>
          )}

          {error && <p className="mt-3 text-sm text-red-500">{getErrorMessage(error)}</p>}
        </div>
      </Card>
    </div>
  );
}

export default CharityDonationDetails;