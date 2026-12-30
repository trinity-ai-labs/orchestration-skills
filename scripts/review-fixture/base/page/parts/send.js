// Ask the server, and send it things.

const PATIENCE = 8000;
const PAUSES = [1000, 2500];

// The server did not answer: nobody can say yet whether it heard.
export class Unreachable extends Error {
  constructor() {
    super("The centre cannot be reached just now.");
  }
}

// The server answered, and said no.
export class Refusal extends Error {
  constructor(words, status) {
    super(words);
    this.status = status;
  }
}

let ended = () => {};
export function onEnded(what) {
  ended = what;
}

async function ask(path, options) {
  let answer;
  let body;
  try {
    answer = await fetch("/api" + path, { ...options, signal: AbortSignal.timeout(PATIENCE) });
    body = await answer.json();
  } catch {
    throw new Unreachable();
  }
  if (answer.status >= 500) throw new Unreachable();
  if (answer.status === 401) ended();
  if (!answer.ok) throw new Refusal(body.problem, answer.status);
  return body;
}

export function get(path, values = {}) {
  const given = Object.entries(values).filter(([, value]) => value !== undefined && value !== "");
  const query = new URLSearchParams(given).toString();
  return ask(path + (query ? "?" + query : ""), {});
}

// Try a few times under one key, so that a request which did arrive is not carried out again.
export async function send(path, body = {}, key = crypto.randomUUID()) {
  const options = {
    method: "POST",
    headers: { "Content-Type": "application/json", "X-Once": key },
    body: JSON.stringify(body),
  };
  for (const pause of PAUSES) {
    try {
      return await ask(path, options);
    } catch (problem) {
      if (!(problem instanceof Unreachable)) throw problem;
    }
    await new Promise(done => setTimeout(done, pause));
  }
  return ask(path, options);
}
