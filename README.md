# Quiz by pavle

A Serbian daily 2D quiz built as a single-page, canvas-based web app. Enter a nickname, choose a city, and help the runner jump over famous landmarks by answering questions correctly.

## How to Play

1. Enter a nickname of up to 10 characters.
2. Choose one of six cities:
   - Beograd (Nikola Tesla)
   - Zagreb (Luka Modrić)
   - Sarajevo (Edin Džeko)
   - Madrid (Carlos Alcaraz)
   - Pariz (Kylian Mbappé)
   - Rim (Julius Caesar)
3. Answer up to 10 questions per day. Each question has a 10-second limit.

- Click an answer or press keys **1–4**.
- A correct answer earns up to 100 points. The value starts at 100 and gradually decreases to 10 after the first second.
- An incorrect answer or expired timer earns 0 points.
- Each nickname can play once per Central European day (`Europe/Belgrade`).
- Every player receives the same set of questions on a given day, regardless of the selected city.
- The game stores a local copy of pending scores and retries submission the next time the app loads.

## Leaderboards

The page displays three Top 10 lists:

- **Top points**: highest total score for the current day
- **Fastest answers**: shortest fastest-correct-answer time
- **Streak**: consecutive days on which the nickname has played

If a score is outside the visible Top 10, the player's own position is shown below the relevant list.

## Admin

The **Admin** button opens the calendar (password-protected). Questions can be added, edited, and deleted from today up to 30 days ahead, with up to 10 questions per day. The same question cannot be reused.

If no questions are available for a given day, the game selects them from the built-in question bank.

## Technology

- Vanilla HTML, CSS, JavaScript, and Canvas
- Supabase REST API and PostgreSQL functions
- Responsive layout with support for reduced-motion preferences
- Netlify hosting
- Optional Telegram notifications

| File | Purpose |
|---|---|
| `index.html` | Complete application |
| `supabase.sql` | Questions, scores, access rules, and `submit_score` |
| `supabase-telegram.sql` | Optional Telegram notifications and IP/nickname checks |
| `netlify.toml` | Publishing configuration |

---

&copy; 2026 [Quiz by pavle](https://www.instagram.com/_pericpavle/)
