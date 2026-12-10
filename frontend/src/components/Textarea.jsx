import { forwardRef } from "react";
import { fieldBase, fieldRing } from "../utils/styles";

const Textarea = forwardRef(function Textarea({ label, error, className = "", ...props }, ref) {
  return (
    <div className="space-y-1.5">
      {label && <label htmlFor={props.id} className="text-sm font-medium">{label}</label>}
      <textarea ref={ref} rows={3} className={`${fieldBase} ${fieldRing(error)} resize-none px-4 ${className}`} {...props} />
      {error && <p className="text-xs text-red-500">{error}</p>}
    </div>
  );
});

export default Textarea;