-- part of a query repo
-- query name: celo_assets
-- query link: https://dune.com/queries/5486515


/* 
Reserve addresses: 
0x9380fA34Fd9e4Fd14c06305fd7B6199089eD4eb9 
0x87647780180b8f55980c7d3ffefe08a9b29e9ae1 
0x13a9803d547332c81Ebc6060F739821264DBcf1E 
0xd0697f70E79476195B742d5aFAb14BE50f98CC1E
0xDA7BFEF937F0944551a24b4C68B054bfA7127570
0xD3D2e5c5Af667DA817b2D752d86c8f40c22137E1
0x9d65E69aC940dCB469fd7C46368C1e094250a400

new:

0x9380fA34Fd9e4Fd14c06305fd7B6199089eD4eb9  
0x87647780180b8f55980c7d3ffefe08a9b29e9ae1  
0xd0697f70E79476195B742d5aFAb14BE50f98CC1E   
0xD3D2e5c5Af667DA817b2D752d86c8f40c22137E1  
0x9d65E69aC940dCB469fd7C46368C1e094250a400

CELO assets
usdc - 0xcebA9300f2b948710d2653dD7B07f33A8B32118C
usdt - 0x48065fbBE25f71C9282ddf5e1cD6D6A887483D5e
celo - 0x471EcE3750Da237f93B8E339c536989b8978a438
stEUR - 0x004626A008B1aCdC4c74ab51644093b155e59A23
WETH - 0xd221812de1bd094f35587ee8e174b07b6167d9af
USDGLO - 0x4F604735c1cF31399C6E711D5962b2B3E0225AD3
---------------------------------------------------
alxusdc - 0xEB466342C4d449BC9f53A865D5Cb90586f405215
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

--USDC on Celo
Received_USDC AS (
  SELECT
    SUM(value/1e6) AS usdc_received
  FROM evms.erc20_transfers --using curated tabele, possible 1hr delay
  WHERE
    blockchain = 'celo'
    AND "to" IN (select address from addresses)
    AND contract_address = 0xceba9300f2b948710d2653dd7b07f33a8b32118c
), Sent_USDC AS (
  SELECT
    SUM(value/1e6) AS usdc_sent
  FROM evms.erc20_transfers
  WHERE
    blockchain = 'celo'
    AND "from" IN (select address from addresses)
    AND contract_address = 0xceba9300f2b948710d2653dd7b07f33a8b32118c
),

--USDT on Celo
Received_USDT AS (
  SELECT
    SUM(value/1e6) AS usdt_received
  FROM evms.erc20_transfers
  WHERE
    blockchain = 'celo'
    AND "to" IN (select address from addresses)
    AND contract_address = 0x48065fbBE25f71C9282ddf5e1cD6D6A887483D5e
), Sent_USDT AS (
  SELECT
    SUM(value/1e6) AS usdt_sent
  FROM evms.erc20_transfers
  WHERE
    blockchain = 'celo'
    AND "from" IN (select address from addresses)
    AND contract_address = 0x48065fbBE25f71C9282ddf5e1cD6D6A887483D5e
), 
--WETH on Celo
Received_WETH AS (
  SELECT
    SUM(value/1e18) AS weth_received
  FROM evms.erc20_transfers
  WHERE
    blockchain = 'celo'
    AND "to" IN (select address from addresses)
    AND contract_address = 0xD221812de1BD094f35587EE8E174B07B6167D9Af
), Sent_WETH AS (
  SELECT
    SUM(value/1e18) AS weth_sent
  FROM evms.erc20_transfers
  WHERE
    blockchain = 'celo'
    AND "from" IN (select address from addresses)
    AND contract_address = 0xD221812de1BD094f35587EE8E174B07B6167D9Af
),
--USDGLO on celo
Received_USDGLO AS (
  SELECT
    SUM(value/1e18) AS usdglo_received
  FROM evms.erc20_transfers
  WHERE
    blockchain = 'celo'
    AND "to" IN (select address from addresses)
    AND contract_address = 0x4F604735c1cF31399C6E711D5962b2B3E0225AD3
), Sent_USDGLO AS (
  SELECT
    SUM(value/1e18) AS usdglo_sent
  FROM evms.erc20_transfers
  WHERE
    blockchain = 'celo'
    AND "from" IN (select address from addresses)
    AND contract_address = 0x4F604735c1cF31399C6E711D5962b2B3E0225AD3
),

--axlUSDC
received_axlUSDC AS (
  SELECT
    SUM(value/1e6) AS axlusdc_received
  FROM evms.erc20_transfers
  WHERE
    blockchain = 'celo'
    AND "to" IN (select address from addresses)
    AND contract_address = 0xEB466342C4d449BC9f53A865D5Cb90586f405215
), sent_axlUSDC AS (
  SELECT
    SUM(value/1e6) AS axlusdc_sent
  FROM evms.erc20_transfers
  WHERE
    blockchain = 'celo'
    AND "from" IN (select address from addresses)
    AND contract_address = 0xEB466342C4d449BC9f53A865D5Cb90586f405215
)

SELECT
  COALESCE(cr.usdc_received, 0) - COALESCE(cs.usdc_sent, 0) AS celo_usdc_balance,
  COALESCE(tr.usdt_received, 0) - COALESCE(ts.usdt_sent, 0) AS celo_usdt_balance,
  COALESCE(wr.weth_received, 0) - COALESCE(ws.weth_sent, 0) AS celo_weth_balance,
  COALESCE(glr.usdglo_received, 0) - COALESCE(gls.usdglo_sent, 0) AS celo_usdglo_balance,
  COALESCE(rax.axlusdc_received, 0) - COALESCE(sax.axlusdc_sent, 0) AS axlUSDC_balance
 
FROM 
    Received_USDC cr, 
    Sent_USDC cs, 
    Received_USDT tr, 
    Sent_USDT ts,
    Received_WETH wr,
    Sent_WETH ws,
    Received_USDGLO glr,
    Sent_USDGLO gls,
    received_axlUSDC rax, 
    sent_axlUSDC sax















































--evms.erc20_transfers(curated, about an hr delay)
--transfers_celo.celo 
--tokens_celo.transfers 
--transfers_celo.erc20(likely decoded, 1min delay)
