import { Loader2 } from "lucide-react";

const variants = {
  primary: "bg-primary text-on-primary hover:bg-primary-dark",
  accent: "bg-accent text-on-accent hover:bg-accent-dark",
  outline: "border border-brand text-brand hover:bg-primary/10",
};

function Button({ variant = "primary", loading = false, disabled, className = "", children, ...props }) {
  return (
    <button
      disabled={disabled || loading}
      className={`inline-flex items-center justify-center gap-2 rounded-xl px-5 py-2.5 font-semibold shadow-sm transition disabled:cursor-not-allowed disabled:opacity-60 ${variants[variant]} ${className}`}
      {...props}
    >
      {loading && <Loader2 size={18} className="animate-spin" />}
      {children}
    </button>
  );
}

export default Button;