-- ============================================================================
-- AULA 06.B - CONTROLE DE ACESSO EM BANCO DE DADOS SQL SERVER
-- ============================================================================

-- ============================================================================
-- ATIVIDADE 01: User_B poderá selecionar todos os atributos da relação 
-- INSTRUCTOR e TAKES, exceto salary e grade, respectivamente.
-- ============================================================================

-- Revogar permissões anteriores (se houver)
REVOKE SELECT ON dbo.instructor FROM User_B;
REVOKE SELECT ON dbo.takes FROM User_B;

-- Conceder SELECT em todas as colunas da tabela INSTRUCTOR
GRANT SELECT ON dbo.instructor TO User_B;

-- Revogar SELECT na coluna salary de INSTRUCTOR
DENY SELECT ON dbo.instructor(salary) TO User_B;

-- Conceder SELECT em todas as colunas da tabela TAKES
GRANT SELECT ON dbo.takes TO User_B;

-- Revogar SELECT na coluna grade de TAKES
DENY SELECT ON dbo.takes(grade) TO User_B;


-- ============================================================================
-- ATIVIDADE 02: User_C poderá selecionar ou modificar a relação SECTION,
-- mas só poderá recuperar e modificar os atributos course_id, sec_id, 
-- semester e year.
-- ============================================================================

-- Criar uma view que expõe apenas as colunas permitidas
CREATE OR ALTER VIEW vw_section_limited AS
SELECT course_id, sec_id, semester, year FROM dbo.section;

-- Conceder SELECT, INSERT, UPDATE na view
GRANT SELECT ON dbo.vw_section_limited TO User_C;
GRANT INSERT ON dbo.vw_section_limited TO User_C;
GRANT UPDATE ON dbo.vw_section_limited TO User_C;

-- Negar acesso direto à tabela SECTION
REVOKE SELECT ON dbo.section FROM User_C;
REVOKE INSERT ON dbo.section FROM User_C;
REVOKE UPDATE ON dbo.section FROM User_C;
REVOKE DELETE ON dbo.section FROM User_C;


-- ============================================================================
-- ATIVIDADE 03: User_D poderá selecionar qualquer atributo das relações 
-- INSTRUCTOR e STUDENT. Poderá selecionar os atributos da view grade_points.
-- ============================================================================

-- Conceder SELECT em todas as colunas de INSTRUCTOR
GRANT SELECT ON dbo.instructor TO User_D;

-- Conceder SELECT em todas as colunas de STUDENT
GRANT SELECT ON dbo.student TO User_D;

-- Conceder SELECT na view grade_points
GRANT SELECT ON dbo.grade_points TO User_D;


-- ============================================================================
-- ATIVIDADE 04: User_E poderá selecionar qualquer atributo de STUDENT,
-- mas somente para tuplas de STUDENT que tem dept_name = 'Civil Eng.'
-- ============================================================================

-- Criar uma view para filtragem de dados
CREATE OR ALTER VIEW vw_student_civil_eng AS
SELECT * FROM dbo.student
WHERE dept_name = 'Civil Eng.';

-- Conceder SELECT apenas na view filtrada
GRANT SELECT ON dbo.vw_student_civil_eng TO User_E;

-- Negar acesso direto à tabela STUDENT
DENY SELECT ON dbo.student TO User_E;


-- ============================================================================
-- ATIVIDADE 05: Revogar os privilégios do usuário User_E
-- ============================================================================

-- Revogar todos os privilégios de User_E
REVOKE SELECT ON dbo.vw_student_civil_eng FROM User_E;
REVOKE SELECT ON dbo.student FROM User_E;


-- ============================================================================
-- ATIVIDADE 06: Mostre os privilégios concedidos aos usuários 
-- 'User_A', 'User_B', 'User_C', 'User_D' e 'User_E'
-- ============================================================================

PRINT '===============================================================';
PRINT 'PRIVILÉGIOS CONCEDIDOS AOS USUÁRIOS';
PRINT '===============================================================';
GO

