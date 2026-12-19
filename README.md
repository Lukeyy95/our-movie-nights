# Our Movie Nights

A mobile-first shared film and series watchlist. Includes a random picker, genre/type/mood filters, watched history, favourites and separate ratings for each signed-in person.

## What you need
- A free Supabase project
- A GitHub account (GitHub Pages is a free way to host the site)

## 1. Set up the shared database
1. Create a project at https://supabase.com.
2. Open **SQL Editor** in your Supabase dashboard.
3. Paste in the contents of `setup.sql` and run it.
4. In **Project Settings → API**, copy the Project URL and the `anon` / publishable public key.
5. In **Authentication → URL Configuration**, add your eventual GitHub Pages URL to the allowed redirect URLs. During testing you can also allow `http://localhost:8000`.

## 2. Connect the site
Edit `config.js` and replace the two placeholder values with your Supabase Project URL and anon/public key. Never use a `service_role` secret key in browser code.

## 3. Test locally (optional)
From this folder run `python3 -m http.server 8000`, then open http://localhost:8000. Sign in with your email and follow the magic link.

## 4. Create your shared list
The first person to sign in chooses **Create our list**. The second person signs in and chooses **Join a list**, entering the invite code. To get the invite code, open Supabase → Table Editor → `movie_rooms` and copy the `invite_code` for the newly created room. Share that code privately.

The first account's room is automatically seeded with the starter watchlist. The other person should join that room rather than create another one.

## 5. Publish with GitHub Pages
1. Create a new GitHub repository, e.g. `our-movie-nights`.
2. Upload `index.html`, `config.js`, and `setup.sql` (README optional).
3. In repository **Settings → Pages**, choose **Deploy from a branch**, select `main` and `/ (root)`, then Save.
4. Copy the published URL and add it to Supabase Authentication → URL Configuration (Site URL and Redirect URLs).
5. Open the site on both phones. Each person signs in once; add it to the home screen from the browser menu.

## Notes
- The starter titles are seeded when the first shared room is created.
- Some titles in the original list were ambiguous; they are retained as supplied so you can correct them in the app.
- Supabase free-tier limits and terms can change. This project uses email magic-link authentication and row-level security so each room's list is only visible to its members.
