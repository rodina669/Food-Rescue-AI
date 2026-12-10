import { useMutation, useQueryClient } from "@tanstack/react-query";
import { CheckCircle2, HandHeart, PackageCheck } from "lucide-react";
import { acceptTask, updateTaskStatus } from "../api/tasks";
import { getErrorMessage } from "../utils/errors";
import Card from "./Card";
import DeliveryProgress from "./DeliveryProgress";

const NEXT = {
  accepted: {
    status: "picked_up",
    label: "Mark as Picked Up",
    icon: PackageCheck,
  },
  picked_up: {
    status: "completed",
    label: "Mark as Delivered",
    icon: CheckCircle2,
  },
};

function TaskActions({ task }) {
  const queryClient = useQueryClient();

  const isAvailable = task.status === "pending" && !task.isMine;

  // A claimed task may still be returned as pending by the API
  const currentStatus =
    task.status === "pending" && task.isMine
      ? "accepted"
      : task.status;

  const next = NEXT[currentStatus];

  const mutation = useMutation({
    mutationFn: () => {
      if (isAvailable) {
        return acceptTask(task.id);
      }

      if (task.isMine && next) {
        return updateTaskStatus(task.id, next.status);
      }

      return Promise.reject(new Error("Invalid task action"));
    },

    onSuccess: async () => {
      await Promise.all([
        queryClient.invalidateQueries({ queryKey: ["task"] }),
        queryClient.invalidateQueries({ queryKey: ["tasks"] }),
        queryClient.invalidateQueries({ queryKey: ["stats"] }),
        queryClient.invalidateQueries({ queryKey: ["charity-requests"] }),
      ]);
    },
  });

  let action;

  if (isAvailable) {
    action = {
      label: "Accept Task",
      busy: "Accepting...",
      icon: HandHeart,
    };
  } else if (task.isMine && next) {
    action = {
      label: next.label,
      busy: "Updating...",
      icon: next.icon,
    };
  }

  return (
    <Card className="space-y-5 p-5">
      <h3 className="font-semibold">Delivery status</h3>

      {currentStatus !== "pending" && (
        <DeliveryProgress status={currentStatus} />
      )}

      {action ? (
        <button
          onClick={() => mutation.mutate()}
          disabled={mutation.isPending}
          className="flex w-full items-center justify-center gap-2 rounded-xl bg-primary px-4 py-2.5 text-sm font-semibold text-on-primary shadow-md transition hover:bg-primary-dark disabled:opacity-60"
        >
          <action.icon size={18} />
          {mutation.isPending ? action.busy : action.label}
        </button>
      ) : currentStatus === "completed" ? (
        <p className="flex items-center gap-2 text-sm font-medium text-brand">
          <CheckCircle2 size={18} />
          Delivered. Thank you for your help!
        </p>
      ) : (
        <p className="text-sm text-muted">
          This task is being handled by{" "}
          {task.volunteer?.name ?? "another volunteer"}.
        </p>
      )}

      {mutation.isError && (
        <p className="text-sm text-red-500">
          {getErrorMessage(mutation.error)}
        </p>
      )}
    </Card>
  );
}

export default TaskActions;
