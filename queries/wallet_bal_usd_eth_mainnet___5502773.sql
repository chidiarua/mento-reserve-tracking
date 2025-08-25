-- part of a query repo
-- query name: wallet_bal_usd_eth_mainnet
-- query link: https://dune.com/queries/5502773


SELECT (eurc_bal_usd + wbtc_bal_usd + eth_bal_usd) AS wallet_bal_usd
FROM query_5502487