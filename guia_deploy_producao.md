# Guia de Deploy em Produção: Do Local para o Mundo Real
Autor: Rodrigo Miranda
Data: 24 de Novembro de 2025

Este documento detalha a jornada de um projeto de Engenharia de Dados (dbt + Airflow) saindo do ambiente de desenvolvimento local (seu laptop) para um ambiente de produção empresarial robusto.

---

## 1. O Cenário: "Na minha máquina funciona" vs. Produção

Hoje, no nosso exercício, simulamos a produção usando **Docker** no seu computador.
- **Local:** Docker Desktop rodando containers de Airflow e Postgres.
- **Realidade Empresarial:** Ninguém roda produção em laptop. Usamos servidores na nuvem gerenciados.

### Por que não usar Docker "puro" em produção sempre?
Embora possível (em startups ou projetos pequenos usando EC2/VMs), grandes empresas evitam gerenciar servidores "na mão". Elas preferem serviços gerenciados (PaaS/SaaS) para focar nos dados, não na infraestrutura (atualizar OS, patches de segurança, escalar memória, etc).

---

## 2. As Estratégias de Deploy de Airflow

Existem 3 formas principais de rodar Airflow em produção hoje em dia:

### Opção A: Managed Services (A mais comum em Big Techs/Enterprises)
O provedor de nuvem cuida de tudo. Você só entrega o código.
- **GCP:** Cloud Composer (baseado em Kubernetes).
- **AWS:** MWAA (Managed Workflows for Apache Airflow).
- **Independente:** Astronomer (SaaS focado só em Airflow).

**Como funciona o deploy aqui?**
1. Você faz commit do código no Git (`git push`).
2. Uma esteira CI/CD (GitHub Actions / GitLab CI) detecta a mudança.
3. A esteira copia a pasta `dags/` para o Bucket S3/GCS do ambiente.
4. O Airflow lê desse Bucket e atualiza as DAGs automaticamente em segundos.

### Opção B: Kubernetes (K8s) - "Hardcore Mode"
Para empresas que querem controle total e zero custo de licença de serviços gerenciados.
- Usam o **Helm Chart** oficial do Airflow.
- **Vantagem:** Infinitamente escalável e barato (se você tiver um time de DevOps bom).
- **Desvantagem:** Complexidade altíssima de manutenção. Se o cluster cair, é problema seu.

### Opção C: VM / EC2 com Docker Compose
Igual ao que fizemos hoje, mas rodando numa máquina virtual Linux na nuvem.
- **Vantagem:** Barato e simples para times pequenos.
- **Desvantagem:** Não escala bem (se tiver 1000 DAGs, a máquina trava). Single Point of Failure (se a máquina reiniciar, o Airflow para).

---

## 3. O Ritual de Passagem (CI/CD)

Em produção, **humanos não tocam em servidores**.
Ninguém entra no servidor e digita `git pull`. O processo deve ser automatizado.

### O Pipeline de Deploy (Exemplo Típico)

1. **Pull Request (PR):**
   - Rodrigo cria uma branch `feature/nova-tabela`.
   - Abre um PR para a `main`.

2. **Continuous Integration (CI) - O Porteiro:**
   - Ao abrir o PR, o GitHub Actions dispara testes automáticos:
     - `sqlfluff lint`: O SQL está bonito?
     - `dbt compile`: O código faz sentido ou tem erro de sintaxe?
     - `pytest`: Os testes unitários Python das DAGs passaram?
   - Se algo falhar ❌, o botão de "Merge" fica bloqueado.

3. **Continuous Deployment (CD) - O Entregador:**
   - Tech Lead aprova e faz o Merge na `main`.
   - O GitHub Actions dispara o deploy:
     - **Passo 1:** Constrói a imagem Docker customizada (se mudou libs Python).
     - **Passo 2:** Sobe essa imagem para o Container Registry (ECR/GCR).
     - **Passo 3:** Avisa o Airflow (Composer/EKS) para usar a nova imagem ou sincroniza os arquivos de DAGs no Bucket.

---

## 4. Diferenças Cruciais no Código (Local vs. Prod)

### A. Conexões e Segredos (Nunca no código!)
- **Local:** Usamos `dbt-key.json` na pasta do projeto.
- **Produção:**
  - **JAMAIS** comite chaves `.json` ou senhas no Git.
  - O Airflow busca senhas em "Secret Managers" (AWS Secrets Manager / GCP Secret Manager) ou Variáveis de Ambiente injetadas pelo Kubernetes.
  - No `profiles.yml`, em vez de caminho de arquivo, usamos env vars: `keyfile: "{{ env_var('DBT_GOOGLE_KEYFILE') }}"`.

### B. Execução do dbt (Onde ele roda?)
- **Local:** BashOperator rodando `dbt run` na mesma máquina.
- **Produção (Kubernetes/Composer):**
  - Usamos `KubernetesPodOperator`.
  - Cada tarefa do dbt sobe um container "descartável" isolado só para rodar aquele comando e morre depois.
  - Isso garante que uma DAG pesada não roube memória da outra.

### C. Monitoramento e Alertas
- **Local:** Olhamos os quadradinhos vermelhos na tela.
- **Produção:**
  - Configuramos `on_failure_callback` nas DAGs.
  - Se falhar, o Airflow manda mensagem no **Slack** do time de dados ou abre incidente no PagerDuty.
  - Logs são enviados para Datadog/CloudWatch, não ficam só no arquivo local.

---

## 5. Resumo para Entrevista

**Entrevistador:** "Como você levaria esse projeto para produção?"

**Sua Resposta:**
"O projeto atual está 'Dockerizado', o que facilita muito. Para produção, eu seguiria estes passos:
1. **Infra:** Migraria do Docker Compose local para um **Cloud Composer (GCP)** ou MWAA, para ter escalabilidade gerenciada.
2. **CI/CD:** Configuraria uma pipeline no GitHub Actions. Ao mergear na `main`, ele rodaria `dbt build` em staging e, se passar, sincronizaria as DAGs com o Bucket do Composer.
3. **Segurança:** Removeria a chave JSON local e passaria a usar a **Service Account** nativa do Worker do Airflow (Workload Identity), eliminando gestão de chaves.
4. **Observabilidade:** Configuraria alertas no Slack para falhas de tasks críticas e usaria o dbt artifacts para monitorar performance dos modelos ao longo do tempo."

