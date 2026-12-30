import { ask } from "../parts/dialog.js";
import { button, el } from "../parts/dom.js";
import { choices, field } from "../parts/forms.js";
import { go } from "../parts/frame.js";
import { warn } from "../parts/notice.js";
import { get, send } from "../parts/send.js";
import { may, person } from "../parts/session.js";
import { day } from "../parts/words.js";

const NAMES = { morning: "Morning", afternoon: "Afternoon", night: "Night" };

const then = promise => promise.then(() => go()).catch(problem => warn(problem.message));

const weekday = text => {
  const [year, month, date] = text.split("-").map(Number);
  return new Date(year, month - 1, date).toLocaleDateString("en-GB", { weekday: "long" });
};

async function putDown(date, part) {
  const { people } = await get("/rota/people");
  ask(`${NAMES[part]} of ${day(date)}`, [
    field("Who", choices("person", people.map(each => [each.id, each.name]), person().id)),
  ], "Put them down", async given => {
    await send("/rota", { day: date, part, person: Number(given.person) });
    go();
  });
}

function shift(date, today, { part, wanted, people }) {
  const open = date >= today;
  const mine = people.find(each => each.person_id === person().id);
  const missing = wanted - people.length;
  return el("div", { class: "shift" },
    el("h3", {}, NAMES[part]),
    el("ul", { class: "plain" }, people.map(each => el("li", { class: "row apart" }, each.person,
      open && (each === mine || may("rota.others"))
        ? button("Take off", () => then(send(`/rota/${each.id}/off`)), {
          class: "light", "aria-label": `Take ${each.person} off the ${part} of ${day(date)}`,
        }) : ""))),
    open && missing > 0 ? el("p", {}, el("span", { class: "tag warn" }, `${missing} more wanted`)) : "",
    el("div", { class: "row" },
      open && !mine ? button("I can", () => then(send("/rota", { day: date, part })), {
        class: "light", "aria-label": `I can do the ${part} of ${day(date)}`,
      }) : "",
      open && may("rota.others") ? button("Somebody else", () =>
        putDown(date, part).catch(problem => warn(problem.message)), {
        class: "light", "aria-label": `Put somebody down for the ${part} of ${day(date)}`,
      }) : ""));
}

export async function rota(box, values) {
  const week = await get("/rota", { day: values.day });
  box.append(
    el("div", { class: "row apart" },
      el("h1", {}, "Rota"),
      el("div", { class: "row" },
        el("a", { href: `#/rota?day=${week.before}` }, "Week before"),
        el("a", { href: "#/rota" }, "This week"),
        el("a", { href: `#/rota?day=${week.after}` }, "Week after"))),
    ...week.days.map(each => el("section", { class: each.day === week.today ? "day today" : "day" },
      el("h2", {}, `${weekday(each.day)}, ${day(each.day)}`),
      el("div", { class: "shifts" }, each.shifts.map(one => shift(each.day, week.today, one))))));
}
