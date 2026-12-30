import { start, tell } from "./board.js";
import { fillKinds } from "./filing.js";
import "./handover.js";
import "./manage.js";
import "./urgent.js";
import "./history.js";
import "./progress.js";
import { send } from "./send.js";

const signIn = document.querySelector("#sign-in");

signIn.addEventListener("submit", async (event) => {
  event.preventDefault();
  try {
    await send("POST", "/sign-in", Object.fromEntries(new FormData(signIn)));
    location.reload();
  } catch (error) {
    tell(error.message);
  }
});

document.querySelector("#sign-out").addEventListener("click", async () => {
  await send("POST", "/sign-out");
  location.reload();
});

async function open() {
  let person;
  try {
    person = await send("GET", "/me");
  } catch (error) {
    signIn.hidden = false;
    if (error.status !== 401) tell(error.message);
    return;
  }
  document.querySelector("#name").textContent = person.name;
  document.querySelector("#calendar").href = person.calendar;
  document.querySelector("#who").hidden = false;
  document.querySelector("main").hidden = false;
  await fillKinds();
  await start(person);
}

open();
