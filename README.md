# Wolf Pack 🐺 x MaBine_Pazed

**Zambia Ku-Chalo 🇿🇲** · An artist website with a fan wall, music player and private admin dashboard.

![Wolf Pack design concept: gold wolf on navy night](hero.jpg)
*Design artwork that sets the look of the site.*

## The project
Torry and Xswae needed one home for their music and story, manageable from a phone with no paid server.

- **Visitors:** music with genre filter, videos, three story chapters, gallery, shows, comments, likes, booking and fan list
- **Artist:** login, uploads, editing, replies, fan export, simple stats and sitemap download
- **Stack:** HTML, CSS and JavaScript, Supabase (database, login, storage), GitHub Pages

## Design
| Item | Choice |
|---|---|
| Colours | Navy black `#050A18`, deep navy `#0B1B3A`, gold `#D4AF37`, cream `#FFF3D6` |
| Fonts | Cinzel (headings), Kaushan Script (signature), Manrope (body) |
| Details | Zambian-inspired geometric border, grain, gold glow, spinning vinyl player, bottom navigation |

## Files
| File | Purpose |
|---|---|
| `index.html` | Public website |
| `admin.html` | Artist dashboard |
| `wolfpack_setup.sql` | Tables, security and storage |
| `seo_update.sql` | SEO columns |
| `wolf.webp`, `artist.webp`, `hero.jpg`, `favicon.png` | Images |
| `robots.txt`, `sitemap.xml` | Search engines |

## Implementation guide
1. **Database:** create a Supabase project, then run `wolfpack_setup.sql` and `seo_update.sql` once each in SQL Editor.
2. **Admin user:** in Authentication, add the artist with Auto Confirm. Then run:
   ```sql
   insert into public.admins select id from auth.users where email = 'ARTIST_EMAIL';
   ```
   Turn off new user sign-ups.
3. **Connect:** put the Project URL and **publishable** key in `index.html` and `admin.html`. Never use the secret key.
4. **Publish:** upload the files to the repository, then open Settings → Pages → Deploy from a branch → `main`, `/ (root)`.
5. **Auth URLs:** in Supabase, set Site URL to `https://mwizak9.github.io/wolfpack/` and add the `admin.html` address to Redirect URLs.
6. **Search:** add the site to Google Search Console, verify with the HTML tag and submit `sitemap.xml`. `robots.txt` only takes effect at the domain root.
7. **Tracking (optional):** replace the Google Analytics, Meta and TikTok ID placeholders in `index.html`.

## Test checklist
- [ ] Admin login works
- [ ] An uploaded song plays on the site
- [ ] A new story appears under its chapter
- [ ] A comment and a reply both show
- [ ] A booking message reaches the dashboard
- [ ] Share links open the right item

## Security
Row Level Security lets the public read content and send comments, messages and sign-ups. Only listed admins can change content or read messages and fans. The publishable key is designed to be public.

## Roadmap
Email alerts, installable app, content calendar, ads and profile verification.

## Credits
Developer and story-teller: [@plug_pazed_niMK](https://t.me/plug_pazed_niMK) · Shout out @bastoner_pandola

Copyright © 2014 Wolf Pack x MaBine_Pazed
