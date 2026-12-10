import { Controller, useForm } from "react-hook-form";
import { useMutation } from "@tanstack/react-query";
import { Link, useNavigate } from "react-router";
import {
  Store,
  HeartHandshake,
  Truck,
  User,
  Mail,
  Phone,
  MapPin,
  Lock,
  UserPlus,
  AlertCircle,
} from "lucide-react";
import { register as registerRequest } from "../api/auth";
import useAuth from "../hooks/useAuth";
import { homeFor, ROLES } from "../utils/roles";
import Input from "../components/Input";
import Button from "../components/Button";
import LocationPicker from "../components/LocationPicker";
import { getErrorMessage } from "../utils/errors";

const ROLE_CONFIG = {
  restaurant: {
    label: "Restaurant",
    hint: "Donate surplus food",
    icon: Store,
    nameLabel: "Restaurant name",
    namePlaceholder: "Green Fork",
    emailPlaceholder: "you@restaurant.com",
    needsLocation: true,
    pinHint: "Charities and volunteers use it to plan pickups. You can drag the pin to adjust it.",
  },
  charity: {
    label: "Charity",
    hint: "Receive donations",
    icon: HeartHandshake,
    nameLabel: "Charity name",
    namePlaceholder: "Hope Foundation",
    emailPlaceholder: "you@charity.org",
    needsLocation: true,
    pinHint: "Volunteers use it to plan deliveries to you. You can drag the pin to adjust it.",
  },
  volunteer: {
    label: "Volunteer",
    hint: "Deliver food",
    icon: Truck,
    nameLabel: "Full name",
    namePlaceholder: "Omar Hassan",
    emailPlaceholder: "you@email.com",
    needsLocation: false,
  },
};

