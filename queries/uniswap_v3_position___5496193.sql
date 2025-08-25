-- part of a query repo
-- query name: uniswap_v3_position
-- query link: https://dune.com/queries/5496193


/*Reserve addresses: 
0x9380fA34Fd9e4Fd14c06305fd7B6199089eD4eb9
0x87647780180b8f55980c7d3ffefe08a9b29e9ae1 
0x13a9803d547332c81Ebc6060F739821264DBcf1E 
0xd0697f70E79476195B742d5aFAb14BE50f98CC1E
0xDA7BFEF937F0944551a24b4C68B054bfA7127570
0xD3D2e5c5Af667DA817b2D752d86c8f40c22137E1
0x9d65E69aC940dCB469fd7C46368C1e094250a400

CELO assets
usdc - 0xcebA9300f2b948710d2653dD7B07f33A8B32118C
usdt - 0x48065fbBE25f71C9282ddf5e1cD6D6A887483D5e
celo - 0x471EcE3750Da237f93B8E339c536989b8978a438
stEUR - 0x004626A008B1aCdC4c74ab51644093b155e59A23
WETH - 0xd221812de1bd094f35587ee8e174b07b6167d9af
USDGLO - 0x4F604735c1cF31399C6E711D5962b2B3E0225AD3*/



WITH transfers_with_rn AS (
    -- Calculate ROW_NUMBER to get the latest transfer event per tokenId
    SELECT 
        tokenId,
        to AS owner,
        evt_block_time,
        ROW_NUMBER() OVER (PARTITION BY tokenId ORDER BY evt_block_time DESC) AS rn
    FROM uniswap_v3_celo.NonfungiblePositionManager_evt_Transfer
    WHERE to = CAST(0x87647780180b8f55980c7d3ffefe08a9b29e9ae1 AS varbinary)
),
latest_transfers AS (
    -- Filter for the latest transfer event
    SELECT 
        tokenId,
        owner,
        evt_block_time
    FROM transfers_with_rn
    WHERE rn = 1
),
position_details AS (
    -- Aggregate position details from Pair_evt_Mint, summing liquidity
    SELECT 
        t.tokenId AS token_id,
        m.contract_address AS pool,
        MAX(m.tickLower) AS tick_lower, -- Use latest tick_lower
        MAX(m.tickUpper) AS tick_upper, -- Use latest tick_upper
        SUM(m.amount) AS liquidity -- Sum liquidity across all mints
    FROM latest_transfers t
    JOIN uniswap_v3_celo.NonfungiblePositionManager_evt_IncreaseLiquidity i
        ON t.tokenId = i.tokenId
    JOIN uniswap_v3_celo.Pair_evt_Mint m
        ON i.evt_block_time = m.evt_block_time
        AND i.evt_tx_hash = m.evt_tx_hash
    WHERE m.amount > 0
    AND m.contract_address IN (
        0x5dc631ad6c26bea1a59fbf2c2680cf3df43d249f,  
        0x0d76866f78fcbca2730e60c5997d59d6ba585613
    )
    -- Exclude positions fully burned
    AND NOT EXISTS (
        SELECT 1
        FROM uniswap_v3_celo.Pair_evt_Burn b
        WHERE b.contract_address = m.contract_address
        AND b.tickLower = m.tickLower
        AND b.tickUpper = m.tickUpper
        AND b.amount >= m.amount
        AND b.evt_block_time > m.evt_block_time
    )
    GROUP BY t.tokenId, m.contract_address
),
pool_tokens AS (
    -- Get token pairs for each pool
    SELECT 
        pool,
        token0,
        token1
    FROM uniswap_v3_celo.uniswapv3factory_evt_poolcreated
),
pool_current_state AS (
    -- Get current tick and sqrt price for each pool
    SELECT 
        contract_address AS pool,
        tick AS current_tick,
        sqrtPriceX96 AS current_sqrt_price
    FROM uniswap_v3_celo.Pair_evt_Swap s1
    WHERE s1.evt_block_time = (
        SELECT MAX(s2.evt_block_time)
        FROM uniswap_v3_celo.Pair_evt_Swap s2
        WHERE s2.contract_address = s1.contract_address
    )
),
position_calculations AS (
    SELECT 
        pd.token_id,
        pd.pool AS pool_address,
        pd.liquidity,
        pd.tick_lower,
        pd.tick_upper,
        pcs.current_tick,
        pcs.current_sqrt_price,
        pt.token0,
        pt.token1,
        
        -- Calculate sqrt prices at tick boundaries
        POWER(1.0001, pd.tick_lower / 2.0) AS sqrt_price_lower,
        POWER(1.0001, pd.tick_upper / 2.0) AS sqrt_price_upper,
        
        -- Current sqrt price (convert from X96 format)
        CAST(pcs.current_sqrt_price AS DOUBLE) / POWER(2, 96) AS sqrt_price_current,
        
        -- Determine if position is in range
        CASE 
            WHEN pcs.current_tick >= pd.tick_lower AND pcs.current_tick <= pd.tick_upper THEN 1
            ELSE 0
        END AS in_range
        
    FROM position_details pd
    JOIN pool_tokens pt ON pd.pool = pt.pool
    LEFT JOIN pool_current_state pcs ON pd.pool = pcs.pool
),
current_prices AS (
    -- Get current USD prices for tokens from Celo blockchain
    SELECT 
        contract_address,
        price AS usd_price
    FROM prices.minute
    WHERE blockchain = 'celo' 
    AND timestamp = (
        SELECT MAX(timestamp)
        FROM prices.minute
        WHERE blockchain = 'celo'
        AND contract_address IN (
            SELECT DISTINCT token0 FROM pool_tokens
            UNION 
            SELECT DISTINCT token1 FROM pool_tokens
        )
    )
),
token_amounts AS (
    SELECT 
        pc.token_id,
        pc.pool_address,
        pc.liquidity,
        pc.tick_lower,
        pc.tick_upper,
        pc.current_tick,
        pc.in_range,
        pc.token0,
        pc.token1,
        
        -- Calculate token0 amount
        CASE 
            WHEN pc.current_tick < pc.tick_lower THEN
                -- Position is entirely in token0
                CAST(pc.liquidity AS DOUBLE) * (1.0 / pc.sqrt_price_lower - 1.0 / pc.sqrt_price_upper)
            WHEN pc.current_tick >= pc.tick_upper THEN
                -- Position is entirely in token1 (token0 amount = 0)
                0
            ELSE
                -- Position is active (partially in range)
                CAST(pc.liquidity AS DOUBLE) * (1.0 / pc.sqrt_price_current - 1.0 / pc.sqrt_price_upper)
        END AS token0_amount_raw,
        
        -- Calculate token1 amount  
        CASE 
            WHEN pc.current_tick < pc.tick_lower THEN
                -- Position is entirely in token0 (token1 amount = 0)
                0
            WHEN pc.current_tick >= pc.tick_upper THEN
                -- Position is entirely in token1
                CAST(pc.liquidity AS DOUBLE) * (pc.sqrt_price_upper - pc.sqrt_price_lower)
            ELSE
                -- Position is active (partially in range)
                CAST(pc.liquidity AS DOUBLE) * (pc.sqrt_price_current - pc.sqrt_price_lower)
        END AS token1_amount_raw
        
    FROM position_calculations pc
)
SELECT 
    ta.token_id,
    ta.pool_address,
    t0.symbol AS token0_symbol,
    t0.name AS token0_name,
    t0.contract_address AS token0_address,
    t0.decimals AS token0_decimals,
    t1.symbol AS token1_symbol,
    t1.name AS token1_name,
    t1.contract_address AS token1_address,
    t1.decimals AS token1_decimals,
    ta.liquidity,
    ta.tick_lower,
    ta.tick_upper,
    ta.current_tick,
    ta.in_range,
    
    -- Token amounts (adjusted for decimals)
    ta.token0_amount_raw / POWER(10, COALESCE(t0.decimals, 18)) AS token0_amount,
    ta.token1_amount_raw / POWER(10, COALESCE(t1.decimals, 18)) AS token1_amount,
    
    -- USD values
    (ta.token0_amount_raw / POWER(10, COALESCE(t0.decimals, 18))) * COALESCE(p0.usd_price, 0) AS token0_usd_value,
    (ta.token1_amount_raw / POWER(10, COALESCE(t1.decimals, 18))) * COALESCE(p1.usd_price, 0) AS token1_usd_value,
    
    -- Total USD value
    ((ta.token0_amount_raw / POWER(10, COALESCE(t0.decimals, 18))) * COALESCE(p0.usd_price, 0)) + 
    ((ta.token1_amount_raw / POWER(10, COALESCE(t1.decimals, 18))) * COALESCE(p1.usd_price, 0)) AS total_usd_value,
    
    -- Current token prices
    COALESCE(p0.usd_price, 0) AS token0_usd_price,
    COALESCE(p1.usd_price, 0) AS token1_usd_price,
    
    -- Raw amounts (without decimal adjustment)
    CAST(ta.token0_amount_raw AS DECIMAL(38,0)) AS token0_amount_raw,
    CAST(ta.token1_amount_raw AS DECIMAL(38,0)) AS token1_amount_raw
    
FROM token_amounts ta
LEFT JOIN tokens.erc20 t0 ON ta.token0 = t0.contract_address
LEFT JOIN tokens.erc20 t1 ON ta.token1 = t1.contract_address
LEFT JOIN current_prices p0 ON ta.token0 = p0.contract_address
LEFT JOIN current_prices p1 ON ta.token1 = p1.contract_address
ORDER BY ta.token_id

























