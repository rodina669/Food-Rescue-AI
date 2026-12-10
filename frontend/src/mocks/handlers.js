import {
  authHandlers,
  restaurantHandlers,
  charityHandlers,
  volunteerHandlers,
  accountHandlers,
} from "./apiHandlers";

//When bavkend -> VITE_USE_MOCKS=false
const useMocks = import.meta.env.VITE_USE_MOCK === "true";

export const handlers = useMocks
  ? [
      ...authHandlers,
      ...restaurantHandlers,
      ...charityHandlers,
      ...volunteerHandlers,
      ...accountHandlers,
    ]
  : [];