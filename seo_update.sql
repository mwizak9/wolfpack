alter table public.songs add column if not exists seo_title text, add column if not exists seo_description text, add column if not exists keywords text, add column if not exists image_alt text;
alter table public.stories add column if not exists seo_title text, add column if not exists seo_description text, add column if not exists keywords text, add column if not exists image_alt text;
notify pgrst, 'reload schema';
