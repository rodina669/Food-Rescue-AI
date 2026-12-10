import { useState } from "react";
import { useForm } from "react-hook-form";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import {
  Send, Sparkles, MapPin, Building2, CheckCircle2, Clock3, Lightbulb, Plus, Check, AlertCircle,
} from "lucide-react";
import { createDonation, getSuggestedCharities, assignCharity } from "../api/donations";
import { CATEGORIES } from "../utils/constants";
import { formatDateTime } from "../utils/format";
import { getErrorMessage } from "../utils/errors";
import Card from "../components/Card";
import PageHeader from "../components/PageHeader";
import Input from "../components/Input";
import Select from "../components/Select";
import Button from "../components/Button";
import ButtonLink from "../components/ButtonLink";

const steps = ["Donation details", "Choose a charity", "Done"];

function Stepper({ current }) {
  return (
    <ol className="mb-6 flex items-center gap-2 sm:gap-4">
      {steps.map((label, i) => (
        <li key={label} className="flex flex-1 items-center gap-2 sm:gap-3">
          <span
            className={`flex size-8 shrink-0 items-center justify-center rounded-full text-sm font-bold transition ${
              i < current
                ? "bg-primary text-on-primary"
                : i === current
                ? "bg-accent text-on-accent shadow-md"
                : "bg-elevated text-muted"
            }`}
          >
            {i < current ? <Check size={16} /> : i + 1}
          </span>
          <span className={`hidden text-sm font-medium sm:block ${i <= current ? "text-ink" : "text-muted"}`}>
            {label}
          </span>
          {i < steps.length - 1 && <span className="h-px flex-1 bg-line" />}
        </li>
      ))}
    </ol>
  );
}

function DonationSummary({ donation }) {
  const category = CATEGORIES[donation.category] ?? CATEGORIES.packaged;
  const Icon = category.icon;
  return (
    <Card className="h-fit p-5">
      <div className="mb-4 flex items-center gap-3">
        <div className="flex size-12 items-center justify-center rounded-xl bg-primary/15 text-brand">
          <Icon size={24} />
        </div>
        <div className="min-w-0">
          <p className="truncate font-semibold">{category.label}</p>
          <p className="text-sm text-muted">Donation #{donation.id}</p>
        </div>
      </div>
      <dl className="space-y-3 text-sm">
        <div className="flex justify-between gap-4">
          <dt className="text-muted">Quantity</dt>
          <dd className="font-medium">{donation.quantity} meals</dd>
        </div>
        <div className="flex justify-between gap-4">
          <dt className="text-muted">Shelf life</dt>
          <dd className="font-medium">{donation.shelfLifeHours} hours</dd>
        </div>
        <div className="flex justify-between gap-4">
          <dt className="text-muted">Expires</dt>
          <dd className="font-medium">{formatDateTime(donation.expiryTime)}</dd>
        </div>
      </dl>
    </Card>
  );
}

