WITH rn_inventory AS (
    SELECT *,
    ROW_NUMBER() OVER(PARTITION BY store_id ORDER BY price DESC, product_name) AS expensive_rn,
    ROW_NUMBER() OVER(PARTITION BY store_id ORDER BY price, product_name) AS cheapest_rn,
    COUNT(*) OVER(PARTITION BY store_id) AS products_cnt
    FROM inventory
)

SELECT
i1.store_id,
s.store_name,
s.location,
i1.product_name AS most_exp_product,
i2.product_name AS cheapest_product,
ROUND(i2.quantity / i1.quantity, 2) AS imbalance_ratio
FROM rn_inventory i1
INNER JOIN
rn_inventory i2
ON i1.store_id = i2.store_id AND i1.expensive_rn = 1 AND i2.cheapest_rn = 1
INNER JOIN 
stores s
ON i1.store_id = s.store_id
WHERE i1.quantity < i2.quantity AND i1.products_cnt > 2
ORDER BY imbalance_ratio DESC, s.store_name