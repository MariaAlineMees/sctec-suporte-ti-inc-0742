# Projeto Avaliativo Integrador — Suporte de TI [T1] (SCTEC / FIESC)

![Status](https://img.shields.io/badge/Status-Encerrado%20(Validado)-7ab82e?style=for-the-badge)
![Prioridade](https://img.shields.io/badge/Prioridade-P2%20%E2%80%94%20Alta-e3262d?style=for-the-badge)
![Fluxo](https://img.shields.io/badge/Escalonamento-N1%20%E2%86%92%20N2%20%E2%86%92%20N3-0b0f0c?style=for-the-badge)
![Segurança](https://img.shields.io/badge/Dados-100%25%20Fict%C3%ADcios%20%26%20Sanitizados-4f7f1c?style=for-the-badge)

**Caso atendido:** `INC-0742` — Erro `HTTP 504 (Gateway Timeout)` na exportação do Fechamento Mensal em PDF (`FinanWeb v3.2.1`)  
**Modalidade:** Entrega Individual  
**Programa / Turma:** SCTEC Aperfeiçoar — Suporte de TI [T1] (`MOD.UN.S02`)  
**Mentor:** Thiago F. de Souza Areco  

---

## Acesso Rápido aos Entregáveis

| Entregável | Formato | Acesso |
| :--- | :--- | :--- |
| **Artefato Interativo (6 abas + Aba Atendimento)** | GitHub Pages (Online) | [Abrir Artefato Online](https://mariaalinemees.github.io/sctec-suporte-ti-inc-0742/) |
| **Artefato Local (Código-fonte)** | HTML / CSS / JS | [`index.html`](./index.html) |
| **Artefato Offline (Espelho em PDF das 6 abas)** | PDF (Leitura Offline) | [`docs/artefato_completo_6_abas_INC-0742.pdf`](./docs/artefato_completo_6_abas_INC-0742.pdf) |
| **Relatório Técnico Oficial (14 tópicos — Guia v1.1)** | PDF | [`Relatorio_PAI_FinanWeb_v3_2_1_Erro_HTTP_504_Gateway_Timeout_na_e.pdf`](./Relatorio_PAI_FinanWeb_v3_2_1_Erro_HTTP_504_Gateway_Timeout_na_e.pdf) |
| **Apresentação Narrada (04:52 — Roteiro 6 blocos)** | Vídeo (Google Drive) | [Assistir ao Vídeo Narrado](https://drive.google.com/file/d/1uENlPO2JoITnC9ZjHcHExlTtsJ1AFL59/view) |
| **Pacote de Evidências Sanitizadas (E1–E3)** | TXT / LOG / SQL | [`evidencias/`](./evidencias/) |

---

## 1. Contexto e Resumo Executivo do Incidente

Após o deploy noturno da versão **`v3.2.1`** do portal financeiro corporativo **FinanWeb** (que passou a exigir uma *tag* fiscal obrigatória obtida da tabela histórica `auditoria_log`), todos os **12 analistas do setor Financeiro** passaram a receber **`HTTP 504 Gateway Timeout`** após 30 segundos ao tentar exportar o relatório de **Fechamento Mensal em PDF** (`competência 2026-10`) no dia do prazo legal contábil.

O atendimento foi conduzido de ponta a ponta com respeito rigoroso às **alçadas (N1, N2 e N3)**, **preservação de evidências antes de qualquer intervenção**, **separação entre contorno operacional e correção definitiva** e **comunicação transparente sem jargão técnico ao usuário**.

### Ficha Resumo do Chamado

| Campo | Registro |
| :--- | :--- |
| **Ticket / Abertura** | `INC-0742` · `18/11/2026, 09h05` · Canal: Portal de Chamados |
| **Solicitante (Fictícia)** | Carla Mendes — Analista Financeira (Setor Financeiro) |
| **Serviço / Versão** | FinanWeb (`v3.2.1` → `v3.2.2`) · API `finan-api` (timeout 30s) + PostgreSQL |
| **Tipo / Categoria** | Incidente · Aplicação / Financeiro / Exportação de Relatórios |
| **Impacto × Urgência** | Impacto **Médio** (1 setor, 12 analistas; login e consultas ativos) × Urgência **Alta** (fechamento contábil hoje) |
| **Prioridade (Matriz)** | **P2 — Alta** *(SLA didático: 1ª resposta em 30 min / resolução em 8h)* |
| **Decisão de Escalonamento** | `N1 → N2 → N3` (cada passagem justificada por limite de alçada e regra fiscal) |
| **Causa Raiz (Confiança: Alta)** | Novo `JOIN` na `v3.2.1` sem índice em `auditoria_log(mov_id)` gerando *Seq Scan* de `31,48s` em 2,4M linhas |
| **Base de Conhecimento (KCS)** | `KB-118` — *FinanWeb: Erro HTTP 504 ao exportar Fechamento Mensal em PDF* |

---

## 2. Fluxo de Atendimento (N1 → N2 → N3)

```text
[Usuário: Carla Mendes] ──(09h05)──► [N1: Service Desk]
                                      • Acolhe, classifica P2 e descarta falha local/rede (H1, H2)
                                      • Coleta X-Request-Id (req-742a9c) sem reiniciar servidor (E1)
                                      │
                             (09h20 — Handoff N1 → N2)
                                      ▼
                                     [N2: Suporte de Aplicações]
                                      • Preserva logs da API (E2) e PostgreSQL (E3) antes de agir
                                      • Identifica bloqueio de rollback por obrigação fiscal da v3.2.1
                                      • Valida contorno autorizado: exportação semanal (7d em 2,14s)
                                      │
                             (09h48 — Handoff N2 → N3)
                                      ▼
                                     [N3: Engenharia / DBA]
                                      • Reproduz em homologação: Seq Scan (31,48s) vs Index Scan (412ms)
                                      • Aprova mudança CHG-310 (janela 19h–20h + plano de reversão)
                                      • Aplica CREATE INDEX CONCURRENTLY + v3.2.2 (PDF completo em 1,81s)
                                      │
                            (D+1 08h30 — Validação)
                                      ▼
[Usuário confirma PDF < 2s com tag fiscal] ──► Publicação KB-118 & Encerramento
```

---

## 3. Investigação, Hipóteses e Evidências Sanitizadas

A investigação seguiu a trilha **hipótese → teste isolado → resultado → decisão**, sem apresentar suposições como fatos:

| ID | Hipótese Investigada | Teste Aplicado | Evidência | Resultado e Decisão |
| :---: | :--- | :--- | :---: | :--- |
| **H1** | Cache corrompido ou problema local no navegador da usuária | Reprodução em aba anônima, Edge e outra estação do Financeiro (`N1`) | `E1` | Erro `HTTP 504` repetido após ~30s em todos os cenários → **Refutada** |
| **H2** | Queda geral de rede interna ou indisponibilidade total do FinanWeb | Teste de outros sistemas, login (`145 ms`) e consulta de movimentações (`310 ms`) (`N1`) | `E1` | Demais rotas e sistemas normais; falha isolada em `/exportar-pdf` → **Refutada (escalar ao N2)** |
| **H3** | Regressão de performance na API/PostgreSQL introduzida pela `v3.2.1` sob volume mensal | Correlação de `req-742a9c` nos logs da API e *slow query* + teste de recorte de 7 dias (`N2/N3`) | `E2`, `E3` | 7 dias (`420` linhas) em `2,14s`; 30 dias (`18.400` linhas) estoura `30s` por *Seq Scan* de `31,48s` → **Confirmada (Confiança Alta)** |

### Comparativo de Latência por Fase

| Fase do Atendimento | Versão | Request ID | Escopo / Linhas | Tempo no Banco | Resposta da API | Status |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **Antes do contorno (Incidente)** | `v3.2.1` | `req-742a9c` | 30 dias (`18.400`) | `31.482,55 ms` *(Seq Scan)* | `30.012 ms` | `HTTP 504` |
| **Contorno operacional (N2)** | `v3.2.1` | `req-742b14` | 7 dias (`420`) | — | `2.140 ms` | `HTTP 200` |
| **Após correção definitiva (N3 / CHG-310)** | `v3.2.2` | `req-742f01` | 30 dias (`18.400`) | `412,30 ms` *(Index Scan)* | `1.810 ms` | `HTTP 200` |

> **Análise Crítica e Limites da Inferência:** Antes (`v3.2.1`) e pós-correção (`v3.2.2`) são comparáveis por cobrirem a mesma competência (`18.400` linhas); o contorno (`420` linhas) mitiga o impacto imediato, mas não comprova correção definitiva. Em produção real, a validação completa exigiria monitoramento de 24h–48h sob concorrência simultânea dos 12 analistas.

---

## 4. Decisão Técnica: Contorno vs. Correção Definitiva (`CHG-310`)

| Alternativa Avaliada | Prós | Contras / Riscos | Decisão |
| :--- | :--- | :--- | :---: |
| **Contorno N2:** Exportação fatiada por 7 dias (`POP`) | Restaura o fechamento em minutos (`2,14s`) e preserva a tag fiscal | Operação manual em 4 lotes; não elimina a causa raiz | **Aplicada temporariamente** |
| **A) Índice `CONCURRENTLY` + otimização (`v3.2.2`)** | Trata a causa raiz (`1,81s`), não bloqueia escritas e mantém conformidade fiscal | Requer homologação, janela aprovada (`CAB`) e plano de reversão | **Escolhida (`CHG-310`)** |
| **B) Aumentar timeout do gateway para 60s** | Ajuste rápido de configuração | Mascara o sintoma e mantém sobrecarga de CPU/disco no PostgreSQL | **Descartada** |
| **C) Rollback imediato para `v3.2.0`** | Reverteria a query pesada | Viola obrigação fiscal recém-implantada na `v3.2.1` | **Descartada** |

---

## 5. Honestidade Técnica (R7) e Proteção de Dados (R8)

Todo o cenário, solicitante, horários e logs deste repositório são **100% fictícios e sanitizados**, sem credenciais, senhas, tokens, CPFs ou IPs reais. Nenhuma expectativa foi apresentada como teste produtivo real:

- **`[EXECUTADO]`** — Leitura orientada do contexto, matriz de priorização, construção do artefato HTML com 6 abas, geração do relatório técnico em PDF (14 tópicos), redação da `KB-118` e produção/edição do vídeo narrado (`04:52`).
- **`[SIMULADO]`** — Relato da usuária fictícia, testes de navegador/estação, logs sintéticos (`E1`–`E3`), linha do tempo, handoffs, comunicações, contorno semanal e validação funcional com a usuária.
- **`[PROPOSTO]`** — Mudança controlada `CHG-310` (`CREATE INDEX CONCURRENTLY idx_auditoria_log_mov_id` + `v3.2.2`), janela de manutenção (`19h00–20h00`), plano de reversão (`DROP INDEX CONCURRENTLY`) e testes de carga em homologação.

---

## 6. Matriz de Atendimento aos Critérios da Rubrica (R1–R8)

| Requisito | Critério Avaliado | Cobertura no Projeto `INC-0742` |
| :---: | :--- | :--- |
| **R1** | Leitura de contexto, pressupostos e lacunas | Fatos, pressupostos explícitos e 3 lacunas pendentes registradas com responsáveis |
| **R2** | Ticket completo e prioridade justificada | Todos os campos mínimos + cálculo `Impacto Médio × Urgência Alta = P2` |
| **R3** | Respeito rigoroso às alçadas | N1 não reiniciou servidor; N2 não fez rollback ilegal nem alterou banco; N3 atuou via `CHG-310` |
| **R4** | Investigação rastreável + ≥ 3 evidências | Hipóteses `H1–H3` vinculadas às evidências `E1–E3` + comparativo de latência |
| **R5** | Contorno ≠ correção + grau de confiança | Contorno semanal separado da `CHG-310`, com *trade-offs*, reversão e confiança **Alta** |
| **R6** | Comunicações claras com próximo passo e horário | Abertura (`09h50`), atualização com contorno (`14h00`), handoffs `N1→N2`/`N2→N3` e encerramento |
| **R7** | Honestidade técnica | Marcações explícitas `[EXECUTADO]`, `[SIMULADO]` e `[PROPOSTO]` + declaração assinada |
| **R8** | Segurança e sanitização + KCS | Zero dados sensíveis + artigo reutilizável **`KB-118`** pronto para a equipe |

---

## 7. Estrutura do Repositório

```text
sctec-suporte-ti-inc-0742/
├── README.md                                                              # Documentação completa do projeto (este arquivo)
├── index.html                                                             # Artefato interativo do projeto (6 abas + Aba Atendimento)
├── Relatorio_PAI_FinanWeb_v3_2_1_Erro_HTTP_504_Gateway_Timeout_na_e.pdf   # Relatório Técnico oficial (14 tópicos — Guia v1.1)
├── docs/                                                                  # Versão de leitura offline do artefato
│   └── artefato_completo_6_abas_INC-0742.pdf                              # Espelho em PDF do site interativo (6 abas)
└── evidencias/                                                            # Evidências sintéticas e sanitizadas (R4 / R8)
    ├── evidencia_01_console_rede.txt                                      # E1 (N1): Console/Rede — HTTP 504 (30.012 ms, req-742a9c)
    ├── evidencia_02_finan_api.log                                         # E2 (N2): Logs finan-api (timeout, contorno 7d e v3.2.2)
    └── evidencia_03_slow_query.sql                                        # E3 (N2/N3): Slow query PostgreSQL (Seq Scan vs Index Scan)
```

### Navegação das 6 Abas do Artefato (`index.html`)

1. **Documentação do projeto:** Contexto, regras aplicáveis, alçadas, pressupostos e lacunas pendentes.
2. **Atendimento *(obrigatória)*:** Registro completo do ticket `INC-0742`, priorização, linha do tempo e decisões.
3. **Evidências:** Comparativo de latência por fase, logs sanitizados `E1–E3`, 6 perguntas críticas e quadro R7.
4. **Comunicação:** Mensagens ao usuário (abertura, contorno e encerramento) e handoffs internos `N1 → N2` e `N2 → N3`.
5. **Solução e conhecimento:** Contorno vs. mudança `CHG-310`, validações técnica/usuário e artigo **`KB-118`**.
6. **Relatório e apresentação:** Mapeamento dos 14 tópicos, roteiro do vídeo de até 5 minutos e conferência da rubrica.

---

## 8. Como Executar Localmente

1. Clone ou baixe este repositório:

```bash
git clone https://github.com/MariaAlineMees/sctec-suporte-ti-inc-0742.git
```

2. Abra o arquivo `index.html` diretamente em qualquer navegador moderno (não requer servidor, instalação de dependências ou acesso à internet).

---

## 9. Referências Técnicas

- Material Didático **SCTEC Aperfeiçoar — Suporte de TI [T1]** (`MOD.UN.S01` e `MOD.UN.S02` — FIESC / SENAI)
- **ITIL 4** — Práticas de Gerenciamento de Incidentes, Mudanças e Service Desk
- **KCS v6 (Knowledge-Centered Service)** — Estrutura de Artigos de Conhecimento (*Issue, Environment, Resolution, Cause*)
- **CISA** — Boas práticas de segurança em suporte remoto e comunicação em incidentes

---

## 10. Autoria

Desenvolvido de forma individual por **Maria Aline Mees** como entrega final do **Projeto Avaliativo Integrador** da trilha **SCTEC Aperfeiçoar — Suporte de TI [T1]** (FIESC / SENAI), sob mentoria de **Thiago F. de Souza Areco**.

[![GitHub](https://img.shields.io/badge/GitHub-MariaAlineMees-0b0f0c?style=for-the-badge&logo=github&logoColor=white)](https://github.com/MariaAlineMees)

> **Aviso de Privacidade e Uso Didático (R8):** Todo o conteúdo deste repositório foi elaborado exclusivamente para fins educacionais. Nomes, e-mails, domínios, identificadores de requisição e registros de log são 100% fictícios e sanitizados.