-- Consulta para mostrar os privilégios de todos os usuários
SELECT  
    princ.name AS 'Usuário',
    princ.type_desc AS 'Tipo Usuário',
    perm.permission_name AS 'Permissão',
    perm.state_desc AS 'Estado',
    perm.class_desc AS 'Classe',
    CASE 
        WHEN perm.major_id = 0 THEN 'DATABASE'
        ELSE OBJECT_NAME(perm.major_id)
    END AS 'Objeto',
    COL_NAME(perm.major_id, perm.minor_id) AS 'Coluna'
FROM sys.database_principals AS princ
LEFT JOIN sys.database_permissions AS perm
    ON perm.grantee_principal_id = princ.principal_id
WHERE princ.name IN ('User_A', 'User_B', 'User_C', 'User_D', 'User_E')
ORDER BY princ.name, perm.class_desc, OBJECT_NAME(perm.major_id), COL_NAME(perm.major_id, perm.minor_id);

GO

PRINT '';
PRINT '===============================================================';
PRINT 'RESUMO POR USUÁRIO';
PRINT '===============================================================';
GO

-- User_A
PRINT '';
PRINT 'USER_A:';
SELECT  
    perm.permission_name AS 'Permissão',
    perm.state_desc AS 'Estado',
    OBJECT_NAME(perm.major_id) AS 'Tabela'
FROM sys.database_permissions AS perm
WHERE perm.grantee_principal_id = (SELECT principal_id FROM sys.database_principals WHERE name = 'User_A')
ORDER BY OBJECT_NAME(perm.major_id);

GO

-- User_B
PRINT '';
PRINT 'USER_B:';
SELECT  
    perm.permission_name AS 'Permissão',
    perm.state_desc AS 'Estado',
    OBJECT_NAME(perm.major_id) AS 'Tabela',
    COL_NAME(perm.major_id, perm.minor_id) AS 'Coluna'
FROM sys.database_permissions AS perm
WHERE perm.grantee_principal_id = (SELECT principal_id FROM sys.database_principals WHERE name = 'User_B')
ORDER BY OBJECT_NAME(perm.major_id), COL_NAME(perm.major_id, perm.minor_id);

GO

-- User_C
PRINT '';
PRINT 'USER_C:';
SELECT  
    perm.permission_name AS 'Permissão',
    perm.state_desc AS 'Estado',
    OBJECT_NAME(perm.major_id) AS 'Tabela',
    COL_NAME(perm.major_id, perm.minor_id) AS 'Coluna'
FROM sys.database_permissions AS perm
WHERE perm.grantee_principal_id = (SELECT principal_id FROM sys.database_principals WHERE name = 'User_C')
ORDER BY OBJECT_NAME(perm.major_id), COL_NAME(perm.major_id, perm.minor_id);

GO

-- User_D
PRINT '';
PRINT 'USER_D:';
SELECT  
    perm.permission_name AS 'Permissão',
    perm.state_desc AS 'Estado',
    OBJECT_NAME(perm.major_id) AS 'Tabela'
FROM sys.database_permissions AS perm
WHERE perm.grantee_principal_id = (SELECT principal_id FROM sys.database_principals WHERE name = 'User_D')
ORDER BY OBJECT_NAME(perm.major_id);

GO

-- User_E
PRINT '';
PRINT 'USER_E:';
SELECT  
    perm.permission_name AS 'Permissão',
    perm.state_desc AS 'Estado',
    OBJECT_NAME(perm.major_id) AS 'Tabela'
FROM sys.database_permissions AS perm
WHERE perm.grantee_principal_id = (SELECT principal_id FROM sys.database_principals WHERE name = 'User_E')
ORDER BY OBJECT_NAME(perm.major_id);

IF (SELECT COUNT(*) FROM sys.database_permissions AS perm
    WHERE perm.grantee_principal_id = (SELECT principal_id FROM sys.database_principals WHERE name = 'User_E')) = 0
BEGIN
    PRINT 'Nenhum privilégio concedido (privilégios revogados conforme atividade 05).'
END

GO

PRINT '';
PRINT '===============================================================';
PRINT 'FIM DO SCRIPT';
PRINT '===============================================================';
