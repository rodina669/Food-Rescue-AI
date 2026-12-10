const tones = {
  green: "bg-primary/15 text-brand",
  orange: "bg-accent/20 text-accent",
  sage: "bg-secondary/25 text-brand",
};

function StatCard({ label, value, icon: Icon, tone = "green", loading }) {
  return (
    <div className="group rounded-2xl border border-line bg-card p-5 shadow-card transition duration-200 hover:-translate-y-1">
      <div className={`mb-4 flex size-11 items-center justify-center rounded-xl ${tones[tone]}`}>
        <Icon size={22} />
      </div>
      <p className="text-sm font-medium text-muted">{label}</p>
      {loading ? (
        <div className="mt-2 h-8 w-20 animate-pulse rounded-lg bg-elevated" />
      ) : (
        <p className="mt-1 text-3xl font-bold tracking-tight">{value ?? "—"}</p>
      )}
    </div>
  );
}

export default StatCard;