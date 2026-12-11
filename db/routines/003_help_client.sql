\set ON_ERROR_STOP on

SET search_path TO car_market, public;


-- SELECT * FROM find_used_alternatives(<offer_id>);
-- SELECT * FROM v_used_alternatives WHERE offer_id = <offer_id>;
SELECT *
FROM v_used_alternatives
WHERE offer_id = 23
ORDER BY price_difference;
