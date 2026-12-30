// Who is signed in on this browser.

import { settle } from "./outbox.js";
import { get, send } from "./send.js";

let me = null;

export async function start() {
  me = (await get("/me")).me;
  return me;
}

export function person() {
  return me;
}

export function may(action) {
  return me !== null && me.may.includes(action);
}

export async function signIn(name, password) {
  await send("/sign-in", { name, password });
  location.reload();
}

export async function signOut() {
  await settle();
  await send("/sign-out");
  location.hash = "";
  location.reload();
}
