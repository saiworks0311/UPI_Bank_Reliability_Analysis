CREATE TABLE remitter_clean (
    bank                        TEXT NOT NULL,
    bank_raw                    TEXT NOT NULL,
    month_date                  DATE NOT NULL,
    year                        INT  NOT NULL,
    month                       INT  NOT NULL,
    volume_mn                   NUMERIC(10,2) NOT NULL,
    approved_pct                NUMERIC(6,2),
    bd_pct                      NUMERIC(6,2),
    td_pct                      NUMERIC(6,2),
    debit_reversal_count_mn     NUMERIC(10,2),
    debit_reversal_success_pct  NUMERIC(6,2),
    data_flag                   TEXT,
    UNIQUE (bank, month_date)
);

CREATE TABLE beneficiary_clean (
    bank                        TEXT NOT NULL,
    bank_raw                    TEXT NOT NULL,
    month_date                  DATE NOT NULL,
    year                        INT  NOT NULL,
    month                       INT  NOT NULL,
    volume_mn                   NUMERIC(10,2) NOT NULL,
    approved_pct                NUMERIC(6,2),
    bd_pct                      NUMERIC(6,2),
    td_pct                      NUMERIC(6,2),
    deemed_approved_pct         NUMERIC(6,2),
    approved_includes_deemed    BOOLEAN,
    data_flag                   TEXT,
    UNIQUE (bank, month_date)
);