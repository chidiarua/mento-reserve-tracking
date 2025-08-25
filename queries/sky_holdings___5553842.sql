-- part of a query repo
-- query name: sky_holdings
-- query link: https://dune.com/queries/5553842


WITH sUSDS_price AS(
    SELECT price
    FROM prices.usd
    WHERE contract_address = 0xa3931d71877C0E7a3148CB7Eb4463524FEc27fbD
    ORDER BY minute DESC
    LIMIT 1
), sUSDS_balance AS(
    SELECT balance
    FROM tokens_ethereum.balances
    WHERE address = 0xd0697f70E79476195B742d5aFAb14BE50f98CC1E
    AND token_address = 0xa3931d71877C0E7a3148CB7Eb4463524FEc27fbD   
)

SELECT 
    b.balance AS sUSDS_holding,
    p.price * b.balance AS sUSDS_holding_usd
FROM sUSDS_price p, sUSDS_balance b


