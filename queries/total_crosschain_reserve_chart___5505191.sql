-- part of a query repo
-- query name: total_crosschain_reserve_chart
-- query link: https://dune.com/queries/5505191


SELECT 
    'Celo' AS chain,
    celo_chain_total_usd AS chain_reserve
FROM query_5503789

UNION ALL

SELECT 
    'Ethereum' AS chain,
    eth_chain_total_usd AS chain_reserve
FROM query_5505024