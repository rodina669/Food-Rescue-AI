import { useForm } from "react-hook-form";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import {
  AreaChart, Area, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer,
} from "recharts";
import {
  Sparkles, TrendingUp, CalendarCheck, Gauge, Lightbulb, Plus, AlertCircle, Wand2, Thermometer, Clock3, Scale,
} from "lucide-react";
import { getPredictions, predictSurplus } from "../api/restaurant";
import { CATEGORIES, CATEGORY_TO_API } from "../utils/constants";
import { formatDate } from "../utils/format";
import { getErrorMessage } from "../utils/errors";
import Card from "../components/Card";
import PageHeader from "../components/PageHeader";
import StatCard from "../components/StatCard";
import EmptyState from "../components/EmptyState";
import Input from "../components/Input";
import Select from "../components/Select";
import Button from "../components/Button";
import ButtonLink from "../components/ButtonLink";

const axisTick = { fill: "var(--muted)", fontSize: 12 };
const SOURCE_TYPES = ["Restaurant", "Bakery", "Supermarket"];
const MONTHS = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];

function ChartTooltip({ active, payload }) {
  if (!active || !payload?.length) return null;
  const p = payload[0].payload;
  return (
    <div className="rounded-xl border border-line bg-card px-3 py-2 text-sm shadow-card">
      <p className="font-semibold">{p.date}</p>
      <p className="text-brand">{p.meals} meals surplus</p>
      {p.produced != null && <p className="text-xs text-muted">from {p.produced} produced</p>}
    </div>
  );
}

