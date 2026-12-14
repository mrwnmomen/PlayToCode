// Work only with DOM text nodes. Uploaded C++ and instructor text are untrusted.
export function showPreview(root, levels, levelIndex, questionIndex, navigate) {
  const level = levels[levelIndex];
  const q = level.questions[questionIndex];
  const ordered = ["order", "blocks"].includes(q.type);
  const typed = q.type === "typed";
  const slots =
    q.type === "blocks"
      ? (q.code || "").split("___").length - 1
      : q.options.length;
  const selected = [];
  const node = (tag, copy) => {
    const el = document.createElement(tag);
    el.textContent = copy;
    return el;
  };
  const action = (label, fn) => {
    const el = node("button", label);
    el.onclick = fn;
    return el;
  };
  const intro = node("details", "");
  intro.append(
    node("summary", level.title),
    node("p", level.intro),
    node("pre", level.example),
  );
  const code = node("pre", q.code);
  const choices = node("div", "");
  const feedback = node("p", "");
  feedback.setAttribute("role", "status");
  const input = node("input", "");
  input.placeholder = "Type the missing code";
  input.setAttribute("aria-label", input.placeholder);
  const count = node(
    "small",
    "Level " +
      (levelIndex + 1) +
      " of " +
      levels.length +
      " · Question " +
      (questionIndex + 1) +
      " of " +
      level.questions.length,
  );
  const check = action("Check answer", () => {
    const correct = typed
      ? input.value.trim() === q.options[0].trim()
      : ordered
        ? JSON.stringify(selected) === JSON.stringify(q.correctOrder)
        : selected[0] === q.answer;
    feedback.textContent =
      (correct ? "Correct. " : "Try again. ") +
      (q.optionFeedback?.[selected[0]] || q.explanation);
    feedback.className = correct ? "correct" : "retry";
  });
  function draw() {
    feedback.textContent = "";
    let i = 0;
    code.textContent =
      q.type === "order"
        ? selected.map((id) => q.options[id]).join("\n")
        : (q.code || "").replaceAll(
            "___",
            () => (typed ? input.value : q.options[selected[i++]]) || "___",
          );
    code.hidden = !code.textContent;
    check.disabled = typed
      ? !input.value.trim()
      : selected.length !== (ordered ? slots : 1) || !selected.length;
    if (typed) return;
    choices.replaceChildren(
      ...q.options.map((text, id) => {
        const position = selected.indexOf(id);
        const el = action(
          (ordered && position >= 0 ? position + 1 + ". " : "") + text,
          () => {
            if (!ordered) selected.splice(0, 1, id);
            else if (position >= 0) selected.splice(position, 1);
            else if (selected.length < slots) selected.push(id);
            draw();
          },
        );
        el.setAttribute("aria-pressed", String(position >= 0));
        return el;
      }),
    );
  }
  input.oninput = draw;
  const next = action("Next question", () => {
    if (questionIndex + 1 < level.questions.length)
      navigate(levelIndex, questionIndex + 1);
    else navigate((levelIndex + 1) % levels.length, 0);
  });
  if (questionIndex + 1 === level.questions.length)
    next.textContent =
      levelIndex + 1 === levels.length ? "Restart preview" : "Next level";
  root.replaceChildren(
    count,
    intro,
    node("h3", q.prompt),
    code,
    typed ? input : choices,
    action("Show hint", () => {
      feedback.textContent = q.hint;
      feedback.className = "";
    }),
    check,
    feedback,
    next,
  );
  draw();
}
