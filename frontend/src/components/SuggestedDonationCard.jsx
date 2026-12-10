import { useMutation, useQueryClient } from "@tanstack/react-query";
import { Check, Clock, Sparkles, Store, X } from "lucide-react";
import { approveRequest, declineRequest } from "../api/charity";
import { getErrorMessage } from "../utils/errors";
import { timeLeft } from "../utils/format";
import Card from "./Card";

function SuggestedDonationCard({ request }) {
  const queryClient = useQueryClient();

  const respond = useMutation({
    mutationFn: (accept) => (accept ? approveRequest(request.id) : declineRequest(request.id)),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["charity-requests"] });
      queryClient.invalidateQueries({ queryKey: ["charity-available"] });
      queryClient.invalidateQueries({ queryKey: ["charity-donation"] });
    },
  });

  const accepting = respond.isPending && respond.variables === true;
  const rejecting = respond.isPending && respond.variables === false;

  return (
    <Card className="flex flex-col border-accent/50 p-5">
      <span className="mb-4 inline-flex w-fit items-center gap-1.5 rounded-full bg-accent/20 px-3 py-1 text-xs font-semibold text-[#9A5A1F] dark:text-accent">
        <Sparkles size={13} /> Suggested for you
      </span>

      <h3 className="font-semibold">{request.title}</h3>
      <p className="mt-1 text-sm text-muted">
        {request.quantity} {request.unit}
      </p>

      <div className="mt-4 space-y-2 text-sm text-muted">
        <p className="flex items-center gap-2">
          <Store size={15} /> {request.restaurant?.name}
        </p>
        <p className="flex items-center gap-2">
          <Clock size={15} /> {timeLeft(request.expiryTime)}
        </p>
      </div>

      <div className="mt-5 flex gap-3">
        <button
          onClick={() => respond.mutate(false)}
          disabled={respond.isPending}
          className="flex flex-1 items-center justify-center gap-2 rounded-xl border border-line px-4 py-2.5 text-sm font-semibold text-muted transition hover:bg-elevated hover:text-ink disabled:opacity-60"
        >
          <X size={16} /> {rejecting ? "Rejecting..." : "Reject"}
        </button>
        <button
          onClick={() => respond.mutate(true)}
          disabled={respond.isPending}
          className="flex flex-1 items-center justify-center gap-2 rounded-xl bg-primary px-4 py-2.5 text-sm font-semibold text-on-primary shadow-md transition hover:bg-primary-dark disabled:opacity-60"
        >
          <Check size={16} /> {accepting ? "Accepting..." : "Accept"}
        </button>
      </div>

      {respond.isError && (
        <p className="mt-3 text-sm text-red-500">{getErrorMessage(respond.error)}</p>
      )}
    </Card>
  );
}

export default SuggestedDonationCard;