function Predictions() {
  const qc = useQueryClient();
  const history = useQuery({ queryKey: ["predictions"], queryFn: getPredictions });

  const {
    register,
    handleSubmit,
    formState: { errors },
  } = useForm({
    defaultValues: {
      sourceType: "Restaurant",
      category: "cooked",
      shelfLifeHours: 6,
      temperature: 25,
      month: new Date().getMonth() + 1,
    },
  });

  const predict = useMutation({
    mutationFn: predictSurplus,
    onSuccess: () => qc.invalidateQueries({ queryKey: ["predictions"] }),
  });

  const onSubmit = (v) =>
    predict.mutate({
      quantityProduced: v.quantityProduced,
      sourceType: v.sourceType,
      category: CATEGORY_TO_API[v.category] ?? v.category,
      shelfLifeHours: v.shelfLifeHours,
      temperature: v.temperature,
      month: v.month,
    });

  const data = history.data ?? [];
  const chartData = data
    .filter((p) => p.surplus != null)
    .map((p) => ({ date: formatDate(p.date), meals: p.surplus, produced: p.quantityProduced }));

  const total = chartData.reduce((s, p) => s + p.meals, 0);
  const avg = chartData.length ? Math.round(total / chartData.length) : 0;
  const peak = chartData.reduce((best, p) => (p.meals > (best?.meals ?? 0) ? p : best), null);
  const result = predict.data;

  return (
    <div>
      <PageHeader
        title="AI Predictions"
        subtitle="Estimate your surplus meals before they go to waste"
        action={
          <ButtonLink to="/restaurant/donations/new" variant="accent">
            <Plus size={18} /> Add Donation
          </ButtonLink>
        }
      />

      <div className="space-y-6">
        <div className="flex items-start gap-3 rounded-2xl border border-line bg-gradient-to-r from-primary/15 to-accent/10 p-4 md:items-center">
          <div className="flex size-10 shrink-0 items-center justify-center rounded-xl bg-card text-accent shadow-sm">
            <Sparkles size={20} />
          </div>
          <p className="text-sm text-muted">
            Tell us what you produced today and our AI model estimates how much will be left over,
            so you can plan a donation early.
          </p>
        </div>

        <section className="grid gap-6 xl:grid-cols-3">
          {/* Form */}
          <Card className="p-5 md:p-6 xl:col-span-2">
            <h2 className="mb-4 text-lg font-semibold">New prediction</h2>
            <form onSubmit={handleSubmit(onSubmit)} className="space-y-5" noValidate>
              <div className="grid gap-5 sm:grid-cols-2">
                <Select id="sourceType" label="Business type" {...register("sourceType")}>
                  {SOURCE_TYPES.map((s) => <option key={s} value={s}>{s}</option>)}
                </Select>
                <Select id="category" label="Food category" {...register("category")}>
                  {Object.entries(CATEGORIES).map(([key, c]) => (
                    <option key={key} value={key}>{c.label}</option>
                  ))}
                </Select>
              </div>

              <div className="grid gap-5 sm:grid-cols-2">
                <Input
                  id="quantityProduced"
                  label="Quantity produced (meals)"
                  type="number"
                  icon={Scale}
                  placeholder="120"
                  error={errors.quantityProduced?.message}
                  {...register("quantityProduced", {
                    required: "Quantity is required",
                    valueAsNumber: true,
                    min: { value: 1, message: "Minimum is 1" },
                    max: { value: 100000, message: "Maximum is 100,000" },
                  })}
                />
                <Input
                  id="shelfLifeHours"
                  label="Shelf life (hours)"
                  type="number"
                  icon={Clock3}
                  error={errors.shelfLifeHours?.message}
                  {...register("shelfLifeHours", {
                    required: "Shelf life is required",
                    valueAsNumber: true,
                    min: { value: 1, message: "Minimum is 1 hour" },
                    max: { value: 168, message: "Maximum is 168 hours" },
                  })}
                />
              </div>

              <div className="grid gap-5 sm:grid-cols-2">
                <Input
                  id="temperature"
                  label="Temperature (°C)"
                  type="number"
                  icon={Thermometer}
                  error={errors.temperature?.message}
                  {...register("temperature", {
                    required: "Temperature is required",
                    valueAsNumber: true,
                    min: { value: -50, message: "Minimum is -50" },
                    max: { value: 60, message: "Maximum is 60" },
                  })}
                />
                <Select id="month" label="Month" {...register("month", { valueAsNumber: true })}>
                  {MONTHS.map((m, i) => <option key={m} value={i + 1}>{m}</option>)}
                </Select>
              </div>

              {predict.isError && (
                <div className="flex items-center gap-2 rounded-xl bg-red-500/10 px-4 py-3 text-sm text-red-500">
                  <AlertCircle size={18} className="shrink-0" />
                  {getErrorMessage(predict.error, "Could not generate a prediction. Please try again.")}
                </div>
              )}

              <Button type="submit" variant="accent" loading={predict.isPending} className="w-full sm:w-auto">
                <Wand2 size={18} /> Predict surplus
              </Button>
            </form>
          </Card>

          {/* Result */}
          <Card className="flex h-fit flex-col items-center p-6 text-center">
            <div className="mb-3 flex size-11 items-center justify-center rounded-xl bg-accent/20 text-accent">
              <Lightbulb size={22} />
            </div>
            {result ? (
              <>
                <p className="text-sm text-muted">Expected surplus</p>
                <p className="mt-1 text-5xl font-bold text-brand">{result.surplus ?? "—"}</p>
                <p className="text-sm text-muted">meals</p>
                {result.surplus != null && result.quantityProduced > 0 && (
                  <p className="mt-3 text-sm text-muted">
                    About{" "}
                    <span className="font-semibold text-ink">
                      {Math.round((result.surplus / result.quantityProduced) * 100)}%
                    </span>{" "}
                    of what you produced.
                  </p>
                )}
                <ButtonLink to="/restaurant/donations/new" variant="outline" className="mt-4">
                  Plan a donation
                </ButtonLink>
              </>
            ) : (
              <p className="text-sm text-muted">
                Fill in the form and your prediction will appear here.
              </p>
            )}
          </Card>
        </section>

        {/* History */}
        <section className="grid grid-cols-1 gap-4 sm:grid-cols-3">
          <StatCard label="Predictions made" value={data.length} icon={CalendarCheck} loading={history.isLoading} />
          <StatCard label="Average surplus" value={`${avg} meals`} icon={Gauge} tone="sage" loading={history.isLoading} />
          <StatCard label="Highest surplus" value={peak ? `${peak.meals} meals` : "—"} icon={TrendingUp} tone="orange" loading={history.isLoading} />
        </section>

        <Card className="p-5 md:p-6">
          <h2 className="mb-1 text-lg font-semibold">Prediction history</h2>
          <p className="mb-4 text-sm text-muted">Expected surplus meals from your previous predictions</p>

          {history.isError ? (
            <EmptyState icon={AlertCircle} title="Couldn't load history" text={getErrorMessage(history.error, "Please refresh and try again.")} />
          ) : history.isLoading ? (
            <div className="h-72 animate-pulse rounded-xl bg-elevated" />
          ) : chartData.length === 0 ? (
            <EmptyState icon={Sparkles} title="No predictions yet" text="Make your first prediction using the form above." />
          ) : (
            <div className="h-72">
              <ResponsiveContainer width="100%" height="100%">
                <AreaChart data={chartData} margin={{ top: 10, right: 10, left: -20, bottom: 0 }}>
                  <defs>
                    <linearGradient id="mealsFill" x1="0" y1="0" x2="0" y2="1">
                      <stop offset="0%" style={{ stopColor: "var(--brand)", stopOpacity: 0.35 }} />
                      <stop offset="100%" style={{ stopColor: "var(--brand)", stopOpacity: 0 }} />
                    </linearGradient>
                  </defs>
                  <CartesianGrid stroke="var(--line)" strokeDasharray="3 3" vertical={false} />
                  <XAxis dataKey="date" tick={axisTick} axisLine={false} tickLine={false} />
                  <YAxis tick={axisTick} axisLine={false} tickLine={false} />
                  <Tooltip content={<ChartTooltip />} cursor={{ stroke: "var(--line)" }} />
                  <Area
                    type="monotone"
                    dataKey="meals"
                    stroke="var(--brand)"
                    strokeWidth={3}
                    fill="url(#mealsFill)"
                    dot={{ r: 4, fill: "var(--brand)", strokeWidth: 0 }}
                    activeDot={{ r: 6 }}
                  />
                </AreaChart>
              </ResponsiveContainer>
            </div>
          )}
        </Card>
      </div>
    </div>
  );
}

export default Predictions;