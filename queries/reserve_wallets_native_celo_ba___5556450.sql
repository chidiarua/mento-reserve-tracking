-- part of a query repo
-- query name: reserve_wallets_native_celo_bal
-- query link: https://dune.com/queries/5556450


/*
0x9380fA34Fd9e4Fd14c06305fd7B6199089eD4eb9 --reserve main contract 
0x87647780180b8f55980c7d3ffefe08a9b29e9ae1
0xd0697f70E79476195B742d5aFAb14BE50f98CC1E    
0xD3D2e5c5Af667DA817b2D752d86c8f40c22137E1  
0x9d65E69aC940dCB469fd7C46368C1e094250a400


celo token: 0x471ece3750da237f93b8e339c536989b8978a438
*/

--calculating CELO native token balance across other reserve addresses excluding main reserve contract
WITH addresses AS (
    SELECT address AS address
    FROM (VALUES 
        (0x87647780180b8f55980c7d3ffefe08a9b29e9ae1),
        (0xd0697f70E79476195B742d5aFAb14BE50f98CC1E),
        (0xD3D2e5c5Af667DA817b2D752d86c8f40c22137E1),
        (0x9d65E69aC940dCB469fd7C46368C1e094250a400)
    ) AS a(address)
), erc20_transfers AS (
    SELECT
        COALESCE(SUM(CASE WHEN "to" IN (select address from addresses) THEN value/1e18 ELSE 0 END), 0) AS amount_in,
        COALESCE(SUM(CASE WHEN "from" IN (select address from addresses) THEN value/1e18 ELSE 0 END), 0) AS amount_out
    FROM evms.erc20_transfers
    WHERE blockchain = 'celo'
        AND contract_address = 0x471ece3750da237f93b8e339c536989b8978a438
        AND ("to" IN (select address from addresses) OR "from" IN (select address from addresses))
), internal_transfers AS (
    SELECT
        COALESCE(SUM(CASE WHEN "to" IN (select address from addresses) THEN value/1e18 ELSE 0 END), 0) AS amount_in,
        COALESCE(SUM(CASE WHEN "from" IN (select address from addresses) THEN value/1e18 ELSE 0 END), 0) AS amount_out
    FROM celo.traces
    WHERE 
        call_type = 'call'
        AND value > 0
        AND ("to" IN (select address from addresses) OR "from" IN (select address from addresses))
        AND success = TRUE
), balance AS (
    SELECT 
        ROUND(e.amount_in - e.amount_out, 6) + ROUND(i.amount_in - i.amount_out, 6) AS celo_balance

    FROM erc20_transfers e, internal_transfers i
),

--calcuating native celo balance for reserve main contract
main_contract_balance AS(
    SELECT (output_0/1e18) AS main_contract_celo_balance
    FROM mento_celo.reserve_call_getreservegoldbalance
    WHERE call_success = TRUE
    ORDER BY call_block_time DESC
    LIMIT 1
)

SELECT COALESCE(b.celo_balance, 0) + COALESCE(m.main_contract_celo_balance, 0) AS wallet_celo_token_bal
FROM balance b, main_contract_balance m
