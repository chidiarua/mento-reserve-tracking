-- part of a query repo
-- query name: ethereum_assets
-- query link: https://dune.com/queries/5491580


/*
reserve addresses

0x9380fA34Fd9e4Fd14c06305fd7B6199089eD4eb9  
0x87647780180b8f55980c7d3ffefe08a9b29e9ae1  
0xd0697f70E79476195B742d5aFAb14BE50f98CC1E  
0x87647780180B8f55980C7D3fFeFe08a9B29e9aE1  
0xD3D2e5c5Af667DA817b2D752d86c8f40c22137E1  
0x9d65E69aC940dCB469fd7C46368C1e094250a400


ASSETS

usdc - 0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48, 6dec
usdt - 0xdAC17F958D2ee523a2206206994597C13D831ec7, 6dec
eurc - 0x1aBaEA1f7C830bD89Acc67eC4af516284b1bC33c, 6dec
stETH - 0xae7ab96520DE3A18E5e111B5EaAb095312D7fE84, 18dec
WBTC - 0x2260FAC5E5542a773Aa44fBCfeDf7C193bc2C599, 8dec
sDAI - 0x83F20F44975D03b1b09e64809B757c47f942BEeA, 18dec
ETH
*/



WITH addresses AS (
    SELECT address AS address
    FROM (VALUES
        (0x9380fA34Fd9e4Fd14c06305fd7B6199089eD4eb9), 
        (0x87647780180b8f55980c7d3ffefe08a9b29e9ae1),
        (0xd0697f70E79476195B742d5aFAb14BE50f98CC1E),
        (0x87647780180B8f55980C7D3fFeFe08a9B29e9aE1),
        (0xD3D2e5c5Af667DA817b2D752d86c8f40c22137E1),
        (0x9d65E69aC940dCB469fd7C46368C1e094250a400)
    ) AS a(address)
),

--usdc on eth
    incoming_usdc AS (
    SELECT SUM(amount_raw/1e6) as usdc_in
    FROM tokens_ethereum.transfers
    WHERE "to" IN (SELECT address FROM addresses)
    AND contract_address = 0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48
    
    ), outgoing_usdc AS (
    SELECT SUM(amount_raw/1e6) as usdc_out
    FROM tokens_ethereum.transfers
    WHERE "from" IN (SELECT address FROM addresses)
    AND contract_address = 0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48
    
), 

--usdt on eth
incoming_usdt AS (
    SELECT SUM(amount_raw/1e6) as usdt_in
    FROM tokens_ethereum.transfers
    WHERE "to" IN (SELECT address FROM addresses)
    AND contract_address = 0xdAC17F958D2ee523a2206206994597C13D831ec7
    
    ), outgoing_usdt AS (
    SELECT SUM(amount_raw/1e6) as usdt_out
    FROM tokens_ethereum.transfers
    WHERE "from" IN (SELECT address FROM addresses)
    AND contract_address = 0xdAC17F958D2ee523a2206206994597C13D831ec7
    
),
--eurc on eth
incoming_eurc AS (
    SELECT SUM(amount_raw/1e6) as eurc_in
    FROM tokens_ethereum.transfers
    WHERE "to" IN (SELECT address FROM addresses)
    AND contract_address = 0x1aBaEA1f7C830bD89Acc67eC4af516284b1bC33c
    
    ), outgoing_eurc AS (
    SELECT SUM(amount_raw/1e6) as eurc_out
    FROM tokens_ethereum.transfers
    WHERE "from" IN (SELECT address FROM addresses)
    AND contract_address = 0x1aBaEA1f7C830bD89Acc67eC4af516284b1bC33c   
),
--WBTC on eth
incoming_WBTC AS (
    SELECT SUM(amount_raw/1e8) as WBTC_in
    FROM tokens_ethereum.transfers
    WHERE "to" IN (SELECT address FROM addresses)
    AND contract_address = 0x2260FAC5E5542a773Aa44fBCfeDf7C193bc2C599
    
    ), outgoing_WBTC AS (
    SELECT SUM(amount_raw/1e8) as WBTC_out
    FROM tokens_ethereum.transfers
    WHERE "from" IN (SELECT address FROM addresses)
    AND contract_address = 0x2260FAC5E5542a773Aa44fBCfeDf7C193bc2C599   
),
--native ETH
eth_flows AS (
    SELECT 
        SUM(CASE 
            WHEN "to" IN (SELECT address FROM addresses) THEN CAST(value AS DOUBLE) / 1e18
            ELSE -CAST(value AS DOUBLE) / 1e18
        END) AS total_eth_flow
    FROM ethereum.traces
    WHERE (
        "from" IN (SELECT address FROM addresses)
        OR "to" IN (SELECT address FROM addresses)
    )
    AND success = true
    AND call_type = 'call'
    AND value > 0
),
gas_costs AS (
    SELECT 
        SUM(-CAST(gas_used AS DOUBLE) * CAST(gas_price AS DOUBLE) / 1e18) AS total_gas_cost
    FROM ethereum.transactions
    WHERE "from" IN (SELECT address FROM addresses)
    AND success = true
)

SELECT 
    COALESCE(ci.usdc_in, 0) - COALESCE(co.usdc_out, 0) as usdc_balance,
    COALESCE(tti.usdt_in, 0) - COALESCE(tto.usdt_out, 0) as usdt_balance,
    COALESCE(rci.eurc_in, 0) - COALESCE(rco.eurc_out, 0) as eurc_balance,
    COALESCE(tci.WBTC_in, 0) - COALESCE(tco.WBTC_out, 0) as WBTC_balance,
    COALESCE(ef.total_eth_flow, 0) + COALESCE(gc.total_gas_cost, 0) AS eth_balance

FROM 
    incoming_usdc ci
    CROSS JOIN outgoing_usdc co
    CROSS JOIN incoming_usdt tti
    CROSS JOIN outgoing_usdt tto
    CROSS JOIN incoming_eurc rci
    CROSS JOIN outgoing_eurc rco
    CROSS JOIN incoming_WBTC tci
    CROSS JOIN outgoing_WBTC tco
    CROSS JOIN eth_flows ef
    CROSS JOIN gas_costs gc
 

 