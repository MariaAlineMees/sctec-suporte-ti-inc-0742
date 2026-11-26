-- EVIDÊNCIA 3 — Log de Slow Query do PostgreSQL (Preservado pelo N2 / Analisado pelo N3)
-- Status: [SIMULADO] — Dados 100% sintéticos e sanitizados (R7 / R8)
-- Hipótese vinculada: H3 (causa raiz: ausência de índice em auditoria_log.mov_id)

-- [2026-11-18 09:12:34] WARN [postgres] duration: 31482.55 ms
SELECT m.id, m.valor, m.data_lanc, a.audit_tag
FROM movimentacoes m
JOIN auditoria_log a ON a.mov_id = m.id
WHERE m.competencia = '2026-10';

-- Plano de execução ANTES da correção (v3.2.1):
-- Seq Scan on auditoria_log (rows=2.400.000, sem índice em mov_id) -> 31482.55 ms

-- Correção proposta em janela aprovada (CHG-310 / v3.2.2):
-- CREATE INDEX CONCURRENTLY idx_auditoria_log_mov_id ON auditoria_log (mov_id);

-- Plano de reversão documentado:
-- DROP INDEX CONCURRENTLY idx_auditoria_log_mov_id;

-- Plano de execução APÓS a correção (CHG-310 / homologação e validação):
-- Index Scan using idx_auditoria_log_mov_id -> 412.30 ms
