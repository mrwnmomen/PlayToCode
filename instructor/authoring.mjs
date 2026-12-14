// Pure authoring operations shared by the editor and its checks.
const requireThat = (ok, message) => {
  if (!ok) throw Error(message);
};

export function unitForLesson(campaign, lesson) {
  const unit = campaign.units.find((unit) => unit.lessons.includes(lesson));
  requireThat(unit, "The selected level no longer belongs to this campaign.");
  return unit;
}

export function addLevel(campaign, selectedLesson, nextLesson) {
  unitForLesson(campaign, selectedLesson).lessons.push(nextLesson);
  return campaign.units.flatMap((unit) => unit.lessons).indexOf(nextLesson);
}

export function removeOption(question, index) {
  requireThat(question.options.length > 2, "Keep at least two options.");
  requireThat(
    Number.isInteger(index) && index >= 0 && index < question.options.length,
    "Option unavailable.",
  );
  if (!["order", "blocks"].includes(question.type)) {
    requireThat(
      question.answer !== index,
      "Choose another correct answer before removing this option.",
    );
  } else {
    requireThat(
      Array.isArray(question.correctOrder),
      "Set a valid correct order before editing its options.",
    );
  }
  question.options.splice(index, 1);
  question.optionFeedback?.splice(index, 1);
  if (["order", "blocks"].includes(question.type)) {
    question.correctOrder = question.correctOrder
      .filter((value) => value !== index)
      .map((value) => (value > index ? value - 1 : value));
    delete question.answer;
  } else if (question.answer > index) {
    question.answer--;
  }
}

export function appendOption(question) {
  requireThat(
    question.options.length < (question.type === "blocks" ? 12 : 8),
    "Maximum eight options.",
  );
  const index = question.options.length;
  let number = index + 1;
  let label;
  do {
    label = `New option ${number++}`;
  } while (question.options.includes(label));
  if (["order", "blocks"].includes(question.type)) {
    requireThat(
      Array.isArray(question.correctOrder),
      "Set a valid correct order before editing its options.",
    );
    if (question.type === "order") question.correctOrder.push(index);
  }
  question.options.push(label);
  question.optionFeedback?.push("Explain this option");
}

export function validateImport(campaign) {
  const record = (value, label) =>
    requireThat(
      value && typeof value === "object" && !Array.isArray(value),
      `Invalid ${label}.`,
    );
  const text = (value, label, limit = 5000) => {
    requireThat(
      typeof value === "string" &&
        value.trim().length > 0 &&
        value.length <= limit,
      `${label} is missing or too long.`,
    );
    return value.trim();
  };
  const ids = new Set();
  const id = (value, label) => {
    value = text(value, label, 100);
    requireThat(
      /^[a-zA-Z0-9_-]+$/.test(value),
      `${label} may contain letters, digits, underscores and hyphens.`,
    );
    requireThat(!ids.has(value), `Duplicate ID: ${value}.`);
    ids.add(value);
  };
  const list = (value, label, max) =>
    requireThat(
      Array.isArray(value) && value.length >= 1 && value.length <= max,
      `${label} needs 1–${max} entries.`,
    );
  const bytes = (value) =>
    new TextEncoder().encode(JSON.stringify(value)).length;
  record(campaign, "campaign");
  requireThat(
    campaign.schemaVersion === 1,
    "Expected campaign schemaVersion 1.",
  );
  id(campaign.id, "Campaign ID");
  text(campaign.title, "Campaign title", 160);
  list(campaign.units, "Campaign units", 40);
  let count = 0;
  for (const unit of campaign.units) {
    record(unit, "unit");
    id(unit.id, "Unit ID");
    text(unit.title, "Unit title", 160);
    text(unit.description, "Unit description");
    list(unit.lessons, "Unit levels", 30);
    for (const lesson of unit.lessons) {
      record(lesson, "level");
      id(lesson.id, "Level ID");
      text(lesson.title, "Level title", 160);
      text(lesson.description, "Level description");
      text(lesson.intro, "Teaching introduction");
      requireThat(
        lesson.example == null || typeof lesson.example === "string",
        "Example code must be text.",
      );
      requireThat(
        Array.isArray(lesson.concepts) &&
          lesson.concepts.every(
            (value) => typeof value === "string" && value.length <= 100,
          ),
        "Level concepts must be a list of text tags.",
      );
      list(lesson.questions, "Level questions", 30);
      for (const question of lesson.questions) {
        record(question, "question");
        id(question.id, "Question ID");
        requireThat(
          ["choice", "output", "blank", "order", "typed", "blocks"].includes(
            question.type,
          ),
          "Unknown question interaction.",
        );
        text(question.prompt, "Question");
        text(question.hint, "Hint");
        text(question.explanation, "Explanation");
        if (question.code != null) text(question.code, "Code", 10000);
        requireThat(
          Array.isArray(question.options) &&
            (question.type === "typed"
              ? question.options.length === 1
              : question.options.length >= 2 &&
                question.options.length <=
                  (question.type === "blocks" ? 12 : 8)),
          "Check the number of answers.",
        );
        if (question.type === "blocks")
          requireThat(
            question.code
              ?.split("\n")
              .every(
                (line) =>
                  !line.includes("___") || /^___(?: *\{)?$/.test(line.trim()),
              ),
            "Place each ___ on a separate line, optionally followed by {.",
          );
        if (question.type === "typed")
          requireThat(
            question.code?.split("___").length === 2,
            "Use one ___ in the code for a typed answer.",
          );
        const options = question.options.map((value) =>
          text(value, "Option", 3000),
        );
        requireThat(
          new Set(options).size === options.length,
          "Answer options must be distinct.",
        );
        if (["order", "blocks"].includes(question.type)) {
          requireThat(
            Array.isArray(question.correctOrder) &&
              (question.type === "blocks"
                ? question.correctOrder.length >= 2 &&
                  question.correctOrder.length ===
                    question.code?.split("___").length - 1
                : question.correctOrder.length === options.length) &&
              new Set(question.correctOrder).size ===
                question.correctOrder.length &&
              question.correctOrder.every(
                (value) =>
                  Number.isInteger(value) &&
                  value >= 0 &&
                  value < options.length,
              ),
            "Use one distinct option number per slot or line.",
          );
        } else {
          requireThat(
            Number.isInteger(question.answer) &&
              question.answer >= 0 &&
              question.answer < options.length,
            "Choose a valid correct answer.",
          );
        }
        if (question.optionFeedback != null) {
          requireThat(
            Array.isArray(question.optionFeedback) &&
              question.optionFeedback.length === options.length,
            "Feedback must match the answer options.",
          );
          question.optionFeedback.forEach((value) =>
            text(value, "Option feedback"),
          );
        }
        requireThat(
          ++count <= 1200,
          "A campaign can contain at most 1200 questions.",
        );
      }
      requireThat(
        bytes(lesson) < 250000,
        "A level must be smaller than 250 KB.",
      );
    }
  }
  requireThat(
    bytes(campaign) < 850000,
    "Campaign must be smaller than 850 KB.",
  );
  return campaign;
}
