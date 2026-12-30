import { ask } from "../parts/dialog.js";
import { button, el } from "../parts/dom.js";
import { field } from "../parts/forms.js";
import { go } from "../parts/frame.js";
import { warn } from "../parts/notice.js";
import { get, send } from "../parts/send.js";
import { may } from "../parts/session.js";
import { ago, day } from "../parts/words.js";

const then = promise => promise.then(() => go()).catch(problem => warn(problem.message));

// Also used on an animal's own screen, where the job is about that animal.
export function addJob(animal) {
  ask(animal ? `A job for ${animal.name}` : "Something to be done", [
    field("What", el("input", { name: "words", required: true, maxlength: 300 })),
    field("By", el("input", { name: "due", type: "date" }), "Leave empty where it can wait."),
  ], "Add", async given => {
    await send("/jobs", { ...given, animal: animal ? animal.id : null });
    go();
  });
}

function when(job, today) {
  if (!job.due) return el("span", { class: "tag" }, "Any time");
  if (job.due < today) return el("span", { class: "tag bad" }, `Since ${day(job.due)}`);
  return el("span", { class: job.due === today ? "tag warn" : "tag" }, job.due === today ? "Today" : `By ${day(job.due)}`);
}

const about = job => (job.animal ? [" (", el("a", { href: `#/animals/${job.animal_id}` }, job.animal), ")"] : "");

function openJob(job, today) {
  const drop = () => {
    if (confirm(`Take “${job.words}” off the list, undone?`)) then(send(`/jobs/${job.id}/drop`));
  };
  return el("li", { class: "row apart" },
    el("div", {},
      el("div", {}, job.words, about(job)),
      el("div", { class: "quiet" }, when(job, today), ` ${job.maker}, ${ago(job.made)}`)),
    el("div", { class: "row" },
      button("Done", () => then(send(`/jobs/${job.id}/done`)), { "aria-label": `Done: ${job.words}` }),
      may("jobs.drop") ? button("Drop", drop, { class: "light", "aria-label": `Drop: ${job.words}` }) : ""));
}

const doneJob = job => el("li", { class: "row apart" },
  el("div", {},
    el("div", {}, job.words, about(job)),
    el("div", { class: "quiet" }, `${job.doer}, ${ago(job.done)}`)),
  button("Not done after all", () => then(send(`/jobs/${job.id}/open`)), { class: "light" }));

export async function jobs(box, values) {
  const done = values.state === "done";
  const { jobs: list, today } = await get("/jobs", { state: values.state });
  box.append(
    el("div", { class: "row apart" },
      el("h1", {}, done ? "Jobs done" : "Jobs"),
      button("Add a job", () => addJob(null))),
    el("p", {}, done ? el("a", { href: "#/jobs" }, "What is still to do") : el("a", { href: "#/jobs?state=done" }, "What was done")),
    list.length
      ? el("ul", { class: "plain" }, list.map(job => (done ? doneJob(job) : openJob(job, today))))
      : el("p", {}, done ? "Nothing yet." : "Nothing is left to do."));
}
