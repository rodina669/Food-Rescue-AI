import { STATUS_META, normalizeStatus } from "../utils/statuses";

const TONES = {
  primary: "bg-primary/15 text-brand",
  secondary: "bg-secondary/25 text-brand",
  accent: "bg-accent/20 text-[#9A5A1F] dark:text-accent",
  solid: "bg-primary text-on-primary",
  danger: "bg-red-500/15 text-red-600 dark:text-red-400",
  muted: "bg-elevated text-muted",
};

function StatusBadge({ status }) {
  const meta = STATUS_META[normalizeStatus(status)];

  return (
    <span
      className={`whitespace-nowrap rounded-full px-3 py-1 text-xs font-semibold ${
        TONES[meta?.tone ?? "muted"]
      }`}
    >
      {meta?.label ?? status ?? "—"}
    </span>
  );
}

export default StatusBadge;