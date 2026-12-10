import { useQuery } from "@tanstack/react-query";
import { getMyRequests } from "../api/charity";


export default function useCharityDonations() {
  const query = useQuery({ queryKey: ["charity-requests"], queryFn: getMyRequests });
  return { ...query, mine: query.data ?? [] };
}