function AddDonation() {
  const qc = useQueryClient();
  const [donation, setDonation] = useState(null);
  const {
    register,
    handleSubmit,
    reset,
    formState: { errors },
  } = useForm({ defaultValues: { category: "cooked", shelfLifeHours: 6 } });

  const refresh = () => {
    qc.invalidateQueries({ queryKey: ["donations"] });
    qc.invalidateQueries({ queryKey: ["stats"] });
  };

  const create = useMutation({
    mutationFn: createDonation,
    onSuccess: (d) => {
      setDonation(d);
      refresh();
    },
  });

  const suggestions = useQuery({
    queryKey: ["suggested", donation?.id],
    queryFn: () => getSuggestedCharities({ donationId: donation.id }),
    enabled: !!donation && !donation.charity,
  });

  const assign = useMutation({
    mutationFn: ({ charityId }) => assignCharity(donation.id, charityId),
    onSuccess: (d) => {
      setDonation(d);
      refresh();
      qc.invalidateQueries({ queryKey: ["donation", String(d.id)] });
    },
  });

  const onSubmit = (v) =>
    create.mutate({
      category: v.category,
      quantity: v.quantity,
      shelfLifeHours: v.shelfLifeHours,
    });

  const startOver = () => {
    setDonation(null);
    reset();
    create.reset();
    assign.reset();
  };

  const step = !donation ? 0 : donation.charity ? 2 : 1;

  return (
    <div>
      <PageHeader title="Add Donation" subtitle="Share your surplus food and get matched with a charity" />
      <Stepper current={step} />

      {/* Step 1: Form */}
      {step === 0 && (
        <div className="grid gap-6 xl:grid-cols-3">
          <Card className="p-5 md:p-6 xl:col-span-2">
            <form onSubmit={handleSubmit(onSubmit)} className="space-y-5" noValidate>
              <Select id="category" label="Food category" {...register("category")}>
                {Object.entries(CATEGORIES).map(([key, c]) => (
                  <option key={key} value={key}>{c.label}</option>
                ))}
              </Select>

              <div className="grid gap-5 sm:grid-cols-2">
                <Input
                  id="quantity"
                  label="Quantity (meals)"
                  type="number"
                  placeholder="40"
                  error={errors.quantity?.message}
                  {...register("quantity", {
                    required: "Quantity is required",
                    valueAsNumber: true,
                    min: { value: 1, message: "Minimum is 1" },
                    max: { value: 100000, message: "Maximum is 100,000" },
                    validate: (v) => Number.isInteger(v) || "Must be a whole number",
                  })}
                />
                <Input
                  id="shelfLifeHours"
                  label="Shelf life (hours)"
                  type="number"
                  icon={Clock3}
                  placeholder="6"
                  error={errors.shelfLifeHours?.message}
                  {...register("shelfLifeHours", {
                    required: "Shelf life is required",
                    valueAsNumber: true,
                    min: { value: 1, message: "Minimum is 1 hour" },
                    max: { value: 168, message: "Maximum is 168 hours (7 days)" },
                    validate: (v) => Number.isInteger(v) || "Must be a whole number",
                  })}
                />
              </div>

              {create.isError && (
                <div className="flex items-center gap-2 rounded-xl bg-red-500/10 px-4 py-3 text-sm text-red-500">
                  <AlertCircle size={18} className="shrink-0" />
                  {getErrorMessage(create.error, "Could not create the donation. Please try again.")}
                </div>
              )}

              <Button type="submit" variant="accent" loading={create.isPending} className="w-full sm:w-auto">
                <Send size={18} /> Create & find charities
              </Button>
            </form>
          </Card>

          <Card className="h-fit p-5">
            <div className="mb-4 flex size-11 items-center justify-center rounded-xl bg-accent/20 text-accent">
              <Lightbulb size={22} />
            </div>
            <h3 className="mb-3 font-semibold">Tips for faster pickup</h3>
            <ul className="space-y-3 text-sm text-muted">
              <li className="flex gap-2"><Check size={16} className="mt-0.5 shrink-0 text-brand" /> Set an accurate shelf life so charities can plan the pickup.</li>
              <li className="flex gap-2"><Check size={16} className="mt-0.5 shrink-0 text-brand" /> Choose the category that best matches the food.</li>
              <li className="flex gap-2"><Check size={16} className="mt-0.5 shrink-0 text-brand" /> Larger quantities match with higher-capacity charities.</li>
            </ul>
          </Card>
        </div>
      )}

      {/* Step 2: Suggested charities */}
      {step === 1 && (
        <div className="grid gap-6 xl:grid-cols-3">
          <Card className="p-5 md:p-6 xl:col-span-2">
            <div className="mb-5 flex items-center gap-3">
              <div className="flex size-11 items-center justify-center rounded-xl bg-accent/20 text-accent">
                <Sparkles size={22} />
              </div>
              <div>
                <h2 className="text-lg font-semibold">Suggested charities</h2>
                <p className="text-sm text-muted">Best matches by distance, capacity and food type</p>
              </div>
            </div>

            {suggestions.isLoading ? (
              <div className="space-y-3">
                {[...Array(3)].map((_, i) => <div key={i} className="h-24 animate-pulse rounded-xl bg-elevated" />)}
              </div>
            ) : suggestions.isError ? (
              <div className="flex items-center gap-2 rounded-xl bg-red-500/10 px-4 py-3 text-sm text-red-500">
                <AlertCircle size={18} className="shrink-0" />
                {getErrorMessage(suggestions.error, "Could not load suggestions.")}
              </div>
            ) : suggestions.data?.length === 0 ? (
              <p className="py-6 text-center text-sm text-muted">
                No matching charities right now. Your donation is saved and stays available.
              </p>
            ) : (
              <ul className="space-y-3">
                {suggestions.data?.map((c, i) => {
                  const pct = c.matchScore != null ? Math.round(c.matchScore * 100) : null;
                  const loading = assign.isPending && assign.variables?.charityId === c.id;
                  return (
                    <li
                      key={c.id}
                      className="flex flex-col gap-4 rounded-xl border border-line p-4 transition hover:bg-elevated sm:flex-row sm:items-center"
                    >
                      <div className="flex min-w-0 flex-1 items-center gap-4">
                        <div className="flex size-12 shrink-0 items-center justify-center rounded-xl bg-primary/15 text-brand">
                          <Building2 size={22} />
                        </div>
                        <div className="min-w-0 flex-1">
                          <div className="flex flex-wrap items-center gap-2">
                            <p className="truncate font-semibold">{c.name}</p>
                            {i === 0 && (
                              <span className="rounded-full bg-accent/20 px-2 py-0.5 text-xs font-semibold text-accent">
                                Best match
                              </span>
                            )}
                          </div>
                          {c.distanceKm != null && (
                            <p className="mt-0.5 flex items-center gap-1 text-sm text-muted">
                              <MapPin size={14} /> {c.distanceKm} km away
                            </p>
                          )}
                          {pct != null && (
                            <div className="mt-2 flex items-center gap-2">
                              <div className="h-2 flex-1 overflow-hidden rounded-full bg-elevated">
                                <div className="h-full rounded-full bg-gradient-to-r from-secondary to-primary" style={{ width: `${pct}%` }} />
                              </div>
                              <span className="text-xs font-semibold text-brand">{pct}%</span>
                            </div>
                          )}
                        </div>
                      </div>
                      <Button loading={loading} disabled={assign.isPending} onClick={() => assign.mutate({ charityId: c.id })}>
                        Select
                      </Button>
                    </li>
                  );
                })}
              </ul>
            )}

            {assign.isError && (
              <p className="mt-4 text-sm text-red-500">
                {getErrorMessage(assign.error, "Could not send the donation to this charity.")}
              </p>
            )}

            <div className="mt-5 flex justify-end">
              <ButtonLink to="/restaurant/donations" variant="outline">Skip for now</ButtonLink>
            </div>
          </Card>

          <DonationSummary donation={donation} />
        </div>
      )}

      {/* Step 3: Done */}
      {step === 2 && (
        <Card className="mx-auto max-w-xl p-8 text-center">
          <div className="mx-auto mb-4 flex size-20 items-center justify-center rounded-full bg-primary/15 text-brand">
            <CheckCircle2 size={44} />
          </div>
          <h2 className="text-2xl font-bold">Donation sent!</h2>
          <p className="mt-2 text-muted">
            <span className="font-semibold text-ink">{donation.title}</span> ({donation.quantity} meals) was sent to{" "}
            <span className="font-semibold text-brand">{donation.charity.name}</span>. You'll be notified once they accept.
          </p>
          <div className="mt-6 flex flex-col justify-center gap-3 sm:flex-row">
            <ButtonLink to={`/restaurant/donations/${donation.id}`}>View donation</ButtonLink>
            <Button variant="outline" onClick={startOver}>
              <Plus size={18} /> Add another
            </Button>
          </div>
        </Card>
      )}
    </div>
  );
}

export default AddDonation;