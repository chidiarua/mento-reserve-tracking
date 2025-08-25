-- part of a query repo
-- query name: total_reserve_usd
-- query link: https://dune.com/queries/5505053


--total reserve tvl traacking
SELECT (celo_chain_total_usd + eth_chain_total_usd) AS total_reserve_usd_tracked
FROM query_5503789, query_5505024


