-- part of a query repo
-- query name: usd_bal_eth_mainnet_assets
-- query link: https://dune.com/queries/5502487


/*ASSETS

usdc - 0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48, 6dec
usdt - 0xdAC17F958D2ee523a2206206994597C13D831ec7, 6dec
eurc - 0x1aBaEA1f7C830bD89Acc67eC4af516284b1bC33c, 6dec
stETH - 0xae7ab96520DE3A18E5e111B5EaAb095312D7fE84, 18dec
WBTC - 0x2260FAC5E5542a773Aa44fBCfeDf7C193bc2C599, 8dec
sDAI - 0x83F20F44975D03b1b09e64809B757c47f942BEeA, 18dec
ETH*/

WITH price_for_usdc AS (
  SELECT price as usdc_price
  FROM prices.usd
  WHERE contract_address = 0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48
  ORDER BY minute DESC
  LIMIT 1
), 
price_for_usdt AS (
  SELECT price as usdt_price
  FROM prices.usd
  WHERE contract_address = 0xdAC17F958D2ee523a2206206994597C13D831ec7
  ORDER BY minute DESC
  LIMIT 1
),
price_for_eurc AS (
  SELECT price as eurc_price
  FROM prices.usd
  WHERE contract_address = 0x1aBaEA1f7C830bD89Acc67eC4af516284b1bC33c
  ORDER BY minute DESC
  LIMIT 1
),
price_for_stETH AS (
  SELECT price as stETH_price
  FROM prices.usd
  WHERE contract_address = 0xae7ab96520DE3A18E5e111B5EaAb095312D7fE84
  ORDER BY minute DESC
  LIMIT 1
),
price_for_WBTC AS (
  SELECT price as WBTC_price
  FROM prices.usd
  WHERE contract_address = 0x2260FAC5E5542a773Aa44fBCfeDf7C193bc2C599
  ORDER BY minute DESC
  LIMIT 1
),
price_for_sDAI AS (
    SELECT price as sDAI_price
    FROM prices.usd
    WHERE contract_address = 0x83F20F44975D03b1b09e64809B757c47f942BEeA
    ORDER BY minute DESC
    LIMIT 1
), price_for_ETH AS (
  SELECT price as ETH_price
  FROM prices.usd
  WHERE contract_address = 0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2
  ORDER BY minute DESC
  LIMIT 1
), sDAI_mainnet_bal AS(
    SELECT sDAI_balance AS sDAI_bal
    FROM query_5505334
)



SELECT 
    eurc_balance * eurc_price AS eurc_bal_usd, 
    WBTC_balance * WBTC_price AS wbtc_bal_usd, 
    eth_balance * ETH_price AS eth_bal_usd,
    sDAI_bal * sDAI_price AS sDAI_bal_usd
        
FROM query_5491580, price_for_eurc,price_for_WBTC, price_for_ETH, price_for_sDAI, sDAI_mainnet_bal  

