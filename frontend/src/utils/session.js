export function getStoredUser() {
  try {
    return JSON.parse(localStorage.getItem("user"));
  } catch {
    return null;
  }
}


export const getRestaurantId = () => {
  const u = getStoredUser();
  return u?.profile?.id ?? u?.id ?? null;
};


export const getCharityId = () => {
  const u = getStoredUser();
  return u?.profile?.id ?? u?.id ?? null;
};


export const getVolunteerId = () => {
  const u = getStoredUser();
  return u?.profile?.id ?? u?.id ?? null;
};