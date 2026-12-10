import { useNavigate } from "react-router";
import { Clock, HeartHandshake, Route, Store } from "lucide-react";
import Card from "./Card";
import StatusBadge from "./StatusBadge";

function TaskCard({ task, to, children }) {
  const navigate = useNavigate();
  return (
    <Card
      onClick={to ? () => navigate(to) : undefined}
      className={`flex flex-col p-5 ${to ? "cursor-pointer transition hover:border-primary" : ""}`}
    >
      <div className="mb-4 flex items-start justify-between gap-3">
        <div>
          <h3 className="font-semibold">{task.title}</h3>
          <p className="mt-1 text-sm text-muted">
            {task.quantity} {task.unit}
          </p>
        </div>
        <StatusBadge status={task.status} />
      </div>

      <div className="text-sm">
        <div className="flex gap-3">
          <span className="flex size-8 shrink-0 items-center justify-center rounded-lg bg-accent/20 text-[#9A5A1F] dark:text-accent">
            <Store size={16} />
          </span>
          <div className="min-w-0">
            <p className="font-medium">{task.restaurant.name}</p>
            <p className="text-muted">{task.restaurant.address}</p>
          </div>
        </div>

        <div className="ms-4 h-4 border-s border-dashed border-line" />

        <div className="flex gap-3">
          <span className="flex size-8 shrink-0 items-center justify-center rounded-lg bg-primary/15 text-brand">
            <HeartHandshake size={16} />
          </span>
          <div className="min-w-0">
            <p className="font-medium">{task.charity.name}</p>
            <p className="text-muted">{task.charity.address}</p>
          </div>
        </div>
      </div>

      {task.distanceKm != null && (
        <div className="mt-4 flex items-center gap-4 text-sm text-muted">
          <span className="flex items-center gap-1.5">
            <Route size={15} /> {task.distanceKm} km
          </span>
          <span className="flex items-center gap-1.5">
            <Clock size={15} /> ~{task.estimatedMinutes} min
          </span>
        </div>
      )}

      {children && <div className="mt-5">{children}</div>}
    </Card>
  );
}

export default TaskCard;