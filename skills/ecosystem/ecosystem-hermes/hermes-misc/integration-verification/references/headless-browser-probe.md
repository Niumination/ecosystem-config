# Headless browser probe for local UI behavior

Use when a browser interaction must be verified against a local dev server and interactive browser tooling is unavailable. This proves DOM behavior, not visual correctness.

## Recipe

1. Expose the object under test on `window` from the module that creates it. Keep the app unchanged except for this hook.
2. Add a check function that runs only when the URL carries a marker such as `?check=1`. Create the result element **synchronously** at the start with a placeholder, then fill it with JSON when done:

   ```ts
   const pre = document.createElement("pre");
   pre.id = "result";
   pre.textContent = "running";
   document.body.appendChild(pre);
   // ... await interactions ...
   pre.textContent = JSON.stringify(result, null, 2);
   ```

3. Serve the app. Run Chrome headless with a fresh profile per probe:

   ```bash
   "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
     --headless --disable-gpu --no-sandbox \
     --user-data-dir="$TMPDIR/<probe>-chrome" \
     --dump-dom --virtual-time-budget=10000 \
     "http://127.0.0.1:<port>/?check=1" > "$TMPDIR/<probe>-dom.html" 2>/dev/null
   ```

4. Parse and assert in Python:

   ```python
   import html, json, re
   dom = open(path, encoding="utf-8").read()
   m = re.search(r'<pre id="result">(.*?)</pre>', dom, re.S)
   assert m, "check hook did not produce #result"
   r = json.loads(html.unescape(m.group(1)))
   assert "fatal" not in r, r
   ```

5. Assert the happy path **and** the refusal path. A check that only proves a successful action does not prove a guardrail.

## Pitfalls

- Do not `await` an artificial `setTimeout` inside the check under `--virtual-time-budget`; it can consume the budget and the result element never appears. Register the hook at module load where possible.
- Create the result element before the first `await`. A placeholder in the DOM distinguishes "check never ran" from "check stalled".
- Use a unique `--user-data-dir` per probe; a lock held by another Chrome session yields an empty dump with no useful error.
- Inspect the DOM before assuming failure: the app may have rendered while only the result hook was missing. Check for the marker first, then debug the hook.
- Leave one runnable verifier in the app under test. Do not paste one-off probe scripts into chat.
