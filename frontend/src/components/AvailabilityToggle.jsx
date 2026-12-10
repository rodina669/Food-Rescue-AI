import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { getProfile, updateProfile } from "../api/account";
import { getErrorMessage } from "../utils/errors";

function AvailabilityToggle() {
  const qc = useQueryClient();
  const profile = useQuery({ queryKey: ["profile"], queryFn: getProfile });

  const toggle = useMutation({
    mutationFn: (value) => updateProfile(profile.data, { isAvailable: value }),
    onSuccess: (u) => qc.setQueryData(["profile"], u),
  });

  const on = profile.data?.profile?.isAvailable ?? false;

  return (
    <div>
      <button
        type="button"
        role="switch"
        aria-checked={on}
        disabled={profile.isLoading || toggle.isPending}
        onClick={() => toggle.mutate(!on)}
        className="flex items-center gap-3 rounded-xl border border-line bg-card px-4 py-2 text-sm font-medium transition hover:bg-elevated disabled:opacity-60"
      >
        <span className={`relative h-6 w-11 rounded-full transition ${on ? "bg-primary" : "bg-elevated"}`}>
          <span
            className={`absolute top-0.5 size-5 rounded-full bg-white shadow transition-all ${on ? "start-[22px]" : "start-0.5"}`}
          />
        </span>
        {on ? "Available for deliveries" : "Unavailable"}
      </button>
      {toggle.isError && <p className="mt-2 text-sm text-red-500">{getErrorMessage(toggle.error)}</p>}
    </div>
  );
}

export default AvailabilityToggle;