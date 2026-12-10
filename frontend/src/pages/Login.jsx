import { useForm } from "react-hook-form";
import { useMutation } from "@tanstack/react-query";
import { Link, useNavigate } from "react-router";
import { Mail, Lock, LogIn, AlertCircle } from "lucide-react";
import { login as loginRequest } from "../api/auth";
import useAuth from "../hooks/useAuth";
import Input from "../components/Input";
import Button from "../components/Button";
import { homeFor } from "../utils/roles";
import { getErrorMessage } from "../utils/errors";

function Login() {
  const { login } = useAuth();
  const navigate = useNavigate();
  const {
    register,
    handleSubmit,
    setValue,
    formState: { errors },
  } = useForm();

  const mutation = useMutation({
    mutationFn: loginRequest,
    onSuccess: (data) => {
      login(data);
      navigate(homeFor(data.user.role), { replace: true });
    },
  });

  return (
    <>
      <div className="mb-6">
        <h2 className="text-2xl font-bold">Welcome back</h2>
        <p className="mt-1 text-sm text-muted">Sign in as a restaurant, charity, or volunteer</p>
      </div>

      <form onSubmit={handleSubmit((values) => mutation.mutate(values))} className="space-y-4" noValidate>
        <Input
          id="email"
          label="Email"
          type="email"
          icon={Mail}
          placeholder="you@gmail.com"
          error={errors.email?.message}
          {...register("email", {
            required: "Email is required",
            pattern: { value: /^\S+@\S+\.\S+$/, message: "Enter a valid email" },
          })}
        />
        <Input
          id="password"
          label="Password"
          type="password"
          icon={Lock}
          placeholder="••••••••"
          error={errors.password?.message}
          {...register("password", {
            required: "Password is required",
          })}
        />
        <div className="-mt-2 text-end">
          <Link to="/reset-password" className="text-sm font-semibold text-brand hover:underline">
            Forgot password?
          </Link>
        </div>
        {mutation.isError && (
          <div className="flex items-center gap-2 rounded-xl bg-red-500/10 px-4 py-3 text-sm text-red-500">
            <AlertCircle size={18} className="shrink-0" />
            {getErrorMessage(mutation.error)}
          </div>
        )}

        <Button type="submit" loading={mutation.isPending} className="w-full">
          <LogIn size={18} /> Sign In
        </Button>
      </form>

      <p className="mt-6 text-center text-sm text-muted">
        New user?{" "}
        <Link to="/register" className="font-semibold text-brand hover:underline">
          Create an account
        </Link>
      </p>
    </>
  );
}

export default Login;