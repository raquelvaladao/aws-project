CREATE TABLE IF NOT EXISTS contrato (
    numero_contrato VARCHAR(255) PRIMARY KEY,
    id_cliente_recebedor UUID NOT NULL,
    id_cliente_pagador UUID NOT NULL,
    agencia_pagador VARCHAR(50) NOT NULL,
    conta_pagador VARCHAR(50) NOT NULL,
    periodicidade_contrato VARCHAR(50) NOT NULL,
    valor_contrato VARCHAR(255)
);
