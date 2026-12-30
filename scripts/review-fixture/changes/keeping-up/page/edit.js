import { find, me, offer, refresh } from "./board.js";
import { send } from "./send.js";

const dialog = document.createElement("dialog");
dialog.innerHTML = `
  <h2>Edit report</h2>
  <form>
    <label for="wrong">What is wrong</label>
    <input id="wrong" maxlength="80" required>
    <label for="more">More about it</label>
    <textarea id="more" maxlength="1000"></textarea>
    <p class="problem" role="alert"></p>
    <button>Save</button>
    <button type="button">Cancel</button>
  </form>`;
document.body.append(dialog);

const problem = dialog.querySelector(".problem");
const wrong = document.querySelector("#wrong");
const more = document.querySelector("#more");
let editing;

offer({
  name: "edit",
  when: (report) => report.state === "open" && (me.desk || report.person_id === me.id),
  label: () => "Edit",
  run(report) {
    editing = report.id;
    wrong.value = report.title;
    more.value = report.detail;
    problem.textContent = "";
    dialog.showModal();
  },
});

dialog.querySelector("button[type=button]").addEventListener("click", () => dialog.close());

dialog.querySelector("form").addEventListener("submit", async (event) => {
  event.preventDefault();
  try {
    const { id, revision } = find(editing);
    await send("POST", `/reports/${id}/edit`, {
      title: wrong.value,
      detail: more.value,
      revision,
    });
    dialog.close();
    await refresh();
  } catch (error) {
    problem.textContent = error.message;
  }
});
