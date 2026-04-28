-- ============================================================
--  دليل شبرا - Supabase Database Schema
-- ============================================================

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "postgis"; -- for location queries (optional)

-- ─── Users Profile ──────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS public.users (
  id           UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  name         TEXT,
  email        TEXT,
  phone        TEXT,
  avatar       TEXT,
  is_admin     BOOLEAN DEFAULT FALSE,
  created_at   TIMESTAMPTZ DEFAULT NOW()
);

-- Auto-create profile on signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER LANGUAGE PLPGSQL SECURITY DEFINER AS $$
BEGIN
  INSERT INTO public.users (id, name, email, avatar)
  VALUES (
    NEW.id,
    NEW.raw_user_meta_data->>'full_name',
    NEW.email,
    NEW.raw_user_meta_data->>'avatar_url'
  );
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ─── Categories ─────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS public.categories (
  id             TEXT PRIMARY KEY,
  name           TEXT NOT NULL,
  name_en        TEXT,
  icon           TEXT,
  color_hex      TEXT,
  subcategories  JSONB DEFAULT '[]',
  sort_order     INT DEFAULT 0,
  created_at     TIMESTAMPTZ DEFAULT NOW()
);

-- ─── Places ─────────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS public.places (
  id             UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name           TEXT NOT NULL,
  description    TEXT,
  category_id    TEXT REFERENCES public.categories(id),
  category_name  TEXT,
  address        TEXT,
  district       TEXT,
  lat            DOUBLE PRECISION DEFAULT 30.1286,
  lng            DOUBLE PRECISION DEFAULT 31.2422,
  phone          TEXT,
  whatsapp       TEXT,
  website        TEXT,
  images         JSONB DEFAULT '[]',
  working_hours  JSONB DEFAULT '{}',
  rating         DOUBLE PRECISION DEFAULT 0,
  review_count   INT DEFAULT 0,
  is_verified    BOOLEAN DEFAULT FALSE,
  is_featured    BOOLEAN DEFAULT FALSE,
  is_premium     BOOLEAN DEFAULT FALSE,
  status         TEXT DEFAULT 'pending' CHECK (status IN ('pending','approved','rejected')),
  added_by       UUID REFERENCES public.users(id),
  created_at     TIMESTAMPTZ DEFAULT NOW(),
  updated_at     TIMESTAMPTZ DEFAULT NOW()
);

-- Index for performance
CREATE INDEX IF NOT EXISTS idx_places_status     ON public.places(status);
CREATE INDEX IF NOT EXISTS idx_places_category   ON public.places(category_id);
CREATE INDEX IF NOT EXISTS idx_places_district   ON public.places(district);
CREATE INDEX IF NOT EXISTS idx_places_rating     ON public.places(rating DESC);
CREATE INDEX IF NOT EXISTS idx_places_featured   ON public.places(is_featured) WHERE is_featured = TRUE;

-- ─── Reviews ────────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS public.reviews (
  id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  place_id    UUID NOT NULL REFERENCES public.places(id) ON DELETE CASCADE,
  user_id     UUID REFERENCES public.users(id),
  user_name   TEXT DEFAULT 'مجهول',
  user_avatar TEXT,
  rating      DOUBLE PRECISION NOT NULL CHECK (rating >= 1 AND rating <= 5),
  comment     TEXT,
  created_at  TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_reviews_place ON public.reviews(place_id);
CREATE UNIQUE INDEX IF NOT EXISTS idx_reviews_user_place ON public.reviews(user_id, place_id);

-- ─── Favorites ──────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS public.favorites (
  id         UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id    UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  place_id   UUID NOT NULL REFERENCES public.places(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, place_id)
);

-- ─── Row Level Security ─────────────────────────────────────────────────────

ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.places ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.favorites ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;

-- Users: can read own, admins read all
CREATE POLICY "users_select_own" ON public.users FOR SELECT USING (auth.uid() = id);
CREATE POLICY "users_update_own" ON public.users FOR UPDATE USING (auth.uid() = id);

-- Places: approved visible to all, pending only for admins
CREATE POLICY "places_select_approved" ON public.places FOR SELECT
  USING (status = 'approved' OR auth.uid() IN (SELECT id FROM public.users WHERE is_admin = TRUE) OR added_by = auth.uid());

CREATE POLICY "places_insert_auth" ON public.places FOR INSERT
  WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "places_update_admin" ON public.places FOR UPDATE
  USING (auth.uid() IN (SELECT id FROM public.users WHERE is_admin = TRUE));

CREATE POLICY "places_delete_admin" ON public.places FOR DELETE
  USING (auth.uid() IN (SELECT id FROM public.users WHERE is_admin = TRUE));

-- Categories: public read
CREATE POLICY "categories_select_all" ON public.categories FOR SELECT USING (TRUE);
CREATE POLICY "categories_manage_admin" ON public.categories FOR ALL
  USING (auth.uid() IN (SELECT id FROM public.users WHERE is_admin = TRUE));

-- Reviews: public read, authenticated write
CREATE POLICY "reviews_select_all" ON public.reviews FOR SELECT USING (TRUE);
CREATE POLICY "reviews_insert_auth" ON public.reviews FOR INSERT WITH CHECK (auth.role() = 'authenticated');
CREATE POLICY "reviews_delete_own" ON public.reviews FOR DELETE USING (user_id = auth.uid());

-- Favorites: own data only
CREATE POLICY "favorites_own" ON public.favorites FOR ALL USING (user_id = auth.uid());

-- ─── Storage Buckets ────────────────────────────────────────────────────────

INSERT INTO storage.buckets (id, name, public) VALUES ('place-images', 'place-images', TRUE) ON CONFLICT DO NOTHING;
INSERT INTO storage.buckets (id, name, public) VALUES ('avatars', 'avatars', TRUE) ON CONFLICT DO NOTHING;

CREATE POLICY "place_images_public_read" ON storage.objects FOR SELECT USING (bucket_id = 'place-images');
CREATE POLICY "place_images_auth_upload" ON storage.objects FOR INSERT WITH CHECK (bucket_id = 'place-images' AND auth.role() = 'authenticated');
CREATE POLICY "avatars_public_read" ON storage.objects FOR SELECT USING (bucket_id = 'avatars');
CREATE POLICY "avatars_own_upload" ON storage.objects FOR INSERT WITH CHECK (bucket_id = 'avatars' AND auth.uid()::TEXT = (storage.foldername(name))[1]);
