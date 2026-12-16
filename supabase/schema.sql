-- Run this SQL in your Supabase Project -> SQL Editor to create all
-- tables, grants, Row-Level Security (RLS) policies, Realtime publications,
-- and the full Nectar product catalog (idempotent — safe to re-run).

create extension if not exists pgcrypto;

grant usage on schema public to anon, authenticated;

-- 1. Product Catalog
create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  price numeric(10, 2) not null default 0,
  description text not null default 'No description available.',
  image text not null default '',
  rating numeric(3, 2) not null default 4.5,
  review_count integer not null default 0,
  quantity text not null default '',
  section text not null check (section in ('exclusive', 'bestselling', 'groceries', 'beverages')),
  created_at timestamptz not null default now()
);

alter table public.products enable row level security;
grant select on public.products to anon, authenticated;

drop policy if exists "Public read access on products" on public.products;
create policy "Public read access on products"
  on public.products for select
  to anon, authenticated
  using (true);

do $$
begin
  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'products'
  ) then
    alter publication supabase_realtime add table public.products;
  end if;
end $$;

-- 2. User Profiles & Saved Delivery Addresses
create table if not exists public.user_profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  email text,
  photo_url text,
  city text,
  postal_code text,
  place text,
  address jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.user_profiles
  add column if not exists city text,
  add column if not exists postal_code text,
  add column if not exists place text;

alter table public.user_profiles
  drop column if exists zone,
  drop column if exists area;

alter table public.user_profiles enable row level security;
grant select, insert, update on public.user_profiles to authenticated;

drop policy if exists "Users can view own profile" on public.user_profiles;
create policy "Users can view own profile"
  on public.user_profiles for select
  to authenticated
  using (auth.uid() = id);

drop policy if exists "Users can insert own profile" on public.user_profiles;
create policy "Users can insert own profile"
  on public.user_profiles for insert
  to authenticated
  with check (auth.uid() = id);

drop policy if exists "Users can update own profile" on public.user_profiles;
create policy "Users can update own profile"
  on public.user_profiles for update
  to authenticated
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- 3. Orders
create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  items jsonb not null,
  total_amount numeric(10, 2) not null,
  status text not null default 'placed',
  created_at timestamptz not null default now()
);

alter table public.orders enable row level security;
grant select, insert on public.orders to authenticated;

drop policy if exists "Users can insert own orders" on public.orders;
create policy "Users can insert own orders"
  on public.orders for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Users can view own orders" on public.orders;
create policy "Users can view own orders"
  on public.orders for select
  to authenticated
  using (auth.uid() = user_id);

-- 4. Remove older default remote stock products cleanly, then seed full 64-item custom catalog
delete from public.products
where image like 'https://images.unsplash.com/%'
   or image like 'assets/images/1.%'
   or image like 'assets/images/2.%'
   or image like 'assets/images/3.%'
   or image like 'assets/images/4.%'
   or image like 'assets/images/5.%'
   or image like 'assets/images/6.%'
   or image like 'assets/images/apple.png'
   or image like 'assets/images/orange.png'
   or image like 'assets/images/coke.png'
   or image like 'assets/images/dietcoke.png'
   or image like 'assets/images/pepsi.png'
   or image like 'assets/images/sprite.png';

