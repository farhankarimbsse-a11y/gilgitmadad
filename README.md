# GilgitMadad

Gilgit-Baltistan ke liye live maloomat: sarak, khabar, khoon, gumshuda, emergency, mausam.

## Files
- `index.html` : website (abhi demo, data sirf isi phone mein rehta hai)
- `gilgitmadad_setup.sql` : Supabase database setup (abhi test nahi hua, website se jura nahi)

## GitHub par lagana
1. Zip kholein (extract karein).
2. Naya Public repository `gilgitmadad` banayein.
3. Add file > Upload files se teeno files upload karein (zip nahi), phir Commit.
4. Settings > Pages > Deploy from a branch > main, / (root) > Save.

## Asli website ke liye
1. supabase.com par project banayein, SQL Editor mein setup file Run karein.
2. Authentication mein apna admin user banayein aur naye sign up band karein.
3. SQL Editor: `insert into admins select id from auth.users where email = 'AAP_KA_EMAIL';`
4. Project URL aur anon key se website ko jorna baqi hai.

Password ya service_role / secret key kabhi GitHub par na daalein.
