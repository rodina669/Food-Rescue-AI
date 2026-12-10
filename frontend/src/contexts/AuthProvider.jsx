import { useState } from "react";
import AuthContext from "./AuthContext";

const readUser = () => {
  try {
    const stored = JSON.parse(localStorage.getItem("user"));
    if (stored?.role) return stored;

    const legacy = JSON.parse(localStorage.getItem("restaurant"));
    if (legacy) return { ...legacy, role: "restaurant" };
    return null;
  } catch {
    return null;
  }
};

function AuthProvider({ children }) {
  const [token, setToken] = useState(() => localStorage.getItem("token"));
  const [user, setUser] = useState(readUser);

  const login = (data) => {
    localStorage.setItem("token", data.token);
    localStorage.setItem("user", JSON.stringify(data.user));
    localStorage.removeItem("restaurant");
    setToken(data.token);
    setUser(data.user);
  };

  const logout = () => {
    localStorage.removeItem("token");
    localStorage.removeItem("user");
    localStorage.removeItem("restaurant");
    setToken(null);
    setUser(null);
  };

  return (
    <AuthContext.Provider value={{ token, user, isAuthenticated: !!token && !!user, login, logout }}>
      {children}
    </AuthContext.Provider>
  );
}

export default AuthProvider;
