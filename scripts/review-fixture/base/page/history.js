import { offer } from "./board.js";
import { send } from "./send.js";

const dialog = document.createElement("dialog");
dialog.innerHTML = `
  <h2>History</h2>
  <ol id="history"></ol>
  <form method="dialog"><button>Close</button></form>`;
document.body.append(dialog);
const lines = document.querySelector("#history");

offer({
  name: "history",
  when: () => true,
  label: () => "History",
  async run(report) {
    const events = await send("GET", `/reports/${report.id}/history`);
    lines.replaceChildren(
      ...events.map(({ at, name, said }) =>
        Object.assign(document.createElement("li"), { textContent: `${at} ${name} ${said}` }),
      ),
    );
    if (!dialog.open) dialog.showModal();
  },
});
