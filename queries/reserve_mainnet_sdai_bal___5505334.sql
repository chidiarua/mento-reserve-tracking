-- part of a query repo
-- query name: reserve_mainnet_sDAI_bal
-- query link: https://dune.com/queries/5505334


WITH deposits AS (
    SELECT 
        owner,
        SUM(assets) as total_deposited_assets,
        SUM(shares) as total_deposited_shares
    FROM maker_ethereum.savingsdai_evt_deposit 
    WHERE owner = 0xd0697f70e79476195b742d5afab14be50f98cc1e
    GROUP BY owner
),
withdrawals AS (
    SELECT 
        owner,
        SUM(assets) as total_withdrawn_assets,
        SUM(shares) as total_withdrawn_shares
    FROM maker_ethereum.savingsdai_evt_withdraw 
    WHERE owner = 0xd0697f70e79476195b742d5afab14be50f98cc1e
    GROUP BY owner
),
balances AS (
    SELECT 
        COALESCE(d.owner, w.owner) as owner,
        COALESCE(d.total_deposited_assets, 0) as total_deposited_assets,
        COALESCE(w.total_withdrawn_assets, 0) as total_withdrawn_assets,
        COALESCE(d.total_deposited_shares, 0) as total_deposited_shares,
        COALESCE(w.total_withdrawn_shares, 0) as total_withdrawn_shares,
        -- Using CASE to handle potential underflow(for when position no longer exist)
        CASE 
            WHEN COALESCE(d.total_deposited_assets, 0) >= COALESCE(w.total_withdrawn_assets, 0)
            THEN COALESCE(d.total_deposited_assets, 0) - COALESCE(w.total_withdrawn_assets, 0)
            ELSE 0
        END as net_assets_balance,
        CASE 
            WHEN COALESCE(d.total_deposited_shares, 0) >= COALESCE(w.total_withdrawn_shares, 0)
            THEN COALESCE(d.total_deposited_shares, 0) - COALESCE(w.total_withdrawn_shares, 0)
            ELSE 0
        END as net_shares_balance
    FROM deposits d
    FULL OUTER JOIN withdrawals w ON d.owner = w.owner
)
SELECT 
    net_assets_balance / POW(10, 18) as net_assets_balance_formatted,
    net_shares_balance / POW(10, 18) as sDAI_balance,
    -- Additional debugging info
    total_deposited_assets / POW(10, 18) as total_deposited_formatted,
    total_withdrawn_assets / POW(10, 18) as total_withdrawn_formatted
FROM balances 
--WHERE net_assets_balance > 0 OR net_shares_balance > 0





/*

WITH deposits AS (
    SELECT 
        owner,
        SUM(assets) as total_deposited_assets,
        SUM(shares) as total_deposited_shares
    FROM maker_ethereum.savingsdai_evt_deposit 
    WHERE owner = 0xd0697f70e79476195b742d5afab14be50f98cc1e
    GROUP BY owner
),

withdrawals AS (
    SELECT 
        owner,
        SUM(assets) as total_withdrawn_assets,
        SUM(shares) as total_withdrawn_shares
    FROM maker_ethereum.savingsdai_evt_withdraw 
    WHERE owner = 0xd0697f70e79476195b742d5afab14be50f98cc1e
    GROUP BY owner
),

balances AS (
    SELECT 
        COALESCE(d.owner, w.owner) as owner,
        COALESCE(d.total_deposited_assets, 0) as total_deposited_assets,
        COALESCE(w.total_withdrawn_assets, 0) as total_withdrawn_assets,
        COALESCE(d.total_deposited_shares, 0) as total_deposited_shares,
        COALESCE(w.total_withdrawn_shares, 0) as total_withdrawn_shares,
        COALESCE(d.total_deposited_assets, 0) - COALESCE(w.total_withdrawn_assets, 0) as net_assets_balance,
        COALESCE(d.total_deposited_shares, 0) - COALESCE(w.total_withdrawn_shares, 0) as net_shares_balance
    FROM deposits d
    FULL OUTER JOIN withdrawals w ON d.owner = w.owner
)

SELECT 
    net_assets_balance / POW(10, 18) as net_assets_balance_formatted,
    net_shares_balance / POW(10, 18) as sDAI_balance
FROM balances 
WHERE net_assets_balance > 0 OR net_shares_balance > 0*/












/*tokens_celo.transfers
erc20_celo.evt_transfer

evms.erc20_transfers
*/