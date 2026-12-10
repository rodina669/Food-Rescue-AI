import { Navigate, Outlet } from "react-router";
import useAuth from "../hooks/useAuth";
import { homeFor } from "../utils/roles";

function RoleRoute({ allow }) {
  const { user } = useAuth();
  if (user?.role !== allow) return <Navigate to={homeFor(user?.role)} replace />;
  return <Outlet />;
}

export default RoleRoute;
