import { useState } from "react";
import { useForm } from "react-hook-form";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { AlertCircle, Building2, CheckCircle2, KeyRound, MapPin, Phone, Truck, User } from "lucide-react";
import { changePassword, getProfile, updateLocation, updateProfile } from "../api/account";
import { getErrorMessage } from "../utils/errors";
import Card from "../components/Card";
import PageHeader from "../components/PageHeader";
import Input from "../components/Input";
import Button from "../components/Button";
import LocationPicker from "../components/LocationPicker";
import AvailabilityToggle from "../components/AvailabilityToggle";

function Feedback({ mutation, success }) {
  if (mutation.isError)
    return (
      <p className="flex items-center gap-2 text-sm text-red-500">
        <AlertCircle size={16} /> {getErrorMessage(mutation.error)}
      </p>
    );
  if (mutation.isSuccess)
    return (
      <p className="flex items-center gap-2 text-sm text-brand">
        <CheckCircle2 size={16} /> {success}
      </p>
    );
  return null;
}

function AccountForm({ user }) {
  const qc = useQueryClient();
  const hasBusiness = user.role === "restaurant" || user.role === "charity";
  const isVolunteer = user.role === "volunteer";
  const p = user.profile ?? {};

  const {
    register,
    handleSubmit,
    formState: { errors },
  } = useForm({
    defaultValues: {
      name: user.name ?? "",
      phone: user.phone ?? "",
      businessName: p.businessName ?? "",
      city: p.city ?? "",
      address: p.address ?? "",
      vehicleType: p.vehicleType ?? "",
    },
  });

  const save = useMutation({
    mutationFn: (v) =>
      updateProfile(
        { ...user, name: v.name.trim(), phone: v.phone.trim() },
        {
          city: v.city.trim() || null,
          ...(hasBusiness && { businessName: v.businessName.trim() || null, address: v.address.trim() || null }),
          ...(isVolunteer && { vehicleType: v.vehicleType.trim() || null }),
        }
      ),
    onSuccess: (u) => qc.setQueryData(["profile"], u),
  });

  return (
    <Card className="p-5 md:p-6">
      <h2 className="mb-4 text-lg font-semibold">Account details</h2>
      <form onSubmit={handleSubmit((v) => save.mutate(v))} className="space-y-5" noValidate>
        <div className="grid gap-5 sm:grid-cols-2">
          <Input
            id="name"
            label="Full name"
            icon={User}
            error={errors.name?.message}
            {...register("name", {
              required: "Name is required",
              minLength: { value: 3, message: "At least 3 characters" },
              maxLength: { value: 100, message: "Too long" },
            })}
          />
          <Input
            id="phone"
            label="Phone"
            icon={Phone}
            error={errors.phone?.message}
            {...register("phone", {
              required: "Phone is required",
              pattern: { value: /^\+?[0-9]{8,15}$/, message: "8–15 digits, optional leading +" },
            })}
          />
        </div>

        {hasBusiness && (
          <Input
            id="businessName"
            label="Business name"
            icon={Building2}
            error={errors.businessName?.message}
            {...register("businessName", { minLength: { value: 3, message: "At least 3 characters" } })}
          />
        )}

        <div className="grid gap-5 sm:grid-cols-2">
          <Input id="city" label="City" icon={MapPin} {...register("city")} />
          {hasBusiness && <Input id="address" label="Address" {...register("address")} />}
          {isVolunteer && <Input id="vehicleType" label="Vehicle type" icon={Truck} placeholder="Motorbike" {...register("vehicleType")} />}
        </div>

        <div className="flex flex-wrap items-center gap-4">
          <Button type="submit" loading={save.isPending}>Save changes</Button>
          <Feedback mutation={save} success="Profile updated" />
        </div>
      </form>
    </Card>
  );
}

function LocationCard({ user }) {
  const qc = useQueryClient();
  const [location, setLocation] = useState(user.location);

  const save = useMutation({
    mutationFn: () => updateLocation(location),
    onSuccess: () => qc.invalidateQueries({ queryKey: ["profile"] }),
  });

  return (
    <Card className="p-5 md:p-6">
      <h2 className="mb-1 text-lg font-semibold">Location</h2>
      <p className="mb-4 text-sm text-muted">Used to match donations and plan delivery routes.</p>
      <LocationPicker value={location} onChange={setLocation} />
      <div className="mt-4 flex flex-wrap items-center gap-4">
        <Button onClick={() => save.mutate()} disabled={!location} loading={save.isPending}>
          Save location
        </Button>
        <Feedback mutation={save} success="Location updated" />
      </div>
    </Card>
  );
}

function PasswordCard() {
  const {
    register,
    handleSubmit,
    reset,
    watch,
    formState: { errors },
  } = useForm();

  const change = useMutation({
    mutationFn: ({ currentPassword, newPassword }) => changePassword({ currentPassword, newPassword }),
    onSuccess: () => reset(),
  });

  return (
    <Card className="p-5 md:p-6">
      <h2 className="mb-4 text-lg font-semibold">Change password</h2>
      <form onSubmit={handleSubmit((v) => change.mutate(v))} className="space-y-5" noValidate>
        <Input
          id="currentPassword"
          label="Current password"
          type="password"
          icon={KeyRound}
          error={errors.currentPassword?.message}
          {...register("currentPassword", { required: "Current password is required" })}
        />
        <div className="grid gap-5 sm:grid-cols-2">
          <Input
            id="newPassword"
            label="New password"
            type="password"
            error={errors.newPassword?.message}
            {...register("newPassword", {
              required: "New password is required",
              pattern: { value: /^(?=.*[A-Za-z])(?=.*\d).{8,100}$/, message: "8+ characters with letters and numbers" },
            })}
          />
          <Input
            id="confirmNewPassword"
            label="Confirm new password"
            type="password"
            error={errors.confirmNewPassword?.message}
            {...register("confirmNewPassword", {
              required: "Please confirm the password",
              validate: (v) => v === watch("newPassword") || "Passwords don't match",
            })}
          />
        </div>
        <div className="flex flex-wrap items-center gap-4">
          <Button type="submit" loading={change.isPending}>Update password</Button>
          <Feedback mutation={change} success="Password changed" />
        </div>
      </form>
    </Card>
  );
}

function Profile() {
  const { data: user, isLoading, isError } = useQuery({ queryKey: ["profile"], queryFn: getProfile });

  return (
    <div>
      <PageHeader title="Profile" subtitle="Manage your account and preferences" />

      {isLoading ? (
        <div className="h-64 animate-pulse rounded-2xl bg-elevated" />
      ) : isError || !user ? (
        <p className="text-sm text-red-500">Couldn't load your profile. Please refresh the page.</p>
      ) : (
        <div className="max-w-3xl space-y-6">
          <AccountForm key={user.id} user={user} />
          {user.role === "volunteer" && (
            <Card className="p-5 md:p-6">
              <h2 className="mb-1 text-lg font-semibold">Availability</h2>
              <p className="mb-4 text-sm text-muted">Turn this off when you can't take deliveries.</p>
              <AvailabilityToggle />
            </Card>
          )}
          {(user.role === "restaurant" || user.role === "charity") && <LocationCard user={user} />}
          <PasswordCard />
        </div>
      )}
    </div>
  );
}

export default Profile;