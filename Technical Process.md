# Technical Process

## 1. Objetivo

Descrever as decisões técnicas, premissas, alternativas avaliadas e justificativas adotadas para garantir a execução do processo de migração de contratos conforme detalhado no `README.md`.

---

## 2. Premissas

Existência dos serviços
- Lambda Inicia Tombamento
- Lambda Processa Tombamento
- Glue Job
- S3 Contratos Pendentes
- S3 Contratos Processados
- SNS Fanout
- Fila SQS - Com retry e DLQ

---

## 3. Tarefas Técnicas - to-to list

### 3.1 Modelo de dados

### 3.2 Lambda inicia-tombamento
- Recebe parâmetros para definição de lotes, filtros e intervalos de execução para interação com o Glue.
    - [ ] 

### 3.3 Glue ETL
Esperada alto volume de contratos em base pré-existente.
- `Extract`: Extrai os contratos da base pré-existente RDS "Base-B".
- `Transform`: Validação dos dados
- `Load`: Carregamento de contratos em bucket S3 contratos-pendentes no formato .json

### 3.2 Extração de Dados

- Critérios para parametrização da extração.
[ ] 
- Formato e estrutura dos arquivos gerados.
- Estratégias para garantir integridade e rastreabilidade dos dados extraídos.

### 3.3 Orquestração e Processamento

- Justificativa para uso de SNS/SQS para comunicação assíncrona.
- Estratégias para controle de lotes, paralelismo e reprocessamento.
- Detalhes sobre tratamento de erros e logs.

### 3.4 Migração via API

- Estratégia para reaproveitamento do trilho de adesão.
- Detalhamento do uso do header `x-canal-origem: Tombamento`.
- Garantias de idempotência e controle de duplicidade.

### 3.5 Segurança e Compliance

- Estratégias de isolamento de ambientes (VPCs, IAM, etc).
- Controle de acesso a dados sensíveis.
- Medidas para garantir conformidade com auditoria.

---

## 4. Alternativas Avaliadas

- Descrever alternativas técnicas consideradas e motivos para rejeição.
  - Exemplo: Uso de EC2 vs Lambda.
  - Exemplo: Processamento síncrono vs assíncrono.

---

## 5. Riscos e Mitigações

- Listar riscos identificados e estratégias de mitigação.
  - Exemplo: Falha na comunicação entre serviços → Retry e DLQ no SQS.
  - Exemplo: Inconsistência de dados → Validação e logs detalhados.

---

## 6. Métricas e Observabilidade

- [ ] Garantir rastreabilidade via tracing durante todo o processo a partir de *Lambda Inicia Tombamento*

- [ ] Avaliar uso de CloudWatch e SigNoz (Datadog server open source)

- [ ] Adicionar libs de observabilidade nos Lambdas.

---

## 8. Anexos

- Exemplos de payloads, templates de logs, queries de auditoria, etc.