insert into public.products (name, price, description, image, rating, review_count, quantity, section)
select v.name, v.price, v.description, v.image, v.rating, v.review_count, v.quantity, v.section
from (values
  -- Exclusive Offer (12)
  ('Organic Bananas', 4.99, 'Naturally sweet organic Cavendish bananas packed with potassium.', 'assets/images/products/organic_bananas.jpg', 4.8, 128, '7pcs, Bunch', 'exclusive'),
  ('Red Apple', 4.99, 'Crisp, juicy Honeycrisp apples rich in fiber and antioxidants.', 'assets/images/products/red_apple.jpg', 4.9, 210, '1kg, Pack', 'exclusive'),
  ('Gala Apple Pack', 5.49, 'Sweet orchard-picked Gala apples in a family value pack.', 'assets/images/products/gala_apple.jpg', 4.8, 145, '1.5kg, Box', 'exclusive'),
  ('Hass Avocados', 5.49, 'Creamy, buttery Hass avocados ripe and ready to slice.', 'assets/images/products/hass_avocado.jpg', 4.7, 94, '2pcs, Pack', 'exclusive'),
  ('Golden Pineapple', 3.99, 'Sweet tropical pineapple harvested at peak golden ripeness.', 'assets/images/products/golden_pineapple.jpg', 4.8, 112, '1pc, Whole', 'exclusive'),
  ('Alphonso Mangoes', 6.99, 'Fragrant tropical mangoes bursting with honey-sweet flavor.', 'assets/images/products/alphonso_mango.jpg', 4.9, 184, '1kg, Box', 'exclusive'),
  ('Seedless Grapes', 4.49, 'Crunchy green seedless grapes pre-washed and chilled.', 'assets/images/products/green_grapes.jpg', 4.6, 76, '500gm, Pack', 'exclusive'),
  ('Fresh Kiwi Pack', 3.79, 'Tangy vitamin-C rich emerald kiwis picked daily.', 'assets/images/products/fresh_kiwi.jpg', 4.7, 68, '4pcs, Tray', 'exclusive'),
  ('Fresh Lemons', 2.29, 'Zesty sun-ripened yellow lemons ideal for cooking and drinks.', 'assets/images/products/fresh_lemons.jpg', 4.7, 61, '500gm, Bag', 'exclusive'),
  ('70% Dark Chocolate', 4.59, 'Single-origin dark chocolate squares with rich cocoa notes.', 'assets/images/products/dark_chocolate.jpg', 4.9, 158, '150gm, Bar', 'exclusive'),
  ('Atlantic Salmon Fillet', 11.99, 'Fresh chilled boneless Atlantic salmon fillets rich in omega-3.', 'assets/images/products/salmon_fillet.jpg', 4.9, 164, '400gm, Pack', 'exclusive'),
  ('Jumbo Wild Shrimp', 12.49, 'Cleaned and deveined jumbo prawns ready for searing or grill.', 'assets/images/products/jumbo_shrimp.jpg', 4.8, 92, '450gm, Pack', 'exclusive'),

  -- Best Selling (10)
  ('Bell Pepper Red', 4.99, 'Crisp, sweet farm-fresh red bell peppers.', 'assets/images/products/red_pepper.jpg', 4.6, 86, '1kg, Pack', 'bestselling'),
  ('Fresh Ginger', 2.99, 'Aromatic fresh ginger root ideal for teas and curries.', 'assets/images/products/fresh_ginger.jpg', 4.8, 64, '250gm, Pack', 'bestselling'),
  ('Fresh Strawberries', 6.49, 'Juicy sweet farm strawberries picked every morning.', 'assets/images/products/strawberries.jpg', 4.9, 175, '500gm, Box', 'bestselling'),
  ('Organic Blueberries', 5.29, 'Antioxidant-rich wild blueberries chilled for freshness.', 'assets/images/products/blueberries.jpg', 4.9, 152, '250gm, Box', 'bestselling'),
  ('Cherry Tomatoes', 2.79, 'Sweet vine-ripened cherry tomatoes ideal for salads.', 'assets/images/products/cherry_tomatoes.jpg', 4.7, 93, '300gm, Pack', 'bestselling'),
  ('Fresh Broccoli', 2.49, 'Crisp green florets trimmed and packed with nutrients.', 'assets/images/products/fresh_broccoli.jpg', 4.6, 57, '1pc, Head', 'bestselling'),
  ('Valencia Oranges', 4.29, 'Bright, juicy sweet oranges high in vitamin C.', 'assets/images/products/valencia_orange.jpg', 4.8, 141, '1kg, Bag', 'bestselling'),
  ('Baby Spinach', 2.69, 'Triple-washed tender organic baby spinach leaves.', 'assets/images/products/baby_spinach.jpg', 4.7, 84, '250gm, Bag', 'bestselling'),
  ('Sweet Carrots', 1.99, 'Crunchy garden-fresh orange carrots full of beta-carotene.', 'assets/images/products/sweet_carrots.jpg', 4.7, 73, '500gm, Bunch', 'bestselling'),
  ('Chicken Breast Fillet', 7.49, 'Lean hormone-free skinless chicken breast fillets.', 'assets/images/products/chicken_breast.jpg', 4.8, 138, '500gm, Tray', 'bestselling'),

  -- Groceries & Pantry (15)
  ('Farm Brown Eggs', 3.49, 'Free-range pasture-raised brown eggs rich in protein.', 'assets/images/products/brown_eggs.jpg', 4.8, 142, '6pcs, Carton', 'groceries'),
  ('Whole Milk 1L', 2.49, 'Fresh pasteurized farm milk in a chilled glass bottle.', 'assets/images/products/whole_milk.jpg', 4.7, 118, '1L, Bottle', 'groceries'),
  ('Greek Yogurt', 3.29, 'Thick, creamy strained probiotic Greek yogurt.', 'assets/images/products/greek_yogurt.jpg', 4.8, 105, '400gm, Tub', 'groceries'),
  ('Aged Cheddar Cheese', 5.49, 'Sharp 12-month aged artisan cheddar block.', 'assets/images/products/cheddar_cheese.jpg', 4.8, 97, '250gm, Block', 'groceries'),
  ('Artisan Sourdough', 3.99, 'Golden-crust freshly baked country sourdough loaf.', 'assets/images/products/sourdough_bread.jpg', 4.9, 98, '450gm, Loaf', 'groceries'),
  ('Butter Croissants', 4.29, 'Flaky layered French pastries baked with real cultured butter.', 'assets/images/products/butter_croissant.jpg', 4.9, 124, '4pcs, Box', 'groceries'),
  ('Oatmeal Cookies', 3.59, 'Crunchy golden baked oats & honey cookies.', 'assets/images/products/oat_cookies.jpg', 4.7, 83, '200gm, Pack', 'groceries'),
  ('Extra Virgin Olive Oil', 9.99, 'First cold-pressed Mediterranean extra virgin olive oil.', 'assets/images/products/olive_oil.jpg', 4.9, 134, '500ml, Bottle', 'groceries'),
  ('Wildflower Honey', 7.49, 'Pure unfiltered raw golden blossom honey.', 'assets/images/products/wildflower_honey.jpg', 4.9, 162, '350gm, Jar', 'groceries'),
  ('Roasted Almonds', 6.29, 'Crunchy lightly sea-salted California almonds.', 'assets/images/products/roasted_almonds.jpg', 4.7, 89, '250gm, Pack', 'groceries'),
  ('Whole Cashew Nuts', 6.99, 'Creamy whole grade-W240 cashews.', 'assets/images/products/cashew_nuts.jpg', 4.8, 109, '250gm, Pouch', 'groceries'),
  ('Jumbo Medjool Dates', 5.99, 'Soft caramel-sweet pitted Medjool dates.', 'assets/images/products/medjool_dates.jpg', 4.9, 147, '400gm, Box', 'groceries'),
  ('Creamy Peanut Butter', 4.49, '100% roasted peanuts stone-ground with no added sugar.', 'assets/images/products/peanut_butter.jpg', 4.8, 116, '340gm, Jar', 'groceries'),
  ('Aged Basmati Rice', 6.79, 'Long-grain fragrant aged Himalayan basmati rice.', 'assets/images/products/basmati_rice.jpg', 4.9, 192, '2kg, Bag', 'groceries'),
  ('Rolled Oats', 3.49, 'Whole-grain steamed rolled oats for hearty breakfasts.', 'assets/images/products/rolled_oats.jpg', 4.7, 88, '500gm, Pack', 'groceries'),

  -- Beverages (9)
  ('Cold-Pressed Orange Juice', 3.99, '100% pure cold-pressed Valencia orange juice with no added sugar.', 'assets/images/products/orange_juice.jpg', 4.8, 134, '1L, Bottle', 'beverages'),
  ('Pure Coconut Water', 2.99, 'Naturally hydrating tender green coconut water.', 'assets/images/products/coconut_water.jpg', 4.8, 114, '500ml, Tetra', 'beverages'),
  ('Iced Matcha Latte', 3.49, 'Creamy ceremonial Japanese green tea latte lightly sweetened.', 'assets/images/products/matcha_latte.jpg', 4.7, 79, '300ml, Bottle', 'beverages'),
  ('Mixed Berry Smoothie', 4.29, 'Blended strawberry, blueberry and banana superfruit smoothie.', 'assets/images/products/berry_smoothie.jpg', 4.9, 121, '350ml, Bottle', 'beverages'),
  ('Artisan Cold Brew', 3.79, 'Slow-steeped smooth Arabica cold brew coffee.', 'assets/images/products/cold_brew.jpg', 4.8, 103, '250ml, Bottle', 'beverages'),
  ('Green Tea Infusion', 2.59, 'Refreshing lightly brewed honey lemon green iced tea.', 'assets/images/products/green_tea.jpg', 4.7, 68, '330ml, Bottle', 'beverages'),
  ('Diet Cola Can', 1.99, 'Crisp zero-sugar chilled cola.', 'assets/images/products/diet_cola.jpg', 4.5, 92, '355ml, Can', 'beverages'),
  ('Lemon-Lime Soda', 1.50, 'Sparkling lemon-lime refreshment served icy cold.', 'assets/images/products/lime_soda.jpg', 4.6, 81, '325ml, Can', 'beverages'),
  ('Classic Cola Can', 1.99, 'Original classic chilled sparkling cola.', 'assets/images/products/classic_cola.jpg', 4.7, 165, '355ml, Can', 'beverages'),
  ('Sweet Watermelon', 5.99, 'Crisp seedless red watermelon chilled for hot afternoons.', 'assets/images/products/watermelon.jpg', 4.9, 155, '2.5kg, Whole', 'exclusive'),
  ('Ruby Pomegranate', 4.89, 'Antioxidant-rich ruby pomegranates bursting with sweet arils.', 'assets/images/products/pomegranate.jpg', 4.8, 112, '2pcs, Pack', 'exclusive'),
  ('Sweet Cherries', 7.49, 'Plump ruby-red summer cherries picked fresh from the orchard.', 'assets/images/products/cherries.jpg', 4.9, 138, '400gm, Punnet', 'exclusive'),
  ('Fresh Peaches', 4.59, 'Juicy velvety stone peaches sweet to the core.', 'assets/images/products/peach.jpg', 4.7, 79, '500gm, Box', 'exclusive'),
  ('English Cucumber', 1.79, 'Thin-skinned, crisp burpless cucumbers great for salads.', 'assets/images/products/cucumber.jpg', 4.7, 65, '2pcs, Pack', 'bestselling'),
  ('Sweet Potatoes', 2.89, 'Naturally sweet earthy russet tubers great for roasting.', 'assets/images/products/sweet_potato.jpg', 4.8, 84, '1kg, Bag', 'bestselling'),
  ('Organic Garlic', 1.99, 'Firm, pungent cured garlic bulbs essential for cooking.', 'assets/images/products/fresh_garlic.jpg', 4.7, 71, '200gm, Mesh', 'bestselling'),
  ('Red Onions', 2.29, 'Crisp purple-red onions for daily curries and salads.', 'assets/images/products/red_onions.jpg', 4.6, 95, '1kg, Bag', 'bestselling'),
  ('Button Mushrooms', 3.19, 'Tender white farm-grown mushrooms ready to saute.', 'assets/images/products/mushrooms.jpg', 4.8, 89, '250gm, Tray', 'bestselling'),
  ('Cultured Grass-Fed Butter', 4.79, 'Rich golden sea-salted cultured pasture butter.', 'assets/images/products/organic_butter.jpg', 4.9, 129, '200gm, Block', 'groceries'),
  ('Fresh Mozzarella', 4.49, 'Soft milky Italian-style fior di latte mozzarella ball.', 'assets/images/products/mozzarella_cheese.jpg', 4.8, 91, '200gm, Tub', 'groceries'),
  ('Blueberry Muffins', 4.99, 'Soft bakery muffins loaded with wild whole blueberries.', 'assets/images/products/blueberry_muffin.jpg', 4.8, 108, '4pcs, Box', 'groceries'),
  ('Organic White Quinoa', 5.49, 'High-protein Peruvian white quinoa pre-rinsed for cooking.', 'assets/images/products/quinoa_pack.jpg', 4.8, 77, '500gm, Pouch', 'groceries'),
  ('Walnut Halves', 6.79, 'Fresh raw Chandler walnut halves packed with omega-3.', 'assets/images/products/walnut_halves.jpg', 4.8, 96, '250gm, Pack', 'groceries'),
  ('Roasted Pistachios', 7.29, 'Dry-roasted shell-on lightly salted California pistachios.', 'assets/images/products/pistachios.jpg', 4.9, 134, '250gm, Pouch', 'groceries'),
  ('Espresso Roast Beans', 9.49, 'Dark-roasted whole-bean 100% specialty Arabica coffee.', 'assets/images/products/espresso_beans.jpg', 4.9, 148, '250gm, Bag', 'beverages'),
  ('Strawberry Milkshake', 3.19, 'Creamy chilled real berry dairy shake.', 'assets/images/products/strawberry_milk.jpg', 4.8, 94, '300ml, Bottle', 'beverages'),
  ('Sparkling Mineral Water', 1.79, 'Crisp natural spring sparkling water with fine bubbles.', 'assets/images/products/sparkling_water.jpg', 4.7, 112, '500ml, Bottle', 'beverages')
) as v(name, price, description, image, rating, review_count, quantity, section)
where not exists (
  select 1 from public.products p where p.name = v.name
);
