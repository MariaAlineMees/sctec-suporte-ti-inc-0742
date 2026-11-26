# Projeto Avaliativo Integrador — Suporte de TI [T1] (SCTEC Aperfeiçoar)

**Caso:** `INC-0742` — Erro `HTTP 504 (Gateway Timeout)` na exportação do Fechamento Mensal em PDF (`FinanWeb v3.2.1`)  
**Autora:** Maria Aline Mees (Entrega Individual)  
**Turma:** SCTEC Aperfeiçoar — Suporte de TI [T1] (Módulo Único)  
**Mentor:** Thiago F. de Souza Areco  
**Status Final do Chamado:** Encerrado (Validado)

> **Nota de Honestidade Técnica (R7) e Segurança (R8):**  
> Todo o cenário, solicitante, horários e logs deste repositório são **100% fictícios e sanitizados** para fins avaliativos, sem exposição de dados pessoais reais, credenciais, tokens ou IPs internos.
> - **`[EXECUTADO]`** — produzido efetivamente pela autora (documentação de contexto, matriz de prioridade, artefato HTML, relatório em PDF, artigo de KB e roteiro de apresentação).
> - **`[SIMULADO]`** — eventos do atendimento registrados dentro do cenário didático (relato da usuária, testes de navegador, logs sintéticos, linha do tempo, handoffs, comunicações e validação).
> - **`[PROPOSTO]`** — mudança estrutural planejada em ambiente controlado (`CHG-310`: criação de índice `CONCURRENTLY`, release `v3.2.2`, plano de reversão e testes de carga em homologação).

---

## Links dos Entregáveis

- **Artefato Interativo (GitHub Pages):** `[Inserir link do GitHub Pages após ativar em Settings > Pages]`
- **Artefato Local (HTML com 6 abas):** [`index.html`](./index.html)
- **Relatório Técnico (14 tópicos):** [`relatorio_tecnico_INC-0742_pronto.html`](./relatorio_tecnico_INC-0742_pronto.html) *(abrir no navegador e salvar como PDF)*
- **Vídeo Narrado (04:52):** https://drive.google.com/file/d/1uENlPO2JoITnC9ZjHcHExlTtsJ1AFL59/view?usp=drivesdk

---

## Estrutura do Repositório

```text
.
├── README.md                              # Visão geral do projeto, legenda R7 e links dos entregáveis
├── index.html                             # Artefato do projeto organizado nas 6 abas oficiais
├── relatorio_tecnico_INC-0742_pronto.html # Relatório técnico sanitizado nos 14 tópicos (pronto para PDF)
└── evidencias/                            # Evidências sintéticas vinculadas às hipóteses H1, H2 e H3
    ├── evidencia_01_console_rede.txt      # Evidência 1 (N1): Console/Rede (HTTP 504, req-742a9c)
    ├── evidencia_02_finan_api.log         # Evidência 2 (N2): Logs da API (timeout, contorno 7d e v3.2.2)
    └── evidencia_03_slow_query.sql        # Evidência 3 (N2/N3): Slow query PostgreSQL (Seq Scan vs. Index Scan)
```
