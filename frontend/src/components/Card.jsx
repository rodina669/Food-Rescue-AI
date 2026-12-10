function Card({ className = "", ...props }) {
  return <div className={`rounded-2xl border border-line bg-card shadow-card ${className}`} {...props} />;
}
export default Card;