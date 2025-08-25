-- part of a query repo
-- query name: eth_chain_total_usd
-- query link: https://dune.com/queries/5505024


SELECT (wallet_bal_usd + sDAI_bal_usd + stETH_bal_usd + sUSDS_holding_usd) AS eth_chain_total_usd
FROM query_5502773, query_5502487, query_5506483, query_5553842