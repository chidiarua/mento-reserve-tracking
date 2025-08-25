-- part of a query repo
-- query name: asset_in_angle_protocol
-- query link: https://dune.com/queries/5601444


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

Received_stEUR AS (
  SELECT
    SUM(value/1e18) AS stEUR_received
  FROM evms.erc20_transfers
  WHERE
    blockchain = 'celo'
    AND "to" IN (select address from addresses)
    AND contract_address = 0x004626A008B1aCdC4c74ab51644093b155e59A23
), Sent_stEUR AS (
  SELECT
    SUM(value/1e18) AS stEUR_sent
  FROM evms.erc20_transfers
  WHERE
    blockchain = 'celo'
    AND "from" IN (select address from addresses)
    AND contract_address = 0x004626A008B1aCdC4c74ab51644093b155e59A23
), price_for_stEUR AS (select price as stEUR_price
from prices.minute
where contract_address = 0x004626A008B1aCdC4c74ab51644093b155e59A23
order by timestamp desc
limit 1
)

SELECT 
    COALESCE(rr.stEUR_received, 0) - COALESCE(rs.stEUR_sent, 0) AS celo_stEUR_balance,
    (COALESCE(rr.stEUR_received, 0) - COALESCE(rs.stEUR_sent, 0)) * p.stEUR_price AS usd_value_stEUR

FROM Received_stEUR rr, Sent_stEUR rs, price_for_stEUR p