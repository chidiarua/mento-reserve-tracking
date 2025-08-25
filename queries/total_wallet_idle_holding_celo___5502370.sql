-- part of a query repo
-- query name: total_wallet_idle_holding_celo_usd
-- query link: https://dune.com/queries/5502370


SELECT (usdc_bal_usd + axlUSDC_bal_usd + celo_bal_usd + usdt_bal_usd + weth_bal_usd + usdglo_bal_usd) AS celo_wallet_balance_usd
FROM query_5499463