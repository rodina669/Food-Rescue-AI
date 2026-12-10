export function getErrorMessage(error, fallback = "Something went wrong. Please try again.") {
  const data = error?.response?.data;

  if (!data) {
    return error?.code === "ERR_NETWORK" ? "Can't reach the server. Please try again." : fallback;
  }
  if (typeof data === "string") return data;

  //validation: { errors: { Password: ["..."] } }
  if (data.errors) {
    const first = Object.values(data.errors).flat()[0];
    if (first) return first;
  }
  return data.message ?? data.title ?? fallback;
}