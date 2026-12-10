import { Menu, Hand } from "lucide-react";
import ThemeToggle from "./ThemeToggle";
import useAuth from "../hooks/useAuth";
import NotificationBell from "../components/NotificationBell";

function Topbar({ onMenu }) {
  const { user } = useAuth();

  return (
    <header className="sticky top-0 z-30 flex items-center justify-between bg-card px-4 py-3 shadow-bar md:px-6">
      {/* Mobile */}
      <button onClick={onMenu} className="text-brand lg:hidden" aria-label="Open menu">
        <Menu size={24} />
      </button>

      {/* Desktop */}
      <p className="hidden items-center gap-2 font-semibold lg:flex">
        <Hand size={20} className="text-accent" />
        Welcome back, <span className="text-brand">{user?.name}</span>
      </p>

      <div className="flex items-center gap-3">
        <NotificationBell />
        <ThemeToggle />
        <div className="flex size-9 items-center justify-center rounded-full bg-primary/15 text-sm font-bold text-brand">
          {user?.name?.[0] ?? "U"}
        </div>
      </div>
    </header>
  );
}

export default Topbar;