-- =====================================================
-- QUANTIDADE DE FUNCIONÁRIOS POR DEPARTAMENTO
-- =====================================================
	

select 
	d.nome AS departamento,
	COUNT(*) AS total_funcionarios
	FROM funcionario f
	JOIN departamento d ON f.id_departamento = d.id_departamento
	GROUP BY d.nome

-- =====================================================
-- QUANTIDADE DE FUNCIONÁRIOS POR CARGO
-- =====================================================
    
SELECT
c.nome AS cargo,
COUNT(*) AS total_funcionarios
FROM funcionario f
JOIN cargo c ON f.id_cargo = c.id_cargo
GROUP BY c.nome
ORDER BY total_funcionarios DESC

-- =====================================================
-- QUANTIDADE DE FUNCIONÁRIOS POR DEPARTAMENTO
-- (ORDENADO DO MAIOR PARA O MENOR)
-- =====================================================

SELECT 
d.nome AS departamento,
COUNT(*) AS total_funcionarios
FROM funcionario f
JOIN departamento d ON f.id_departamento = d.id_departamento
GROUP BY d.nome
ORDER BY total_funcionarios DESC

-- =====================================================
-- MÉDIA SALARIAL POR DEPARTAMENTO
-- =====================================================

SELECT 
d.nome AS departamento,
ROUND(AVG(v.valor), 2) AS salario_medio
FROM funcionario f
JOIN departamento d ON f.id_departamento = d.id_departamento
JOIN salario v ON v.id_funcionario = f.id_funcionario
GROUP BY d.nome
ORDER BY salario_medio DESC

-- =====================================================
-- MÉDIA SALARIAL POR Cargo
-- =====================================================

SELECT
c.nome AS cargo,
ROUND(AVG(v.valor), 2) AS salario_medio
FROM funcionario f
JOIN cargo c ON c.id_cargo = f.id_cargo
JOIN salario v ON v.id_funcionario = f.id_funcionario
GROUP BY c.nome
ORDER BY salario_medio DESC

-- =====================================================
-- TOTAL DE SALÁRIO POR DEPARTAMENTO
-- ===================================================== 

SELECT
d.nome AS departamento,
ROUND(SUM(v.valor), 2) AS total_salario_departamento
FROM funcionario f
JOIN departamento d ON f.id_departamento = d.id_departamento
JOIN salario v ON v.id_funcionario = f.id_funcionario
GROUP BY d.nome
ORDER BY total_salario_departamento DESC

-- =====================================================
-- FUNCIONÁRIOS COM SALÁRIO ATUAL
-- =====================================================

SELECT
f.nome,
d.nome AS departamento,
c.nome AS cargo,
v.valor AS salario
FROM funcionario f
JOIN departamento d ON f.id_departamento = d.id_departamento
JOIN salario v ON v.id_funcionario = f.id_funcionario
JOIN cargo c ON c.id_cargo = f.id_cargo
	JOIN (
			SELECT 
            id_funcionario,
            MAX(data_inicio) AS ultima_data
            FROM salario
            GROUP BY id_funcionario
		) ult
        ON ult.id_funcionario = v.id_funcionario
        AND ult.ultima_data = v.data_inicio
	ORDER BY v.valor DESC

-- =====================================================
-- DEPARTAMENTO COM MAIOR FOLHA SALARIAL
-- =====================================================
	
    SELECT
    d.nome AS departamento,
    ROUND(SUM(v.valor), 2) AS folha_total
    FROM funcionario f
    JOIN departamento d ON f.id_departamento = d.id_departamento
    JOIN salario v ON v.id_funcionario = f.id_funcionario
		JOIN (
				SELECT
                id_funcionario,
                MAX(data_inicio) AS ultima_data
                FROM salario
                GROUP BY id_funcionario
			) ult
            ON ult.id_funcionario = v.id_funcionario
            AND ult.ultima_data = v.data_inicio
    GROUP BY d.nome
    ORDER BY folha_total DESC
    LIMIT 1

    
-- =====================================================
-- TOP 3 CARGOS COM MAIOR MÉDIA SALARIAL
-- =====================================================
    
SELECT
c.nome AS cargo,
ROUND(AVG(v.valor), 2) AS salario_medio
FROM funcionario f
JOIN salario v ON v.id_funcionario = f.id_funcionario
JOIN cargo c ON c.id_cargo = f.id_cargo
	JOIN (
			SELECT
            id_funcionario,
            MAX(data_inicio) AS ultima_data
            FROM salario
            GROUP BY id_funcionario
		) ult
		ON ult.id_funcionario = v.id_funcionario
        AND ult.ultima_data = v.data_inicio
