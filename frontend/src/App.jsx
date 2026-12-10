import { createBrowserRouter, RouterProvider, Navigate } from "react-router";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import ThemeProvider from "./contexts/ThemeProvider";
import AuthProvider from "./contexts/AuthProvider";
import MainLayout from "./layouts/MainLayout";
import AuthLayout from "./layouts/AuthLayout";
import ProtectedRoute from "./components/ProtectedRoute";
import GuestRoute from "./components/GuestRoute";
import RoleRoute from "./components/RoleRoute";
import HomeRedirect from "./components/HomeRedirect";
import Login from "./pages/Login";
import Register from "./pages/Register";
import ResetPassword from "./pages/ResetPassword";
import Dashboard from "./pages/Dashboard";
import AddDonation from "./pages/AddDonation";
import MyDonations from "./pages/MyDonations";
import DonationDetails from "./pages/DonationDetails";
import Predictions from "./pages/Predictions";
import CharityDashboard from "./pages/CharityDashboard";
import CharityDonationDetails from "./pages/CharityDonationDetails";
import CharityRequests from "./pages/CharityRequests";
import CharityHistory from "./pages/CharityHistory";
import VolunteerTasks from "./pages/VolunteerTasks";
import VolunteerTaskDetails from "./pages/VolunteerTaskDetails";
import { ROLES } from "./utils/roles";
import Profile from "./pages/Profile";
import AdminUsers from "./pages/AdminUsers";

const queryClient = new QueryClient();

export const router = createBrowserRouter([
  {
    element: <GuestRoute />,
    children: [
      {
        element: <AuthLayout />,
        children: [
          { path: "login", element: <Login /> },
          { path: "register", element: <Register /> },
          { path: "reset-password", element: <ResetPassword /> },
        ],
      },
    ],
  },
  {
    element: <ProtectedRoute />,
    children: [
      {
        element: <RoleRoute allow={ROLES.restaurant} />,
        children: [
          {
            path: "/restaurant",
            element: <MainLayout />,
            children: [
              { index: true, element: <Navigate to="dashboard" replace /> },
              { path: "dashboard", element: <Dashboard /> },
              { path: "donations", element: <MyDonations /> },
              { path: "donations/new", element: <AddDonation /> },
              { path: "donations/:id", element: <DonationDetails /> },
              { path: "predictions", element: <Predictions /> },
              { path: "profile", element: <Profile /> },
            ],
          },
        ],
      },
      {
        element: <RoleRoute allow={ROLES.charity} />,
        children: [
          {
            path: "/charity",
            element: <MainLayout />,
            children: [
              { index: true, element: <Navigate to="dashboard" replace /> },
              { path: "dashboard", element: <CharityDashboard /> },
              { path: "dashboard", element: <CharityDashboard /> },
              { path: "donations/:id", element: <CharityDonationDetails /> },
              { path: "dashboard", element: <CharityDashboard /> },
              { path: "donations/:id", element: <CharityDonationDetails /> },
              { path: "requests", element: <CharityRequests /> },
              { path: "history", element: <CharityHistory /> },
              { path: "profile", element: <Profile /> },
            ],
          },
        ],
      },
      {
        element: <RoleRoute allow={ROLES.volunteer} />,
        children: [
          {
            path: "/volunteer",
            element: <MainLayout />,
            children: [
              { index: true, element: <Navigate to="tasks" replace /> },
              { path: "tasks", element: <VolunteerTasks /> },
              { path: "tasks", element: <VolunteerTasks /> },
              { path: "tasks/:id", element: <VolunteerTaskDetails /> },
              { path: "profile", element: <Profile /> },
            ],
          },
        ],
      },
      { path: "/", element: <HomeRedirect /> },
      { path: "*", element: <HomeRedirect /> },
    ],
  },
  {
    element: <RoleRoute allow={ROLES.admin} />,
    children: [
      {
        path: "/admin",
        element: <MainLayout />,
        children: [
          { index: true, element: <Navigate to="users" replace /> },
          { path: "users", element: <AdminUsers /> },
          { path: "profile", element: <Profile /> },
        ],
      },
    ],
  },
]);

function App() {
  return (
    <ThemeProvider>
      <AuthProvider>
        <QueryClientProvider client={queryClient}>
          <RouterProvider router={router} />
        </QueryClientProvider>
      </AuthProvider>
    </ThemeProvider>
  );
}

export default App;
