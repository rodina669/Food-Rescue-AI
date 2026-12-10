import { Navigate, Outlet } from "react-router";
import useAuth from "../hooks/useAuth";
import { homeFor } from "../utils/roles";

function GuestRoute() {
  const { isAuthenticated, user } = useAuth();
  return isAuthenticated ? <Navigate to={homeFor(user?.role)} replace /> : <Outlet />;
}

export default GuestRoute;