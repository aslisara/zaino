-- Şifre değişince artar; eski sürümü taşıyan oturumlar geçersiz olur.
ALTER TABLE users ADD COLUMN session_version INT NOT NULL DEFAULT 0;

-- "Şifremi unuttum" kodları. Kodun kendisi değil özeti saklanır.
CREATE TABLE password_resets (
    id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id    BIGINT                   NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    code_hash  VARCHAR(64)              NOT NULL,
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL
);

CREATE INDEX idx_password_resets_user ON password_resets (user_id);

-- Bütün hesapların o günkü yapay zekâ istekleri. Hesap silinince azalmasın diye ai_usage'dan ayrı.
CREATE TABLE ai_usage_total (
    usage_date DATE PRIMARY KEY,
    call_count INT NOT NULL DEFAULT 0
);
