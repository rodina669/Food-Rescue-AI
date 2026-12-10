import { forwardRef, useState } from "react";
import { Eye, EyeOff } from "lucide-react";

const base =
  "w-full rounded-xl border bg-surface py-2.5 text-ink placeholder:text-muted/70 transition focus:outline-none focus:ring-2";

const Input = forwardRef(function Input(
  { label, error, icon: Icon, type = "text", className = "", ...props },
  ref
) {
  const [show, setShow] = useState(false);
  const isPassword = type === "password";

  return (
    <div className="space-y-1.5">
      {label && (
        <label htmlFor={props.id} className="text-sm font-medium">
          {label}
        </label>
      )}
      <div className="relative">
        {Icon && (
          <Icon size={18} className="pointer-events-none absolute start-3.5 top-1/2 -translate-y-1/2 text-muted" />
        )}
        <input
          ref={ref}
          type={isPassword && show ? "text" : type}
          className={`${base} ${Icon ? "ps-11" : "ps-4"} ${isPassword ? "pe-11" : "pe-4"} ${
            error
              ? "border-red-500 focus:ring-red-500/30"
              : "border-line focus:border-secondary focus:ring-secondary/40"
          } ${className}`}
          {...props}
        />
        {isPassword && (
          <button
            type="button"
            onClick={() => setShow(!show)}
            className="absolute end-3.5 top-1/2 -translate-y-1/2 text-muted hover:text-ink"
            aria-label={show ? "Hide password" : "Show password"}
          >
            {show ? <EyeOff size={18} /> : <Eye size={18} />}
          </button>
        )}
      </div>
      {error && <p className="text-xs text-red-500">{error}</p>}
    </div>
  );
});

export default Input;