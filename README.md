# Quiz by pavle

A Serbian daily 2D quiz. Enter a nickname, choose a city, and jump over its famous buildings by answering correctly.

## How to Play

1. Enter a nickname (up to 10 characters).
2. Choose a city: **Belgrade** (Novak Đoković), **Zagreb** (Luka Modrić), or **Sarajevo** (Edin Džeko).
3. Answer questions, up to 10 per day. Each question has a 10-second time limit. You can click an answer or press keys 1–4.

- A correct answer in the first second earns 100 points, then the value gradually decreases to 10.
- An incorrect answer or an expired timer earns 0 points.
- Each nickname can play once per day. The day is determined according to the Central European time zone.
- All players receive the same set of questions on the same day, regardless of city.

There are three daily Top 10 lists: points, fastest correct answer, and streak (consecutive days played).

## Admin

The **Admin** button opens the calendar (password-protected). Questions can be added, edited, and deleted from today up to 30 days ahead, with up to 10 questions per day. The same question cannot be reused.

If no questions are available for a given day, the game selects them from the built-in question bank.

## Technology

- A single `index.html` file (HTML, CSS, JavaScript, and canvas), with no build step
- [Supabase](https://supabase.com) for questions and results
- Netlify for hosting (TEST)

| File | Purpose |
|---|---|
| `index.html` | Complete application |
| `supabase.sql` | Tables, access rules, and the `submit_score` function |
| `netlify.toml` | Publishing configuration |

---

&copy; 2026 [Quiz by pavle](https://www.instagram.com/_pericpavle/)
