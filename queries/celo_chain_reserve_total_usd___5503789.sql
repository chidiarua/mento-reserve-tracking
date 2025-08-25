-- part of a query repo
-- query name: celo_chain_reserve_total_usd
-- query link: https://dune.com/queries/5503789


WITH uniswap_pool_usd_balance AS (
SELECT SUM(total_usd_value) AS pool_total_usd

FROM query_5496193

), wallet_usd_balance AS(
    SELECT celo_wallet_balance_usd as wallet_total_usd
    FROM query_5502370
), aave_usd_balance AS(
    SELECT total_aave_usd
    FROM query_5538374
), angle_usd_balance AS(
    SELECT usd_value_stEUR
    FROM query_5601444
)

SELECT (p.pool_total_usd + w.wallet_total_usd + a.total_aave_usd + ang.usd_value_stEUR) AS celo_chain_total_usd
FROM uniswap_pool_usd_balance p, wallet_usd_balance w, aave_usd_balance a, angle_usd_balance ang