const steps = ["accepted", "picked_up", "completed"];
const labels = ["Accepted", "Picked up", "Delivered"];

function DeliveryProgress({ status }) {
  const current = steps.indexOf(status);

  return (
    <div className="flex gap-2">
      {steps.map((s, i) => (
        <div key={s} className="flex flex-1 flex-col gap-1.5">
          <div className={`h-1.5 rounded-full ${i <= current ? "bg-primary" : "bg-elevated"}`} />
          <span className={`text-xs ${i <= current ? "font-medium text-ink" : "text-muted"}`}>
            {labels[i]}
          </span>
        </div>
      ))}
    </div>
  );
}

export default DeliveryProgress;