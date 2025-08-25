-- part of a query repo
-- query name: aave_v3_position_on_celo
-- query link: https://dune.com/queries/5538374


/*

reserve addresses:
0x9380fA34Fd9e4Fd14c06305fd7B6199089eD4eb9 - reserve manager
0x87647780180b8f55980c7d3ffefe08a9b29e9ae1 - celo: angle, uniswap_v3
0xd0697f70E79476195B742d5aFAb14BE50f98CC1E - ethereum: lido, sky
0xD3D2e5c5Af667DA817b2D752d86c8f40c22137E1 -celo: aave
0x9d65E69aC940dCB469fd7C46368C1e094250a400 - celo: no protocol position atm


aaveCELO: 0xC3e77dC389537Db1EEc7C33B95Cf3beECA71A209 - aave celo receipt token
aavecUSD: 0xBba98352628B0B0c4b40583F593fFCb630935a45 - aave cUSD receipt token
aavecEUR: 0x34c02571094e08E935B8cf8dC10F1Ad6795f1f81 - aave cEUR receipt token
*/

WITH addresses AS (
    SELECT address AS address
    FROM (VALUES
        (0x9380fA34Fd9e4Fd14c06305fd7B6199089eD4eb9), 
        (0x87647780180b8f55980c7d3ffefe08a9b29e9ae1),
        (0xd0697f70E79476195B742d5aFAb14BE50f98CC1E),
        (0xD3D2e5c5Af667DA817b2D752d86c8f40c22137E1),
        (0x9d65E69aC940dCB469fd7C46368C1e094250a400)
    ) AS a(address)
), 

--CELO in Aave
celo_tokens_in AS(
SELECT COALESCE(sum(amount), 0) as amount_in
FROM tokens_celo.transfers
WHERE "to" IN (SELECT address FROM addresses)
AND contract_address = 0xC3e77dC389537Db1EEc7C33B95Cf3beECA71A209
), 

celo_tokens_out AS(
SELECT COALESCE(sum(amount), 0) as amount_out
FROM tokens_celo.transfers
WHERE "from" IN (SELECT address FROM addresses)
AND contract_address = 0xC3e77dC389537Db1EEc7C33B95Cf3beECA71A209
), 

celo_price AS(
SELECT price AS c_price
FROM prices.minute
WHERE blockchain = 'celo'
AND contract_address = 0x471EcE3750Da237f93B8E339c536989b8978a438
ORDER BY timestamp DESC
LIMIT 1
),

--cUSD in Aave
cUSD_tokens_in AS(
SELECT COALESCE(sum(amount), 0) as amount_in
FROM tokens_celo.transfers
WHERE "to" IN (SELECT address FROM addresses)
AND contract_address = 0xBba98352628B0B0c4b40583F593fFCb630935a45
), 

cUSD_tokens_out AS(
SELECT COALESCE(sum(amount), 0) as amount_out
FROM tokens_celo.transfers
WHERE "from" IN (SELECT address FROM addresses)
AND contract_address = 0xBba98352628B0B0c4b40583F593fFCb630935a45
), 

cUSD_price AS(
SELECT price AS cu_price
FROM prices.minute
WHERE blockchain = 'celo'
AND contract_address = 0x765DE816845861e75A25fCA122bb6898B8B1282a
ORDER BY timestamp DESC
LIMIT 1
),

--cEUR in Aave
cEUR_tokens_in AS(
SELECT COALESCE(sum(amount), 0) as amount_in
FROM tokens_celo.transfers
WHERE "to" IN (SELECT address FROM addresses)
AND contract_address = 0x34c02571094e08E935B8cf8dC10F1Ad6795f1f81
), 

cEUR_tokens_out AS(
SELECT COALESCE(sum(amount), 0) as amount_out
FROM tokens_celo.transfers
WHERE "from" IN (SELECT address FROM addresses)
AND contract_address = 0x34c02571094e08E935B8cf8dC10F1Ad6795f1f81
), 

cEUR_price AS(
SELECT price AS ce_price
FROM prices.minute
WHERE blockchain = 'celo'
AND contract_address = 0xD8763CBa276a3738E6DE85b4b3bF5FDed6D6cA73
ORDER BY timestamp DESC
LIMIT 1
)


SELECT 
    (ci.amount_in - co.amount_out) AS celo_balance,
    (ci.amount_in - co.amount_out) * cp.c_price AS celo_usd_bal,
    (usi.amount_in - uso.amount_out) AS cUSD_balance,
    (usi.amount_in - uso.amount_out) * up.cu_price AS cUSD_usd_bal,
    (cei.amount_in - ceo.amount_out) AS cEUR_balance,
    (cei.amount_in - ceo.amount_out) * ep.ce_price AS cEUR_usd_bal,
    ((ci.amount_in - co.amount_out) * cp.c_price) + 
    ((usi.amount_in - uso.amount_out) * up.cu_price) + 
    ((cei.amount_in - ceo.amount_out) * ep.ce_price) AS total_aave_usd

FROM 
    celo_tokens_in  ci, 
    celo_tokens_out co, 
    celo_price cp, 
    cUSD_tokens_in usi, 
    cUSD_tokens_out uso,
    cUSD_price up,
    cEUR_tokens_in cei,
    cEUR_tokens_out ceo,
    cEUR_price ep
    
    



