import { Navigate } from "react-router";
import useAuth from "../hooks/useAuth";
import { homeFor } from "../utils/roles";

function HomeRedirect() {
  const { isAuthenticated, user } = useAuth();
  if (!isAuthenticated) return <Navigate to="/login" replace />;
  return <Navigate to={homeFor(user?.role)} replace />;
}

export default HomeRedirect;
