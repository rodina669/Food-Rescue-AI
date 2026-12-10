import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { AlertCircle, PackageOpen } from "lucide-react";
import { acceptTask, getTasks, updateTaskStatus } from "../api/tasks";
import { getErrorMessage } from "../utils/errors";
import { normalizeStatus } from "../utils/statuses";
import Card from "../components/Card";
import PageHeader from "../components/PageHeader";
import EmptyState from "../components/EmptyState";
import TaskCard from "../components/TaskCard";
import AvailabilityToggle from "../components/AvailabilityToggle";




// Next action for a delivery I already accepted
const NEXT_STEP = {
  accepted: { status: "Picked Up", label: "Mark as Picked Up" },
  picked_up: { status: "Delivered", label: "Mark as Delivered" },
};

function VolunteerTasks() {
  const queryClient = useQueryClient();

  const { data = [], isLoading, isError } = useQuery({
    queryKey: ["tasks"],
    queryFn: () => getTasks(),
  });

  const refreshTasks = () => {
    queryClient.invalidateQueries({ queryKey: ["tasks"] });
    queryClient.invalidateQueries({ queryKey: ["task"] });
    queryClient.invalidateQueries({ queryKey: ["task-routes"] });
  };

  const accept = useMutation({
    mutationFn: (id) => acceptTask(id),
    onSuccess: refreshTasks,
    onError: refreshTasks, // refresh the list so stale tasks disappear
  });

  const updateStatus = useMutation({
    mutationFn: ({ id, status }) => updateTaskStatus(id, status),
    onSuccess: refreshTasks,
    onError: refreshTasks,
  });

  const mine = data.filter(
    (t) => t.isMine && normalizeStatus(t.status) !== "completed"
  );
  const available = data.filter((t) => t.status === "pending" && !t.volunteer);

  return (
    <div>
      <PageHeader
        title="Delivery Tasks"
        subtitle="Pick up food from restaurants and deliver it to charities"
        action={<AvailabilityToggle />}
      />

      {isLoading ? (
        <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
          {[...Array(3)].map((_, i) => (
            <div key={i} className="h-64 animate-pulse rounded-2xl bg-elevated" />
          ))}
        </div>
      ) : isError ? (
        <Card>
          <EmptyState
            icon={AlertCircle}
            title="Couldn't load tasks"
            text="Please refresh the page and try again."
          />
        </Card>
      ) : (
        <div className="space-y-8">
          {mine.length > 0 && (
            <section>
              <h2 className="mb-3 text-lg font-semibold">My active deliveries</h2>
              <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
                {mine.map((t) => {
                  // After a claim the API may still report "Assigned", which the UI maps to "pending"
                  const step = NEXT_STEP[
                    t.status === "pending" ? "accepted" : t.status
                  ];
                  const isUpdating =
                    updateStatus.isPending && updateStatus.variables?.id === t.id;

                  return (
                    <TaskCard key={t.id} task={t} to={`/volunteer/tasks/${t.id}`}>
                      {step && (
                        <button
                          onClick={(e) => {
                            e.stopPropagation();
                            updateStatus.mutate({ id: t.id, status: step.status });
                          }}
                          disabled={updateStatus.isPending}
                          className="w-full rounded-xl bg-primary px-4 py-2.5 text-sm font-semibold text-on-primary shadow-md transition hover:bg-primary-dark disabled:opacity-60"
                        >
                          {isUpdating ? "Updating..." : step.label}
                        </button>
                      )}
                    </TaskCard>
                  );
                })}
              </div>

              {updateStatus.isError && (
                <p className="mt-3 text-sm text-red-500">
                  {getErrorMessage(updateStatus.error)}
                </p>
              )}
            </section>
          )}

          <section>
            <h2 className="mb-3 text-lg font-semibold">Available tasks</h2>
            {available.length === 0 ? (
              <Card>
                <EmptyState
                  icon={PackageOpen}
                  title="No tasks available"
                  text="New delivery tasks will appear here when a donation is accepted."
                />
              </Card>
            ) : (
              <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
                {available.map((t) => (
                  <TaskCard key={t.id} task={t} to={`/volunteer/tasks/${t.id}`}>
                    <button
                      onClick={(e) => {
                        e.stopPropagation();
                        accept.mutate(t.id);
                      }}
                      disabled={accept.isPending}
                      className="w-full rounded-xl bg-primary px-4 py-2.5 text-sm font-semibold text-on-primary shadow-md transition hover:bg-primary-dark disabled:opacity-60"
                    >
                      {accept.isPending && accept.variables === t.id ? "Accepting..." : "Accept Task"}
                    </button>
                  </TaskCard>
                ))}
              </div>
            )}

            {accept.isError && (
              <p className="mt-3 text-sm text-red-500">
                {getErrorMessage(accept.error)}
              </p>
            )}
          </section>
        </div>
      )}
    </div>
  );
}

export default VolunteerTasks;
