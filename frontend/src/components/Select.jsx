import { forwardRef } from "react";
import { fieldBase, fieldRing } from "../utils/styles";

const Select = forwardRef(function Select({ label, error, children, className = "", ...props }, ref) {
  return (
    <div className="space-y-1.5">
      {label && <label htmlFor={props.id} className="text-sm font-medium">{label}</label>}
      <select ref={ref} className={`${fieldBase} ${fieldRing(error)} px-4 ${className}`} {...props}>
        {children}
      </select>
      {error && <p className="text-xs text-red-500">{error}</p>}
    </div>
  );
});

export default Select;