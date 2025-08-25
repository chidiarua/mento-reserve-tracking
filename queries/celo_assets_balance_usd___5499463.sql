-- part of a query repo
-- query name: celo_assets_balance_usd
-- query link: https://dune.com/queries/5499463


/*--prices for celo assets
CELO assets
usdc - 0xcebA9300f2b948710d2653dD7B07f33A8B32118C
usdt - 0x48065fbBE25f71C9282ddf5e1cD6D6A887483D5e
celo - 0x471EcE3750Da237f93B8E339c536989b8978a438
WETH - 0xd221812de1bd094f35587ee8e174b07b6167d9af
USDGLO - 0x4F604735c1cF31399C6E711D5962b2B3E0225AD3*/

WITH price_for_usdc AS (select price as usdc_price
from prices.minute
where contract_address = 0xcebA9300f2b948710d2653dD7B07f33A8B32118C
order by timestamp desc
limit 1
), price_for_usdt AS (select price as usdt_price
from prices.minute
where contract_address = 0x48065fbBE25f71C9282ddf5e1cD6D6A887483D5e
order by timestamp desc
limit 1
), price_for_celo AS (select price as celo_price
from prices.minute
where contract_address = 0x471EcE3750Da237f93B8E339c536989b8978a438
order by timestamp desc
limit 1
), price_for_weth AS (select price as weth_price
from prices.minute
where contract_address = 0xd221812de1bd094f35587ee8e174b07b6167d9af
order by timestamp desc
limit 1
), price_for_usdglo AS (select price as usdglo_price
from prices.minute
where contract_address = 0x4F604735c1cF31399C6E711D5962b2B3E0225AD3
order by timestamp desc
limit 1
) 

SELECT 
    celo_usdc_balance * usdc_price AS usdc_bal_usd,
    wallet_celo_token_bal * celo_price AS celo_bal_usd,
    celo_usdt_balance * usdt_price AS usdt_bal_usd, 
    celo_weth_balance * weth_price AS weth_bal_usd, 
    celo_usdglo_balance * usdglo_price AS usdglo_bal_usd, 
    axlUSDC_balance * usdc_price AS axlUSDC_bal_usd
    
FROM query_5486515, query_5556450, price_for_usdc, price_for_usdt, price_for_weth, price_for_usdglo, price_for_celo



