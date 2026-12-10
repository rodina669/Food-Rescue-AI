import { useState } from "react";
import { Link, useParams } from "react-router";
import { useQuery } from "@tanstack/react-query";
import { AlertCircle, ArrowLeft } from "lucide-react";
import { getTask, getTaskRoutes } from "../api/tasks";
import { ALGORITHMS } from "../utils/algorithms";
import Card from "../components/Card";
import PageHeader from "../components/PageHeader";
import EmptyState from "../components/EmptyState";
import TaskCard from "../components/TaskCard";
import RouteMap from "../components/RouteMap";
import TaskActions from "../components/TaskActions";

function VolunteerTaskDetails() {
  const { id } = useParams();
  const [algo, setAlgo] = useState("astar");

  const task = useQuery({ queryKey: ["task", id], queryFn: () => getTask(id) });
  const routes = useQuery({ queryKey: ["task-routes", id], queryFn: () => getTaskRoutes(id) });

  const back = (
    <Link
      to="/volunteer/tasks"
      className="mb-4 inline-flex items-center gap-2 text-sm font-medium text-muted hover:text-ink"
    >
      <ArrowLeft size={16} /> Back to tasks
    </Link>
  );

  if (task.isLoading) {
    return (
      <div>
        {back}
        <div className="h-72 animate-pulse rounded-2xl bg-elevated" />
      </div>
    );
  }

  if (task.isError || !task.data) {
    return (
      <div>
        {back}
        <Card>
          <EmptyState icon={AlertCircle} title="Task not found" text="It may have been removed." />
        </Card>
      </div>
    );
  }

  const distances = (routes.data ?? []).map((r) => r.distanceKm).filter((v) => v != null);
  const shortest = distances.length ? Math.min(...distances) : null;

  return (
    <div>
      {back}
      <PageHeader title={task.data.title} subtitle="Review the suggested route before you start" />

      <div className="grid gap-4 lg:grid-cols-3">
        <div className="space-y-4 lg:col-span-2">
          <Card className="p-5">
            {routes.isLoading ? (
              <div className="h-72 animate-pulse rounded-xl bg-elevated" />
            ) : routes.isError ? (
              <EmptyState
                icon={AlertCircle}
                title="Couldn't load the route"
                text="Please refresh the page and try again."
              />
            ) : (
              <>
                <div className="mb-4 flex flex-wrap gap-2">
                  {routes.data.map((r) => (
                    <button
                      key={r.algorithm}
                      onClick={() => setAlgo(r.algorithm)}
                      className={`rounded-full px-4 py-2 text-sm font-medium transition ${
                        algo === r.algorithm
                          ? "bg-primary text-on-primary shadow-md"
                          : "border border-line bg-card text-muted hover:text-ink"
                      }`}
                    >
                      {ALGORITHMS[r.algorithm].label}
                    </button>
                  ))}
                </div>

                <RouteMap
                  restaurant={task.data.restaurant}
                  charity={task.data.charity}
                  routes={routes.data}
                  selected={algo}
                />
                <p className="mt-3 text-sm text-muted">{ALGORITHMS[algo].desc}</p>
              </>
            )}
          </Card>

          {routes.data && (
            <Card className="overflow-hidden">
              <table className="w-full text-sm">
                <thead className="bg-elevated text-xs uppercase tracking-wide text-muted">
                  <tr>
                    <th className="px-5 py-3 text-start font-semibold">Algorithm</th>
                    <th className="px-5 py-3 text-start font-semibold">Distance</th>
                    <th className="px-5 py-3 text-start font-semibold">Nodes explored</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-line">
                  {routes.data.map((r) => (
                    <tr
                      key={r.algorithm}
                      onClick={() => setAlgo(r.algorithm)}
                      className={`cursor-pointer transition hover:bg-elevated ${
                        algo === r.algorithm ? "bg-primary/10" : ""
                      }`}
                    >
                      <td className="px-5 py-3 font-medium">{ALGORITHMS[r.algorithm].label}</td>
                      <td className="px-5 py-3">
                        {r.distanceKm != null ? `${r.distanceKm} km` : "—"}
                        {shortest != null && r.distanceKm === shortest && (
                          <span className="ms-2 rounded-full bg-secondary/25 px-2 py-0.5 text-xs font-semibold text-brand">
                            Shortest
                          </span>
                        )}
                    </td>
                    <td className="px-5 py-3 text-muted">{r.nodesExplored ?? "—"}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </Card>
          )}
        </div>

        <div>
          <div className="space-y-4">
            <TaskCard task={{ ...task.data, distanceKm: shortest ?? task.data.distanceKm }} />
            <TaskActions task={task.data} />
          </div>
        </div>
      </div>
    </div>
  );
}

export default VolunteerTaskDetails;