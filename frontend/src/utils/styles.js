export const fieldBase =
  "w-full rounded-xl border bg-surface py-2.5 text-ink placeholder:text-muted/70 transition focus:outline-none focus:ring-2";

export const fieldRing = (error) =>
  error
    ? "border-red-500 focus:ring-red-500/30"
    : "border-line focus:border-secondary focus:ring-secondary/40";