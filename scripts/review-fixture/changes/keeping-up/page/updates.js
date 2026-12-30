import { me, offer, refresh, tell, watch } from "./board.js";
import { send } from "./send.js";

const panel = document.createElement("div");
panel.innerHTML = `
  <p><button hidden></button></p>
  <h2>Updates</h2>
  <ul></ul>`;
document.querySelector("#side").append(panel);

const fresh = panel.querySelector("button");
const lines = panel.querySelector("ul");
let shown = [];

offer({
  name: "follow",
  when: () => true,
  label: (report) => (report.following ? "Stop following" : "Follow"),
  run: (report) => send("POST", `/reports/${report.id}/follow`, { on: !report.following }),
});

watch(async (reports) => {
  const [{ upto }, updates] = await Promise.all([send("GET", "/seen"), send("GET", "/updates")]);
  shown = reports;
  const count = reports.filter(({ id, person_id }) => id > upto && person_id !== me.id).length;
  fresh.hidden = count === 0;
  fresh.textContent = `${count} new, mark as seen`;
  lines.replaceChildren(
    ...updates.map(({ title, at, name, said }) =>
      Object.assign(document.createElement("li"), {
        textContent: `${title}: ${name} ${said}, ${at}`,
      }),
    ),
  );
});

fresh.addEventListener("click", async () => {
  tell("");
  try {
    await send("POST", "/seen", { upto: shown[0].id });
    await refresh();
  } catch (error) {
    tell(error.message);
  }
});
