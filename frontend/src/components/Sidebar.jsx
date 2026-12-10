import { NavLink } from "react-router";
import {
  LayoutDashboard,
  PlusCircle,
  Package,
  TrendingUp,
  LogOut,
  UtensilsCrossed,
  HeartHandshake,
  Truck,
  X,
  ClipboardList,
  UserCircle,
  ShieldCheck,
  Users,
  History as HistoryIcon
} from "lucide-react";
import useAuth from "../hooks/useAuth";

const profileLink = (role) => ({ to: `/${role}/profile`, label: "Profile", icon: UserCircle });

const menus = {
  restaurant: [
    { to: "/restaurant/dashboard", label: "Dashboard", icon: LayoutDashboard },
    { to: "/restaurant/donations/new", label: "Add Donation", icon: PlusCircle },
    { to: "/restaurant/donations", label: "My Donations", icon: Package },
    { to: "/restaurant/predictions", label: "AI Predictions", icon: TrendingUp },
    profileLink("restaurant"),
  ],
  charity: [
    { to: "/charity/dashboard", label: "Available Donations", icon: LayoutDashboard },
    { to: "/charity/requests", label: "My Requests", icon: ClipboardList },
    { to: "/charity/history", label: "History", icon: HistoryIcon },
    profileLink("charity"),
  ],
  volunteer: [
    { to: "/volunteer/tasks", label: "Delivery tasks", icon: Truck },
    profileLink("volunteer"),
  ],
  admin: [
    { to: "/admin/users", label: "Users", icon: Users },
    profileLink("admin"),
  ],
};

const brands = {
  restaurant: { icon: UtensilsCrossed, label: "Restaurant" },
  charity: { icon: HeartHandshake, label: "Charity" },
  volunteer: { icon: Truck, label: "Volunteer" },
  admin: { icon: ShieldCheck, label: "Admin" },
};

function Sidebar({ open, onClose }) {
  const { logout, user } = useAuth();
  const links = menus[user?.role] ?? menus.restaurant;
  const brand = brands[user?.role] ?? brands.restaurant;
  const BrandIcon = brand.icon;

  return (
    <>
      {open && (
        <div
          className="fixed inset-0 z-40 bg-black/50 backdrop-blur-sm lg:hidden"
          onClick={onClose}
        />
      )}

      <aside
        className={`fixed inset-y-0 left-0 z-50 flex w-64 flex-col bg-sidebar p-5 text-white transition-transform duration-300 dark:border-e dark:border-line lg:sticky lg:top-0 lg:h-screen lg:translate-x-0 ${
          open ? "translate-x-0" : "-translate-x-full"
        }`}
      >
        <div className="mb-8 flex items-center justify-between">
          <div>
            <div className="flex items-center gap-2 text-xl font-bold">
              <span className="flex size-9 items-center justify-center rounded-xl bg-white/10">
                <BrandIcon size={20} className="text-accent" />
              </span>
              FoodShare
            </div>
            <p className="mt-2 ps-11 text-xs font-medium tracking-wide text-white/60">{brand.label}</p>
          </div>
          <button onClick={onClose} className="lg:hidden" aria-label="Close menu">
            <X size={22} />
          </button>
        </div>

        <nav className="flex-1 space-y-1">
          {links.map(({ to, label, icon: Icon }) => (
            <NavLink
              key={to}
              to={to}
              end
              onClick={onClose}
              className={({ isActive }) =>
                `flex items-center gap-3 rounded-xl px-4 py-2.5 text-sm font-medium transition ${
                  isActive
                    ? "bg-secondary text-[#17251F] shadow-md shadow-black/20"
                    : "text-white/80 hover:bg-white/10 hover:text-white"
                }`
              }
            >
              <Icon size={18} />
              {label}
            </NavLink>
          ))}
        </nav>

        <button
          onClick={logout}
          className="flex items-center justify-center gap-2 rounded-xl bg-accent px-4 py-2.5 font-semibold text-on-accent shadow-lg shadow-black/20 transition hover:bg-accent-dark"
        >
          <LogOut size={18} />
          Logout
        </button>
      </aside>
    </>
  );
}

export default Sidebar;
