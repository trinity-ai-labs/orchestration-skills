import { me, offer, refresh } from "./board.js";
import { send } from "./send.js";

const dialog = document.createElement("dialog");
dialog.innerHTML = `
  <h2>Withdraw report</h2>
  <form>
    <label for="note">Why, if you want to say</label>
    <textarea id="note" maxlength="300"></textarea>
    <p class="problem" role="alert"></p>
    <button>Withdraw it</button>
    <button type="button">Cancel</button>
  </form>`;
document.body.append(dialog);

const problem = dialog.querySelector(".problem");
const note = document.querySelector("#note");
let withdrawing;

offer({
  name: "withdraw",
  when: (report) => report.state === "open" && report.person_id === me.id,
  label: () => "Withdraw",
  run(report) {
    withdrawing = report.id;
    note.value = "";
    problem.textContent = "";
    dialog.showModal();
  },
});

dialog.querySelector("button[type=button]").addEventListener("click", () => dialog.close());

dialog.querySelector("form").addEventListener("submit", async (event) => {
  event.preventDefault();
  try {
    await send("POST", `/reports/${withdrawing}/withdraw`, { note: note.value });
    dialog.close();
    await refresh();
  } catch (error) {
    problem.textContent = error.message;
  }
});
