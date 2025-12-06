-- #######################################################
-- # ARQUIVO SQL: CRIAÇÃO E POPULAÇÃO DO STAR SCHEMA UNIVERSIDADE
-- #######################################################

-- 1. CRIAÇÃO DO ESQUEMA ESTRELA (DDL)

-- Tabela de Dimensão Aluno
CREATE TABLE DimAluno (
    AlunoKey INT IDENTITY(1,1) PRIMARY KEY,
    idAluno INT
);

-- Tabela de Dimensão Departamento
CREATE TABLE DimDepartamento (
    DepartamentoKey INT IDENTITY(1,1) PRIMARY KEY,
    idDepartamento INT,
    Nome VARCHAR(45),
    Campus VARCHAR(45)
);

-- Tabela de Dimensão Curso
CREATE TABLE DimCurso (
    CursoKey INT IDENTITY(1,1) PRIMARY KEY,
    idCurso INT,
    DepartamentoKey INT,
    NomeCurso VARCHAR(100),
    FOREIGN KEY (DepartamentoKey) REFERENCES DimDepartamento(DepartamentoKey)
);

-- Tabela de Dimensão Professor
CREATE TABLE DimProfessor (
    ProfessorKey INT IDENTITY(1,1) PRIMARY KEY,
    idProfessor INT,
    DepartamentoKey INT,
    Coordenador BIT,
    FOREIGN KEY (DepartamentoKey) REFERENCES DimDepartamento(DepartamentoKey)
);

-- Tabela de Dimensão Disciplina
CREATE TABLE DimDisciplina (
    DisciplinaKey INT IDENTITY(1,1) PRIMARY KEY,
    idDisciplina INT,
    ProfessorKey INT,
    NomeDisciplina VARCHAR(100),
    FOREIGN KEY (ProfessorKey) REFERENCES DimProfessor(ProfessorKey)
);

-- Tabela de Dimensão Calendário/Tempo
CREATE TABLE DimCalendario (
    DataKey INT PRIMARY KEY,
    Data DATE,
    Ano INT,
    Semestre INT,
    Mes INT,
    NomeMes VARCHAR(20)
);

-- Tabela de Fato Matrícula
CREATE TABLE FatoMatricula (
    MatriculaKey INT IDENTITY(1,1) PRIMARY KEY,
    AlunoKey INT NOT NULL,
    DisciplinaKey INT NOT NULL,
    CursoKey INT,
    ProfessorKey INT,
    DepartamentoKey INT,
    DataKey INT,
    Situacao VARCHAR(20),
    NotaFinal DECIMAL(5,2),
    Frequencia DECIMAL(5,2),
    FOREIGN KEY (AlunoKey) REFERENCES DimAluno(AlunoKey),
    FOREIGN KEY (DisciplinaKey) REFERENCES DimDisciplina(DisciplinaKey),
    FOREIGN KEY (CursoKey) REFERENCES DimCurso(CursoKey),
    FOREIGN KEY (ProfessorKey) REFERENCES DimProfessor(ProfessorKey),
    FOREIGN KEY (DepartamentoKey) REFERENCES DimDepartamento(DepartamentoKey),
    FOREIGN KEY (DataKey) REFERENCES DimCalendario(DataKey)
);

----------------------------------------------------------------------
-- 2. INSERÇÃO DE DADOS DE EXEMPLO (DML)
----------------------------------------------------------------------

-- DimDepartamento
INSERT INTO DimDepartamento (idDepartamento, Nome, Campus) VALUES
(100, 'Ciências Exatas e Engenharia', 'Principal'),
(200, 'Ciências Humanas e Sociais', 'Anexo');

-- DimCurso
INSERT INTO DimCurso (idCurso, DepartamentoKey, NomeCurso) VALUES
(10, 1, 'Engenharia de Software'),
(11, 1, 'Ciência da Computação'),
(20, 2, 'História'),
(21, 2, 'Psicologia');

-- DimProfessor
INSERT INTO DimProfessor (idProfessor, DepartamentoKey, Coordenador) VALUES
(501, 1, 1), 
(502, 1, 0),
(601, 2, 1),
(602, 2, 0);

-- DimDisciplina
INSERT INTO DimDisciplina (idDisciplina, ProfessorKey, NomeDisciplina) VALUES
(1001, 1, 'Estrutura de Dados'),
(1002, 2, 'Banco de Dados'),
(2001, 3, 'História Contemporânea'),
(2002, 4, 'Psicologia Social');

-- DimAluno
INSERT INTO DimAluno (idAluno) VALUES
(10001), 
(10002), 
(10003); 

-- DimCalendario
INSERT INTO DimCalendario (DataKey, Data, Ano, Semestre, Mes, NomeMes) VALUES
(20240315, '2024-03-15', 2024, 1, 3, 'Março'),
(20240630, '2024-06-30', 2024, 1, 6, 'Junho');

-- FatoMatricula
INSERT INTO FatoMatricula (AlunoKey, DisciplinaKey, CursoKey, ProfessorKey, DepartamentoKey, DataKey, Situacao, NotaFinal, Frequencia) VALUES
(1, 1, 1, 1, 1, 20240630, 'Aprovado', 8.50, 90.00),         
(2, 2, 2, 2, 1, 20240630, 'Reprovado por Nota', 4.25, 85.00),  
(3, 3, 3, 3, 2, 20240630, 'Aprovado', 9.50, 100.00),        
(1, 4, 4, 4, 2, 20240630, 'Reprovado por Frequencia', 7.00, 70.00); 

----------------------------------------------------------------------
-- 3. CONSULTA DE EXEMPLO: TAXA DE APROVAÇÃO POR DEPARTAMENTO E DISCIPLINA
----------------------------------------------------------------------

SELECT
    DD.Nome AS NomeDepartamento,
    DDi.NomeDisciplina,
    COUNT(FM.MatriculaKey) AS TotalMatriculas,
    SUM(CASE WHEN FM.Situacao = 'Aprovado' THEN 1 ELSE 0 END) AS TotalAprovados,
    CAST(SUM(CASE WHEN FM.Situacao = 'Aprovado' THEN 1 ELSE 0 END) AS DECIMAL(5,2)) * 100 / COUNT(FM.MatriculaKey) AS TaxaAprovacaoPercentual
FROM
    FatoMatricula AS FM
JOIN
    DimDepartamento AS DD ON FM.DepartamentoKey = DD.DepartamentoKey
JOIN
    DimDisciplina AS DDi ON FM.DisciplinaKey = DDi.DisciplinaKey
GROUP BY
    DD.Nome, DDi.NomeDisciplina
ORDER BY
    TaxaAprovacaoPercentual DESC;