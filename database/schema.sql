-- =====================================================
-- Trading Platform Database Schema
-- =====================================================

-- =====================================================
-- Users Table
-- =====================================================
CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    username TEXT UNIQUE NOT NULL,
    email TEXT UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    mt5_account TEXT,
    mt5_password TEXT,
    mt5_server TEXT,
    is_active BOOLEAN DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- Capital Management
-- =====================================================
CREATE TABLE IF NOT EXISTS capital (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    available_balance REAL DEFAULT 0.0,
    frozen_profits REAL DEFAULT 0.0,
    safe_wallet REAL DEFAULT 0.0,
    total_capital REAL DEFAULT 0.0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- =====================================================
-- Trades History
-- =====================================================
CREATE TABLE IF NOT EXISTS trades (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    asset TEXT NOT NULL,
    direction TEXT NOT NULL, -- 'BUY' or 'SELL'
    entry_price REAL NOT NULL,
    exit_price REAL,
    volume REAL NOT NULL,
    profit_loss REAL,
    status TEXT DEFAULT 'OPEN', -- 'OPEN', 'CLOSED', 'CANCELLED'
    opened_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    closed_at TIMESTAMP,
    robot_executed BOOLEAN DEFAULT 0,
    confidence_score REAL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- =====================================================
-- Candles Data
-- =====================================================
CREATE TABLE IF NOT EXISTS candles (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    asset TEXT NOT NULL,
    timeframe TEXT NOT NULL, -- 'M1', 'M5', 'M15', 'M30', 'H1', etc.
    open_time TIMESTAMP NOT NULL,
    open REAL NOT NULL,
    high REAL NOT NULL,
    low REAL NOT NULL,
    close REAL NOT NULL,
    volume REAL NOT NULL,
    downloaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(asset, timeframe, open_time)
);

-- =====================================================
-- Technical Indicators
-- =====================================================
CREATE TABLE IF NOT EXISTS indicators (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    asset TEXT NOT NULL,
    timeframe TEXT NOT NULL,
    timestamp TIMESTAMP NOT NULL,
    rsi REAL,
    macd REAL,
    macd_signal REAL,
    macd_histogram REAL,
    bb_upper REAL,
    bb_middle REAL,
    bb_lower REAL,
    sma_20 REAL,
    sma_50 REAL,
    sma_200 REAL,
    calculated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(asset, timeframe, timestamp)
);

-- =====================================================
-- Candlestick Patterns
-- =====================================================
CREATE TABLE IF NOT EXISTS patterns (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    asset TEXT NOT NULL,
    timeframe TEXT NOT NULL,
    pattern_name TEXT NOT NULL, -- 'ENGULFING', 'DOJI', 'HAMMER', etc.
    pattern_type TEXT NOT NULL, -- 'BULLISH', 'BEARISH'
    timestamp TIMESTAMP NOT NULL,
    confidence REAL,
    detected_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- News Events
-- =====================================================
CREATE TABLE IF NOT EXISTS news_events (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    event_name TEXT NOT NULL,
    event_type TEXT NOT NULL, -- 'ECONOMIC', 'EARNINGS', 'POLITICAL'
    importance TEXT DEFAULT 'MEDIUM', -- 'LOW', 'MEDIUM', 'HIGH'
    scheduled_time TIMESTAMP NOT NULL,
    country TEXT,
    forecast_value REAL,
    previous_value REAL,
    actual_value REAL,
    impact TEXT DEFAULT 'UNKNOWN', -- 'POSITIVE', 'NEGATIVE', 'UNKNOWN'
    processed BOOLEAN DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- Robot Training Records
-- =====================================================
CREATE TABLE IF NOT EXISTS robot_training (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER,
    training_epoch INTEGER,
    trades_analyzed INTEGER,
    win_rate REAL,
    loss_rate REAL,
    avg_profit REAL,
    accuracy_score REAL,
    model_version TEXT,
    training_time_seconds REAL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
);

-- =====================================================
-- Mining Operations Log
-- =====================================================
CREATE TABLE IF NOT EXISTS mining_log (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER,
    asset TEXT NOT NULL,
    timeframe TEXT NOT NULL,
    signal TEXT NOT NULL, -- 'BUY', 'SELL'
    entry_price REAL NOT NULL,
    exit_price REAL,
    profit REAL,
    status TEXT DEFAULT 'ACTIVE', -- 'ACTIVE', 'CLOSED', 'FAILED'
    mining_cycle INTEGER,
    started_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ended_at TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
);

-- =====================================================
-- Error Logs
-- =====================================================
CREATE TABLE IF NOT EXISTS error_logs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER,
    error_type TEXT NOT NULL,
    error_message TEXT NOT NULL,
    stack_trace TEXT,
    module TEXT,
    severity TEXT DEFAULT 'INFO', -- 'INFO', 'WARNING', 'ERROR', 'CRITICAL'
    resolved BOOLEAN DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
);

-- =====================================================
-- Capital Operations History
-- =====================================================
CREATE TABLE IF NOT EXISTS capital_operations (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL,
    operation_type TEXT NOT NULL, -- 'DEPOSIT', 'WITHDRAW', 'FREEZE', 'RELEASE'
    amount REAL NOT NULL,
    balance_before REAL,
    balance_after REAL,
    description TEXT,
    status TEXT DEFAULT 'COMPLETED', -- 'PENDING', 'COMPLETED', 'FAILED'
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- =====================================================
-- Robot Configuration
-- =====================================================
CREATE TABLE IF NOT EXISTS robot_config (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER UNIQUE,
    is_enabled BOOLEAN DEFAULT 1,
    min_profit REAL DEFAULT 0.09,
    max_risk_percent REAL DEFAULT 10.0,
    news_protection_minutes INTEGER DEFAULT 15,
    mining_interval_seconds INTEGER DEFAULT 5,
    auto_training_enabled BOOLEAN DEFAULT 1,
    training_interval_hours INTEGER DEFAULT 1,
    max_concurrent_trades INTEGER DEFAULT 5,
    use_safe_wallet BOOLEAN DEFAULT 0,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- =====================================================
-- Indexes for Performance
-- =====================================================
CREATE INDEX IF NOT EXISTS idx_trades_user_id ON trades(user_id);
CREATE INDEX IF NOT EXISTS idx_trades_status ON trades(status);
CREATE INDEX IF NOT EXISTS idx_trades_opened_at ON trades(opened_at);
CREATE INDEX IF NOT EXISTS idx_candles_asset_timeframe ON candles(asset, timeframe);
CREATE INDEX IF NOT EXISTS idx_candles_open_time ON candles(open_time);
CREATE INDEX IF NOT EXISTS idx_indicators_asset_timeframe ON indicators(asset, timeframe);
CREATE INDEX IF NOT EXISTS idx_news_scheduled_time ON news_events(scheduled_time);
CREATE INDEX IF NOT EXISTS idx_mining_user_id ON mining_log(user_id);
CREATE INDEX IF NOT EXISTS idx_error_logs_user_id ON error_logs(user_id);
CREATE INDEX IF NOT EXISTS idx_capital_operations_user_id ON capital_operations(user_id);

-- =====================================================
-- Views for easier queries
-- =====================================================

-- Active Trades View
CREATE VIEW IF NOT EXISTS active_trades AS
SELECT 
    t.id,
    t.user_id,
    t.asset,
    t.direction,
    t.entry_price,
    t.volume,
    t.opened_at,
    (SELECT close FROM candles 
     WHERE asset = t.asset 
     ORDER BY open_time DESC LIMIT 1) as current_price
FROM trades t
WHERE t.status = 'OPEN';

-- User Statistics View
CREATE VIEW IF NOT EXISTS user_stats AS
SELECT 
    u.id,
    u.username,
    COUNT(t.id) as total_trades,
    SUM(CASE WHEN t.status = 'CLOSED' AND t.profit_loss > 0 THEN 1 ELSE 0 END) as winning_trades,
    SUM(CASE WHEN t.status = 'CLOSED' AND t.profit_loss < 0 THEN 1 ELSE 0 END) as losing_trades,
    ROUND(SUM(COALESCE(t.profit_loss, 0)), 2) as total_profit,
    c.total_capital,
    c.available_balance
FROM users u
LEFT JOIN trades t ON u.id = t.user_id
LEFT JOIN capital c ON u.id = c.user_id
GROUP BY u.id, u.username, c.total_capital, c.available_balance;
