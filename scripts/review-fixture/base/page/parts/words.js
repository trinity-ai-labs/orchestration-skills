// How amounts, days and moments read on the page.

const MINUTE = 60;
const HOUR = 60 * MINUTE;
const DAY = 24 * HOUR;

export function ago(moment) {
  const passed = Math.max(0, Date.now() / 1000 - moment);
  if (passed < MINUTE) return "just now";
  if (passed < HOUR) return many(Math.floor(passed / MINUTE), "minute") + " ago";
  if (passed < DAY) return many(Math.floor(passed / HOUR), "hour") + " ago";
  return many(Math.floor(passed / DAY), "day") + " ago";
}

export function many(count, word) {
  return `${count} ${word}${count === 1 ? "" : "s"}`;
}

export function when(moment) {
  return new Date(moment * 1000).toLocaleString("en-GB", {
    day: "numeric", month: "short", hour: "2-digit", minute: "2-digit",
  });
}

// "2024-05-03" as "3 May".
export function day(text) {
  const [year, month, date] = text.split("-").map(Number);
  return new Date(year, month - 1, date).toLocaleDateString("en-GB", { day: "numeric", month: "short" });
}

export function amount(value, unit) {
  return `${value.toLocaleString("en-GB", { maximumFractionDigits: 2 })} ${unit}`;
}
