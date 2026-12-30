import { offer, me, refresh } from "./board.js";
import { send } from "./send.js";

const dialog = document.createElement("dialog");
dialog.innerHTML = `
  <h2>Hand over</h2>
  <form>
    <label for="to">To</label>
    <select id="to"></select>
    <label for="note">Note for them, if they need one</label>
    <textarea id="note" maxlength="300"></textarea>
    <p class="problem" role="alert"></p>
    <button>Hand it over</button>
    <button type="button">Cancel</button>
  </form>`;
document.body.append(dialog);

const form = dialog.querySelector("form");
const problem = dialog.querySelector(".problem");
const to = document.querySelector("#to");
const note = document.querySelector("#note");
let chosen = null;

function close() {
  chosen = null;
  dialog.close();
}

offer({
  name: "handover",
  when: (report) => me.desk && report.state === "open",
  label: () => "Hand over",
  async run(report) {
    if (chosen) return;
    chosen = report;
    try {
      const staff = await send("GET", "/desk");
      const others = staff.filter(({ id }) => id !== report.holder_id);
      to.replaceChildren(...others.map(({ id, name }) => new Option(name, id)));
    } catch (error) {
      chosen = null;
      throw error;
    }
    note.value = "";
    problem.textContent = "";
    dialog.showModal();
  },
});

dialog.querySelector("button[type=button]").addEventListener("click", close);

form.addEventListener("submit", async (event) => {
  event.preventDefault();
  try {
    await send("POST", `/reports/${chosen.id}/handover`, {
      to: Number(to.value),
      note: note.value,
    });
    close();
    await refresh();
  } catch (error) {
    problem.textContent = error.message;
  }
});
