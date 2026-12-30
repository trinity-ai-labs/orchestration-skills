import { me, refresh, tell, watch } from "./board.js";
import { send } from "./send.js";

const panel = document.createElement("div");
panel.innerHTML = `
  <h2>People</h2>
  <ul></ul>
  <h2>Days for each kind</h2>
  <form></form>`;
const people = panel.querySelector("ul");
const days = panel.querySelector("form");

function showPeople(everybody) {
  people.replaceChildren(
    ...everybody.map((person) => {
      const line = document.createElement("li");
      line.append(`${person.name}, ${person.flat}${person.active ? "" : ", switched off"} `);
      if (person.id !== me.id) {
        const button = document.createElement("button");
        button.textContent = person.active ? "Switch off" : "Switch on";
        button.addEventListener("click", () =>
          attempt(async () => {
            const active = !person.active;
            showPeople(await send("POST", `/people/${person.id}/active`, { active }));
            await refresh();
          }),
        );
        line.append(button);
      }
      return line;
    }),
  );
}

function showDays(kinds) {
  days.replaceChildren(
    ...kinds.map((kind) => {
      const label = document.createElement("label");
      const input = Object.assign(document.createElement("input"), {
        type: "number", min: 1, max: 90, required: true, name: kind.name, value: kind.days,
      });
      label.append(kind.label, input);
      return label;
    }),
    Object.assign(document.createElement("button"), { textContent: "Save days" }),
  );
}

async function attempt(work) {
  tell("");
  try {
    await work();
  } catch (error) {
    tell(error.message);
  }
}

days.addEventListener("submit", (event) => {
  event.preventDefault();
  attempt(async () => {
    const chosen = [...new FormData(days)].map(([name, value]) => [name, Number(value)]);
    showDays(await send("POST", "/kinds", { days: Object.fromEntries(chosen) }));
    tell("Saved.");
  });
});

watch(async () => {
  if (me.role !== "manager" || panel.isConnected) return;
  const [everybody, kinds] = await Promise.all([send("GET", "/people"), send("GET", "/kinds")]);
  showPeople(everybody);
  showDays(kinds);
  document.querySelector("#side").prepend(panel);
});
