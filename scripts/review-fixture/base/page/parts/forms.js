import { el } from "./dom.js";

export function field(label, input, hint) {
  return el("label", {}, label, hint && el("small", {}, hint), input);
}

export function choices(name, options, chosen, attributes = {}) {
  return el("select", { name, ...attributes }, options.map(([value, words]) =>
    el("option", { value, selected: String(value) === String(chosen) }, words)));
}

// Send a form with `work`, which is given what was filled in. Nothing can be pressed or changed
// until it is done; then the form is empty again, or says what the matter was.
export function onSend(form, work) {
  const problem = el("p", { class: "problem", role: "alert" });
  form.append(problem);
  form.addEventListener("submit", async event => {
    event.preventDefault();
    const given = Object.fromEntries(new FormData(form));
    const parts = form.querySelectorAll("fieldset, button");
    problem.textContent = "";
    for (const part of parts) part.disabled = true;
    try {
      await work(given);
      form.reset();
    } catch (trouble) {
      problem.textContent = trouble.message;
    } finally {
      for (const part of parts) part.disabled = false;
    }
  });
  return form;
}
