# CHEAT SHEET: Roteiro de Execução para Entrevista Técnica
Autor: Rodrigo Miranda
Data: 24 de Novembro de 2025

Este roteiro cobre o fluxo "zero to hero" para resolver um case técnico ao vivo, demonstrando senioridade e domínio das ferramentas (dbt, BigQuery, Airflow, Git).

---

## FASE 1: Modelagem e Qualidade no dbt (O "Core")

### 1.1 Estrutura e Camadas
Não comece codando loucamente. Crie a estrutura:
- `staging/`: Limpeza básica, renomear colunas, casting de tipos. 1 arquivo por tabela fonte.
- `intermediate/`: Joins pesados e regras de negócio complexas.
- `marts/`: Tabelas finais para consumo (Fatos e Dimensões).

### 1.2 DRY (Don't Repeat Yourself) na Documentação
O entrevistador vai amar se você usar **Doc Blocks** para não repetir descrições.
- **Onde:** Crie um arquivo `models/docs/docs.md`.
- **Sintaxe:**
  ```markdown
  {% docs vendor_id_description %}
  Código do provedor que forneceu o registro (1=Creative, 2=VeriFone).
  {% enddocs %}
  ```
- **Uso no schema.yml:** `description: '{{ doc("vendor_id_description") }}'`

### 1.3 Performance (Partitioning & Clustering)
Se ele pedir para otimizar a tabela final (Mart) no BigQuery:
- **No arquivo SQL (`mart_kpis.sql`):**
  ```sql
  {{ config(
      materialized='table',
      partition_by={
        "field": "data_referencia",
        "data_type": "date",
        "granularity": "day"
      },
      cluster_by=["vendor_id", "payment_type"]
  ) }}
  ```
- **Explicação:** "Partitioning corta custos filtrando por data. Clustering acelera filtros comuns como 'vendor'."

### 1.4 Testes (A "Defesa")
Nunca entregue sem testes.
- **Schema Tests (`schema.yml`):** `unique`, `not_null`, `accepted_values`.
- **Unit Tests (dbt-expectations):** `expect_column_values_to_be_between`.
- **Singular Tests (`tests/custom_check.sql`):** SQL que retorna 0 linhas se tudo estiver certo (ex: valor total não pode ser negativo).

### 1.5 Documentação Visual
- Comando: `dbt docs generate && dbt docs serve`
- Mostre a tela de **Lineage Graph** para explicar o fluxo de dados.

---

## FASE 2: Git e Versionamento (A "Higiene")

Se for codar ao vivo:
1. `git checkout -b feature/melhoria-performance`
2. Faça as alterações.
3. `git add .`
4. `git commit -m "feat: adiciona particionamento na tabela de fatos"`
5. Explique que em produção isso abriria um PR para Code Review.

---

## FASE 3: Orquestração com Airflow (O "Show")

Se ele pedir para "colocar em produção" ou "agendar":

### 3.1 A Narrativa (Se não puder rodar Docker)
"Para orquestrar, utilizo o Airflow. O padrão de mercado é tratar o dbt como uma 'caixa preta' usando containers Docker para garantir isolamento."

### 3.2 O Setup Rápido (Se tiver que rodar)
1. **Dockerfile:** Cria a imagem com Airflow + dbt instalado.
2. **docker-compose.yml:** Sobe Postgres, Webserver e Scheduler. Mapeia a pasta do projeto (Volumes) para não precisar reconstruir a imagem a cada mudança de SQL.
3. **DAG Python:**
   - Use `BashOperator` para chamar o dbt.
   - **Ordem Sagrada:** `dbt deps` -> `dbt seed` -> `dbt run` -> `dbt test`.
   - **Idempotência:** Explique que se rodar a DAG 2 vezes, o resultado é o mesmo (o dbt dropa e recria tabelas ou usa merge incremental).

### 3.3 Backfill (A "Pergunta Difícil")
- Se ele perguntar "E se eu precisar reprocessar 2023 inteiro?":
  - "Uso a feature de **Backfill** do Airflow."
  - "Garanto que meu SQL usa a variável `{{ ds }}` do Airflow em vez de `current_date()` para respeitar a janela de tempo histórica."

---

## FASE 4: Comandos Essenciais (Decore estes!)

**Terminal:**
- `dbt run --select +nome_do_modelo`: Roda o modelo e tudo o que vem antes dele.
- `dbt test --select nome_do_modelo`: Testa só aquele modelo.
- `docker compose up --build`: Sobe o Airflow do zero.
- `docker compose restart airflow-webserver`: Reinicia se a interface travar.

**SQL (BigQuery):**
- `QUALIFY row_number() OVER (PARTITION BY id ORDER BY updated_at DESC) = 1`: A melhor forma de deduplicar dados mantendo o registro mais recente.

---

## Checklist Mental "Antes de Entregar"
1. [ ] O código roda? (`dbt run`)
2. [ ] Os testes passam? (`dbt test`)
3. [ ] O código está limpo? (Indentação, nomes claros)
4. [ ] A documentação (yml) está atualizada?
5. [ ] O commit message faz sentido?