GROUP BY c.nome
ORDER BY salario_medio DESC
LIMIT 3


-- =====================================================
-- FUNCIONÁRIO COM MAIOR SALÁRIO
-- =====================================================

SELECT 
f.nome,
v.valor AS salario,
c.nome AS cargo
FROM funcionario f
JOIN salario v ON v.id_funcionario = f.id_funcionario
JOIN cargo c ON c.id_cargo = f.id_cargo
	JOIN (
			SELECT
            id_funcionario,
            MAX(data_inicio) AS ultima_data
            FROM salario
            GROUP BY id_funcionario
		) ult
		ON ult.id_funcionario = v.id_funcionario
        AND ult.ultima_data = v.data_inicio
ORDER BY v.valor DESC
LIMIT 1

-- =====================================================
-- TABELA DE DEMISSÕES
-- =====================================================

CREATE TABLE demissao (
id_demissao INT PRIMARY KEY AUTO_INCREMENT,
id_funcionario INT NOT NULL,
data_demissao DATE NOT NULL,
motivo_demissao VARCHAR(100) NOT NULL,
tipo_desligamento VARCHAR(100) NOT NULL,
observacao TEXT,

FOREIGN KEY (id_funcionario) REFERENCES funcionario(id_funcionario)
);


-- =====================================================
-- ADIÇÃO DE COLUNAS NA TABELA FUNCIONÁRIO
-- =====================================================

SELECT * FROM funcionario
ALTER TABLE funcionario
ADD COLUMN genero VARCHAR(20),
ADD COLUMN data_nascimento DATE;


-- =====================================================
-- TOTAL DE FUNCIONÁRIOS ATIVOS E SALÁRIO MÉDIO
-- =====================================================

SELECT
COUNT(f.id_funcionario) AS funcionarios_ativos,
ROUND(AVG(v.valor), 2) AS salario_medio
FROM funcionario f
JOIN salario v ON f.id_funcionario = v.id_funcionario
LEFT JOIN demissao d ON f.id_funcionario = d.id_funcionario
	JOIN (
			SELECT
				id_funcionario,
                MAX(data_inicio) AS ultima_data
                FROM salario
                GROUP BY id_funcionario
			) ult
			ON ult.id_funcionario = v.id_funcionario
            AND ult.ultima_data = v.data_inicio
WHERE d.id_demissao IS NULL


-- =====================================================
-- TEMPO MÉDIO DE EMPRESA DOS FUNCIONÁRIOS
-- =====================================================

SELECT
ROUND(AVG(DATEDIFF(CURDATE(), f.data_admissao)), 0) AS tempo_medio_dias
FROM funcionario f
LEFT JOIN demissao d ON f.id_funcionario = d.id_funcionario
WHERE d.id_demissao IS NULL

-- =====================================================
-- DISTRIBUIÇÃO DE FUNCIONÁRIOS POR GÊNERO
-- =====================================================



SELECT
f.genero,
COUNT(*) AS total,
AVG(total) AS media_genero
FROM funcionario f
LEFT JOIN demissao d ON f.id_funcionario = d.id_funcionario
WHERE d.id_demissao IS NULL
GROUP BY f.genero


-- =====================================================
-- VIEW ANALÍTICA DE RECURSOS HUMANOS
-- BASE PRINCIPAL PARA POWER BI
-- =====================================================

SELECT
f.id_funcionario,
f.nome,
f.data_admissao,
f.genero,
f.data_nascimento,
v.valor AS salario_atual,
c.nome AS cargo,
d.nome AS departamento,
FLOOR(DATEDIFF(CURDATE(), f.data_nascimento) / 365) AS idade,
FLOOR(DATEDIFF(CURDATE(), f.data_admissao) / 365) AS tempo_empresa_anos,
e.data_demissao,
e.motivo_demissao,
e.tipo_desligamento,
CASE 
	WHEN e.id_demissao IS NULL THEN 'Ativo'
    ELSE 'Desligado'
END AS status
FROM funcionario f
LEFT JOIN demissao e ON f.id_funcionario = e.id_funcionario
JOIN departamento d ON f.id_departamento = d.id_departamento
JOIN cargo c ON c.id_cargo = f.id_cargo
JOIN salario v ON v.id_funcionario = f.id_funcionario
	JOIN (	SELECT
			id_funcionario,
            MAX(data_inicio) AS ultima_data
            FROM salario
            GROUP BY id_funcionario
            )ult
			ON ult.id_funcionario = v.id_funcionario
            AND ult.ultima_data = v.data_inicio






