# Migração de Contratos de Recorrência

## 1. Necessidade

Realizar a migração dos contratos pertencentes a um produto de recebimentos recorrentes que será descontinuado, utilizando a estrutura e o fluxo de adesão já existentes no novo produto.  
O processo deverá ocorrer de forma **transparente para as partes envolvidas** — recebedor e pagador — **sem exigir qualquer interação manual** ou ação adicional de nenhuma delas.

---

## 2. Contexto

Sob demanda, será gerada uma **extração parametrizável** da base de contratos do **Produto de Recorrência A**, contendo todas as informações necessárias para a criação dos contratos correspondentes no **Produto de Recorrência B**.  

Por razões de **auditoria**, **rastreabilidade** e **validação das regras de negócio** do novo produto, a migração deverá ser executada **por meio do trilho de adesão já existente**, disponibilizado para integração via **API**.  

Cada contrato migrado deverá conter um **identificador de origem**, permitindo que o sistema reconheça sua procedência e realize o **bypass da etapa de autorização do pagador**, de forma que o contrato seja automaticamente **aprovado e habilitado** no novo ambiente.

---

## 3. Considerações Técnicas e de Negócio

- Garantir a **integridade dos dados** e a **consistência das regras contratuais** entre os produtos A e B.  
- Implementar **tratamento de erros e logs detalhados**, assegurando rastreabilidade completa de cada contrato migrado.  
- Utilizar **parâmetros configuráveis** para definição de lotes, filtros e intervalos de execução, facilitando reprocessamentos futuros.  
- Persistir a **identificação de origem** do contrato, permitindo auditoria e reconciliação posterior.  
- Assegurar que o processo de migração possa ser **reexecutado de forma idempotente**, sem duplicação de contratos.

---

## 4. Resultado Esperado

Ao término da execução, todos os contratos válidos do Produto A deverão estar devidamente **replicados e ativos** no Produto B, com **histórico de adesão preservado**, **sem impacto operacional** e **sem necessidade de intervenção manual** por parte de recebedores ou pagadores.

---

## 5. Arquitetura proposta:

<img width="6056" height="3648" alt="Image" src="https://github.com/user-attachments/assets/014ba3d0-4778-4072-b475-64a8cd4cfbf5" />

Fonte: https://drive.google.com/file/d/1p6e1ohSy9HAWlRCf7Z5WA6Jb_D6Q4yWY/view?usp=sharing

A proposta combina serviços *serverless* e gerenciados da AWS, garantindo alta disponibilidade, rastreabilidade e baixo custo operacional.  

Buscamos aproveitar dos seguintes beneficios:

- maior resiliência, facilidade de manutenção e reprocessamento controlado em caso de falhas.
- redução de custos e eliminação de sobrecarga de infraestrutura.
- alta rastreabilidade, conformidade com auditoria e facilidade de diagnóstico de falhas.
- redução de esforço de desenvolvimento e alinhamento com os fluxos já validados e homologados.
- conformidade com boas práticas de segurança e redução da superfície de ataque.
- alta escalabilidade, performance previsível e controle de throughput.
- visibilidade ponta a ponta, monitoramento contínuo e alertas automatizados.


#### Modularidade e Desacoplamento

Cada componente possui uma responsabilidade clara (extração, processamento, comando e adesão), e a comunicação entre eles ocorre de forma **assíncrona** por meio de **SNS** e **SQS**.  
O uso de buckets **S3 distintos** para arquivos pendentes e processados cria pontos de controle e facilita reprocessamentos parciais.

#### Uso de Serviços Gerenciados (Serverless)

A combinação de **AWS Glue**, **Lambda**, **S3**, **SNS** e **SQS** reduz a complexidade operacional e elimina a necessidade de servidores dedicados.  
Esses serviços escalam automaticamente conforme a demanda e permitem execução sob demanda (*pay-per-use*).


#### Fluxo Orquestrado e Auditável

O fluxo define uma trilha clara e rastreável desde a extração de contratos até a migração final.  
Cada transição (S3 → SNS → SQS → Lambda) gera **eventos auditáveis**, possibilitando o rastreamento do estado de cada contrato e o **reprocessamento idempotente**.

#### Reaproveitamento do Trilho Existente de Adesão

O processo de tombamento utiliza o mesmo **trilho de adesão do Produto B**, diferenciando-se apenas pelo **header**  
`x-canal-origem: Tombamento`, que permite o *bypass* na autorização do pagador.

#### Segurança e Isolamento de Ambientes

A arquitetura isola os componentes em **VPCs distintas** (Produto B, Interface Pagador) e utiliza **Gateways Privados** para comunicação segura.  
A base de dados (RDS) e os buckets S3 são acessíveis apenas por funções autorizadas.

####  Escalabilidade e Controle de Performance

O uso de **SQS** permite regular o ritmo de processamento, evitando sobrecarga no serviço de adesão.  
As **Lambdas** e **Glue Jobs** escalam automaticamente de acordo com o volume de contratos e permitem paralelização via **SNS Fanout**.

#### Clareza de Estados e Observabilidade

Os estados de cada etapa são refletidos em artefatos distintos (S3, SNS, SQS), facilitando a criação de métricas e dashboards em **CloudWatch**, **Athena** ou **EventBridge**.