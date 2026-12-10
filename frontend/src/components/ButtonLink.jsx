import { Link } from "react-router";

const variants = {
  primary: "bg-primary text-on-primary hover:bg-primary-dark",
  accent: "bg-accent text-on-accent hover:bg-accent-dark",
  outline: "border border-brand text-brand hover:bg-primary/10",
};

function ButtonLink({ variant = "primary", className = "", ...props }) {
  return (
    <Link
      className={`inline-flex items-center justify-center gap-2 rounded-xl px-5 py-2.5 font-semibold shadow-sm transition ${variants[variant]} ${className}`}
      {...props}
    />
  );
}

export default ButtonLink;