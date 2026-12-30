import { refresh, tell } from "./board.js";
import { send } from "./send.js";

const form = document.querySelector("#filing");
const { title, detail, kind, private: hidden } = form.elements;

export async function fillKinds() {
  const kinds = await send("GET", "/kinds");
  kind.replaceChildren(...kinds.map(({ name, label }) => new Option(label, name)));
}

form.addEventListener("submit", async (event) => {
  event.preventDefault();
  const button = form.querySelector("button");
  tell("");
  button.disabled = true;
  try {
    await send("POST", "/reports", {
      title: title.value,
      detail: detail.value,
      kind: kind.value,
      private: hidden.checked,
    });
    form.reset();
    await refresh();
  } catch (error) {
    tell(error.message);
  } finally {
    button.disabled = false;
  }
});
