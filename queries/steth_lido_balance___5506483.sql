-- part of a query repo
-- query name: stETH_lido_balance
-- query link: https://dune.com/queries/5506483


WITH stETH_mainnet_bal AS(
    SELECT CAST(
        json_extract_scalar(
                http_get('https://api.etherscan.io/api?module=account&action=tokenbalance&contractaddress=0xae7ab96520DE3A18E5e111B5EaAb095312D7fE84&address=0xd0697f70E79476195B742d5aFAb14BE50f98CC1E&tag=latest&apikey=<api_key_here>'),
                '$.result'
            ) AS double
    ) / 1e18 AS stETH_balance
), price_for_stETH AS (
  SELECT price as stETH_price
  FROM prices.usd
  WHERE contract_address = 0xae7ab96520DE3A18E5e111B5EaAb095312D7fE84
  ORDER BY minute DESC
  LIMIT 1
)


SELECT b.stETH_balance, (b.stETH_balance * p.stETH_price) AS stETH_bal_usd
FROM stETH_mainnet_bal b, price_for_stETH p