function Register() {
  const { login } = useAuth();
  const navigate = useNavigate();
  const {
    register,
    handleSubmit,
    watch,
    control,
    formState: { errors },
  } = useForm({
    defaultValues: { role: "restaurant" },
    // الحقول اللي بتختفي (العنوان والموقع للمتطوع) بتتشال من الـ payload والـ validation
    shouldUnregister: true,
  });

  const role = watch("role") ?? "restaurant";
  const cfg = ROLE_CONFIG[role];

  const mutation = useMutation({
    mutationFn: registerRequest,
    onSuccess: (data) => {
      login(data);
      navigate(homeFor(data.user?.role ?? ROLES.restaurant), { replace: true });
    },
  });

  const onSubmit = ({ confirmPassword, ...payload }) => mutation.mutate(payload);

  return (
    <>
      <div className="mb-6">
        <h2 className="text-2xl font-bold">Create your account</h2>
        <p className="mt-1 text-sm text-muted">Join FoodShare and help reduce food waste</p>
      </div>

      <form onSubmit={handleSubmit(onSubmit)} className="space-y-4" noValidate>
        {/* اختيار الدور */}
        <Controller
          name="role"
          control={control}
          render={({ field }) => (
            <div>
              <span className="mb-1.5 block text-sm font-medium">I'm registering as</span>
              <div className="grid grid-cols-3 gap-2" role="radiogroup">
                {Object.entries(ROLE_CONFIG).map(([value, { label, hint, icon: Icon }]) => {
                  const active = field.value === value;
                  return (
                    <button
                      key={value}
                      type="button"
                      role="radio"
                      aria-checked={active}
                      onClick={() => field.onChange(value)}
                      className={`flex flex-col items-center gap-1 rounded-xl border px-2 py-3 text-center transition ${
                        active
                          ? "border-primary bg-primary/10 text-brand shadow-sm"
                          : "border-line bg-card text-muted hover:text-ink"
                      }`}
                    >
                      <Icon size={20} />
                      <span className="text-sm font-semibold">{label}</span>
                      <span className="hidden text-[11px] leading-tight text-muted sm:block">
                        {hint}
                      </span>
                    </button>
                  );
                })}
              </div>
            </div>
          )}
        />

        <Input
          id="name"
          label={cfg.nameLabel}
          icon={cfg.icon === Truck ? User : cfg.icon}
          placeholder={cfg.namePlaceholder}
          error={errors.name?.message}
          {...register("name", {
            required: `${cfg.nameLabel} is required`,
            minLength: { value: 3, message: "At least 3 characters" },
          })}
        />
        <Input
          id="email"
          label="Email"
          type="email"
          icon={Mail}
          placeholder={cfg.emailPlaceholder}
          error={errors.email?.message}
          {...register("email", {
            required: "Email is required",
            pattern: { value: /^\S+@\S+\.\S+$/, message: "Enter a valid email" },
          })}
        />

        <div className={`grid gap-4 ${cfg.needsLocation ? "sm:grid-cols-2" : ""}`}>
          <Input
            id="phone"
            label="Phone"
            type="tel"
            icon={Phone}
            placeholder="01xxxxxxxxx"
            error={errors.phone?.message}
            {...register("phone", {
              required: "Phone is required",
              pattern: { value: /^\+?[0-9]{8,15}$/, message: "Enter a valid phone (8–15 digits)" },
            })}
          />
          {cfg.needsLocation && (
            <Input
              id="address"
              label="Address"
              icon={MapPin}
              placeholder="Street, City"
              error={errors.address?.message}
              {...register("address", { required: "Address is required" })}
            />
          )}
        </div>

        <div className="grid gap-4 sm:grid-cols-2">
          <Input
            id="password"
            label="Password"
            type="password"
            icon={Lock}
            placeholder="••••••••"
            error={errors.password?.message}
            {...register("password", {
              required: "Password is required",
              pattern: {
                value: /^(?=.*[A-Za-z])(?=.*\d).{8,100}$/,
                message: "At least 8 characters, with letters and numbers",
              },
            })}
          />
          <Input
            id="confirmPassword"
            label="Confirm password"
            type="password"
            icon={Lock}
            placeholder="••••••••"
            error={errors.confirmPassword?.message}
            {...register("confirmPassword", {
              required: "Please confirm your password",
              validate: (v) => v === watch("password") || "Passwords do not match",
            })}
          />
        </div>

        {/* Location for Restaurant and chariry */}
        {cfg.needsLocation && (
          <Controller
            name="location"
            control={control}
            defaultValue={null}
            rules={{ required: "Please select your location on the map" }}
            render={({ field, fieldState }) => (
              <section className="rounded-2xl border border-line bg-elevated/50 p-4">
                <div className="mb-3 flex items-start gap-3">
                  <span className="flex size-9 shrink-0 items-center justify-center rounded-xl bg-primary/15 text-brand">
                    <MapPin size={18} />
                  </span>
                  <div>
                    <h3 className="text-sm font-semibold">Pin your location</h3>
                    <p className="text-xs text-muted">{cfg.pinHint}</p>
                  </div>
                </div>

                <LocationPicker
                  value={field.value}
                  onChange={field.onChange}
                  invalid={!!fieldState.error}
                />

                {fieldState.error && (
                  <p className="mt-2 text-xs text-red-500">{fieldState.error.message}</p>
                )}
              </section>
            )}
          />
        )}

        {mutation.isError && (
          <div className="flex items-center gap-2 rounded-xl bg-red-500/10 px-4 py-3 text-sm text-red-500">
            <AlertCircle size={18} className="shrink-0" />
            {getErrorMessage(mutation.error)}
          </div>
        )}

        <Button type="submit" loading={mutation.isPending} className="w-full">
          <UserPlus size={18} /> Create Account
        </Button>
      </form>

      <p className="mt-6 text-center text-sm text-muted">
        Already have an account?{" "}
        <Link to="/login" className="font-semibold text-brand hover:underline">
          Sign in
        </Link>
      </p>
    </>
  );
}

export default Register;