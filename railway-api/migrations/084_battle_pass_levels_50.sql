-- Retire the previous offer while preserving its product ID for existing orders.
UPDATE donate_products
SET active = FALSE, updated_at = now()
WHERE id = 'battle_pass_levels_100' AND active;

INSERT INTO donate_products (
  id, title, reward_kind, reward_amount,
  coins, rubles, stars, display_order, active
)
VALUES (
  'battle_pass_levels_50', '50 уровней Contra Pass', 'battle_pass_levels', 50,
  0, 2120, 1178, 150, TRUE
)
ON CONFLICT (id) DO UPDATE
SET title = EXCLUDED.title,
    reward_kind = EXCLUDED.reward_kind,
    reward_amount = EXCLUDED.reward_amount,
    coins = EXCLUDED.coins,
    rubles = EXCLUDED.rubles,
    stars = EXCLUDED.stars,
    display_order = EXCLUDED.display_order,
    active = EXCLUDED.active,
    updated_at = now();
