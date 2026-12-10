import { useForm } from "react-hook-form";
import { useMutation } from "@tanstack/react-query";
import { Link, useSearchParams } from "react-router";
import { AlertCircle, ArrowLeft, CheckCircle2, Info, KeyRound, Lock, ShieldCheck } from "lucide-react";
import { resetPassword } from "../api/auth";
import Input from "../components/Input";
import Button from "../components/Button";
import ButtonLink from "../components/ButtonLink";


function ResetPassword() {
  const [params] = useSearchParams();
  const {
    register,
    handleSubmit,
    watch,
    formState: { errors },
  } = useForm({ defaultValues: { token: params.get("token") ?? "" } });

  const mutation = useMutation({ mutationFn: resetPassword });

  const onSubmit = ({ token, password }) =>
    mutation.mutate({ token: token.trim(), newPassword: password });

  const backToLogin = (
    <p className="mt-6 text-center text-sm">
      <Link to="/login" className="inline-flex items-center gap-1.5 font-semibold text-brand hover:underline">
        <ArrowLeft size={16} /> Back to sign in
      </Link>
    </p>
  );

  if (mutation.isSuccess) {
    return (
      <div className="text-center">
        <span className="mx-auto mb-4 flex size-14 items-center justify-center rounded-2xl bg-primary/15 text-brand">
          <CheckCircle2 size={28} />
        </span>
        <h2 className="text-2xl font-bold">Password updated</h2>
        <p className="mt-2 text-sm text-muted">You can now sign in with your new password.</p>
        <ButtonLink to="/login" className="mt-6 w-full">
          Sign in
        </ButtonLink>
      </div>
    );
  }

  return (
    <>
      <div className="mb-5">
        <h2 className="text-2xl font-bold">Reset your password</h2>
        <p className="mt-1 text-sm text-muted">Enter the token you received and choose a new password</p>
      </div>

      <div className="mb-5 flex gap-3 rounded-xl border border-line bg-elevated/60 p-4 text-sm">
        <Info size={18} className="mt-0.5 shrink-0 text-brand" />
        <p className="text-muted">
          Forgot your password? <span className="font-medium text-ink">Contact your admin</span> to
          get a reset token. It's valid for 30 minutes and can be used only once.
        </p>
      </div>

      <form onSubmit={handleSubmit(onSubmit)} className="space-y-4" noValidate>
        <Input
          id="token"
          label="Reset token"
          icon={KeyRound}
          placeholder="Paste the token here"
          autoComplete="off"
          error={errors.token?.message}
          {...register("token", { required: "Reset token is required" })}
        />
        <Input
          id="password"
          label="New password"
          type="password"
          icon={Lock}
          placeholder="••••••••"
          error={errors.password?.message}
          {...register("password", {
            required: "New password is required",
            pattern: {
              value: /^(?=.*[A-Za-z])(?=.*\d).{8,100}$/,
              message: "At least 8 characters, with letters and numbers",
            },
          })}
        />
        <Input
          id="confirmPassword"
          label="Confirm new password"
          type="password"
          icon={ShieldCheck}
          placeholder="••••••••"
          error={errors.confirmPassword?.message}
          {...register("confirmPassword", {
            required: "Please confirm your password",
            validate: (v) => v === watch("password") || "Passwords do not match",
          })}
        />

        {mutation.isError && (
          <div className="flex items-center gap-2 rounded-xl bg-red-500/10 px-4 py-3 text-sm text-red-500">
            <AlertCircle size={18} className="shrink-0" />
            {getErrorMessage(mutation.error)}
          </div>
        )}

        <Button type="submit" loading={mutation.isPending} className="w-full">
          <KeyRound size={18} /> Reset password
        </Button>
      </form>

      {backToLogin}
    </>
  );
}

export default ResetPassword;