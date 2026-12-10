import { Outlet } from "react-router";
import { UtensilsCrossed, Leaf, HeartHandshake, TrendingUp } from "lucide-react";
import ThemeToggle from "../components/ThemeToggle";
import Card from "../components/Card";

const features = [
  { icon: Leaf, text: "Reduce food waste at your restaurant" },
  { icon: HeartHandshake, text: "Get matched with nearby charities instantly" },
  { icon: TrendingUp, text: "AI forecasts of tomorrow's surplus" },
];

function AuthLayout() {
  return (
    <div className="grid min-h-screen lg:grid-cols-2">
      {/* Brand panel */}
      <div className="relative hidden overflow-hidden bg-gradient-to-br from-[#245C45] to-[#12261D] p-12 text-white lg:flex lg:flex-col lg:justify-between">
        <div className="absolute -end-20 -top-20 size-80 rounded-full bg-white/10 blur-3xl" />
        <div className="absolute -bottom-24 start-10 size-72 rounded-full bg-accent/20 blur-3xl" />

        <div className="relative flex items-center gap-2 text-2xl font-bold">
          <UtensilsCrossed className="text-accent" /> FoodShare
        </div>

        <div className="relative space-y-8">
          <h1 className="max-w-md text-4xl font-bold leading-tight">
            Share your surplus. Feed your community.
          </h1>
          <ul className="space-y-4">
            {features.map(({ icon: Icon, text }) => (
              <li key={text} className="flex items-center gap-3 text-white/85">
                <span className="flex size-10 items-center justify-center rounded-xl bg-white/15">
                  <Icon size={20} />
                </span>
                {text}
              </li>
            ))}
          </ul>
        </div>

        <p className="relative text-sm text-white/60">© {new Date().getFullYear()} FoodShare</p>
      </div>

      {/* Form side */}
      <div className="relative flex items-center justify-center px-4 py-10">
        <div className="absolute end-4 top-4">
          <ThemeToggle />
        </div>
        <div className="w-full max-w-md">
          <div className="mb-6 flex items-center justify-center gap-2 text-2xl font-bold text-brand lg:hidden">
            <UtensilsCrossed className="text-accent" /> FoodShare
          </div>
          <Card className="p-6 md:p-8">
            <Outlet />
          </Card>
        </div>
      </div>
    </div>
  );
}

export default AuthLayout;