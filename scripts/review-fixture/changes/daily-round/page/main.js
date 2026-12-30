import { button, el } from "./parts/dom.js";
import { begin } from "./parts/frame.js";
import { warn } from "./parts/notice.js";
import * as outbox from "./parts/outbox.js";
import { onEnded } from "./parts/send.js";
import { may, person, signOut, start } from "./parts/session.js";
import { activity } from "./screens/activity.js";
import { admit } from "./screens/admit.js";
import { animal } from "./screens/animal.js";
import { animals } from "./screens/animals.js";
import { appointments } from "./screens/appointments.js";
import { gifts } from "./screens/gifts.js";
import { jobs } from "./screens/jobs.js";
import { mine } from "./screens/mine.js";
import { overview } from "./screens/overview.js";
import { past } from "./screens/past.js";
import { people } from "./screens/people.js";
import { round } from "./screens/round.js";
import { rota } from "./screens/rota.js";
import { signIn } from "./screens/signin.js";
import { supplies } from "./screens/supplies.js";

// In the order of the header. A screen without a name is reached from another one.
const SCREENS = [
  { path: "/today", name: "Today", action: "overview", draw: overview },
  { path: "/round", name: "Round", action: "round.read", draw: round },
  { path: "/animals", name: "Animals", action: "animals.read", draw: animals },
  { path: "/animals/new", action: "animals.admit", draw: admit },
  { path: "/animals/:id/history", action: "history", draw: past },
  { path: "/animals/:id", action: "animals.read", draw: animal },
  { path: "/appointments", name: "Appointments", action: "appointments.read", draw: appointments },
  { path: "/jobs", name: "Jobs", action: "jobs.read", draw: jobs },
  { path: "/rota", name: "Rota", action: "rota.read", draw: rota },
  { path: "/supplies", name: "Supplies", action: "supplies.read", draw: supplies },
  { path: "/gifts", name: "Gifts", action: "gifts", draw: gifts },
  { path: "/people", name: "People", action: "people", draw: people },
  { path: "/activity", name: "Activity", action: "activity", draw: activity },
  { path: "/mine", action: "mine", draw: mine },
];

function header(screens) {
  document.querySelector("nav").append(...screens
    .filter(screen => screen.name)
    .map(screen => el("a", { href: "#" + screen.path }, screen.name)));
  document.querySelector(".who").append(
    may("mine") ? el("a", { href: "#/mine" }, person().name) : el("span", {}, "Wall screen"),
    button("Sign out", () => signOut().catch(problem => warn(problem.message)), { class: "light" }));
}

async function run() {
  onEnded(() => {
    outbox.forget();
    location.reload();
  });
  if (!(await start())) return begin([{ path: ".*", draw: signIn }]);
  const screens = SCREENS.filter(screen => may(screen.action));
  header(screens);
  if (may("doses.give")) outbox.begin();
  return begin(screens);
}

run().catch(problem => warn(problem.message + " Load the page again in a moment."));
