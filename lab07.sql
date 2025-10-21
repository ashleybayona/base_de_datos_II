-- PRIMERO REVISAMOS LA UBICACIÓN DONDE SE GUARDAN LOS ARCHIVOS
SELECT * FROM dba_data_files; --/opt/oracle/oradata/FREE/FREEPDB1/

-- CREAMOS LOS TABLESPACES
CREATE TABLESPACE LAB07
DATAFILE '/opt/oracle/oradata/FREE/FREEPDB1/lab07_data.dbf'
SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 200M;

CREATE TEMPORARY TABLESPACE LAB07_TEMP
TEMPFILE '/opt/oracle/oradata/FREE/FREEPDB1/lab07_temp.dbf'
SIZE 50M AUTOEXTEND ON NEXT 10M MAXSIZE 200M;

-- CREACIÓN DE TABLAS

-- para normalizar se crea una tabla ciudad ya que las demás tablas tienen ese atributo
CREATE TABLE CITY (
    CITY_ID     NUMBER(4) NOT NULL,
    CITY_NAME   VARCHAR2(50) NOT NULL,
    CONSTRAINT pk_city PRIMARY KEY (CITY_ID),
    CONSTRAINT uq_city_name UNIQUE (CITY_NAME)
);

-- proveedores
CREATE TABLE S (
    S# VARCHAR2(5) NOT NULL,
    SNAME VARCHAR2(50),
    STATUS NUMBER(3),
    CITY_ID NUMBER(4),
    CONSTRAINT pk_s PRIMARY KEY ("S#"),
    CONSTRAINT fk_s_city FOREIGN KEY (CITY_ID) REFERENCES CITY(CITY_ID)
);

-- partes
CREATE TABLE P (
    P# VARCHAR2(5) NOT NULL,
    PNAME VARCHAR2(50),
    COLOR VARCHAR2(20),
    WEIGHT NUMBER(5, 2),
    CITY_ID  NUMBER(4),
    CONSTRAINT pk_p PRIMARY KEY ("P#"),
    CONSTRAINT fk_p_city FOREIGN KEY (CITY_ID) REFERENCES CITY(CITY_ID)
);

-- proyectos
CREATE TABLE J (
    J# VARCHAR2(5) NOT NULL,
    JNAME VARCHAR2(50),
    CITY_ID  NUMBER(4),
    CONSTRAINT pk_j PRIMARY KEY ("J#"),
    CONSTRAINT fk_j_city FOREIGN KEY (CITY_ID) REFERENCES CITY(CITY_ID)
);

-- envíos
CREATE TABLE SP (
    S# VARCHAR2(5) NOT NULL,
    P# VARCHAR2(5) NOT NULL,
    QTY NUMBER(10),
    CONSTRAINT pk_sp PRIMARY KEY ("S#", "P#"),
    CONSTRAINT fk_sp_s FOREIGN KEY ("S#") REFERENCES S("S#"),
    CONSTRAINT fk_sp_p FOREIGN KEY ("P#") REFERENCES P("P#")
);

-- envíos a proyectos
CREATE TABLE SPJ (
    S# VARCHAR2(5) NOT NULL,
    P# VARCHAR2(5) NOT NULL,
    J# VARCHAR2(5) NOT NULL,
    QTY NUMBER(10),
    CONSTRAINT pk_spj PRIMARY KEY ("S#", "P#", "J#"),
    CONSTRAINT fk_spj_s FOREIGN KEY ("S#") REFERENCES S("S#"),
    CONSTRAINT fk_spj_p FOREIGN KEY ("P#") REFERENCES P("P#"),
    CONSTRAINT fk_spj_j FOREIGN KEY ("J#") REFERENCES J("J#")
);

-- INSERTAMOS DATOS DEL PDF EN LAS TABLAS
INSERT ALL
    INTO CITY (CITY_ID, CITY_NAME) VALUES (1, 'London')
    INTO CITY (CITY_ID, CITY_NAME) VALUES (2, 'Paris')
    INTO CITY (CITY_ID, CITY_NAME) VALUES (3, 'Athens')
    INTO CITY (CITY_ID, CITY_NAME) VALUES (4, 'Rome')
    INTO CITY (CITY_ID, CITY_NAME) VALUES (5, 'Oslo')
SELECT 1 FROM DUAL;

INSERT ALL
    INTO S ("S#", "SNAME", "STATUS", CITY_ID) VALUES ('S1', 'Smith', 20, 1) -- London
    INTO S ("S#", "SNAME", "STATUS", CITY_ID) VALUES ('S2', 'Jones', 10, 2) -- Paris
    INTO S ("S#", "SNAME", "STATUS", CITY_ID) VALUES ('S3', 'Blake', 30, 2) -- Paris
    INTO S ("S#", "SNAME", "STATUS", CITY_ID) VALUES ('S4', 'Clark', 20, 1) -- London
    INTO S ("S#", "SNAME", "STATUS", CITY_ID) VALUES ('S5', 'Adams', 30, 3) -- Athens
SELECT 1 FROM DUAL;

INSERT ALL
    INTO P ("P#", "PNAME", "COLOR", "WEIGHT", CITY_ID) VALUES ('P1', 'Nut', 'Red', 12, 1)    -- London
    INTO P ("P#", "PNAME", "COLOR", "WEIGHT", CITY_ID) VALUES ('P2', 'Bolt', 'Green', 17, 2) -- Paris
    INTO P ("P#", "PNAME", "COLOR", "WEIGHT", CITY_ID) VALUES ('P3', 'Screw', 'Blue', 17, 4) -- Rome
    INTO P ("P#", "PNAME", "COLOR", "WEIGHT", CITY_ID) VALUES ('P4', 'Screw', 'Red', 14, 1)  -- London
    INTO P ("P#", "PNAME", "COLOR", "WEIGHT", CITY_ID) VALUES ('P5', 'Cam', 'Blue', 12, 2)   -- Paris
    INTO P ("P#", "PNAME", "COLOR", "WEIGHT", CITY_ID) VALUES ('P6', 'Cog', 'Red', 19, 1)    -- London
SELECT 1 FROM DUAL;

INSERT ALL
    INTO J ("J#", "JNAME", CITY_ID) VALUES ('J1', 'Sorter', 2)  -- Paris
    INTO J ("J#", "JNAME", CITY_ID) VALUES ('J2', 'Display', 4) -- Rome
    INTO J ("J#", "JNAME", CITY_ID) VALUES ('J3', 'OCR', 3)     -- Athens
    INTO J ("J#", "JNAME", CITY_ID) VALUES ('J4', 'Console', 3) -- Athens
    INTO J ("J#", "JNAME", CITY_ID) VALUES ('J5', 'RAID', 1)    -- London
    INTO J ("J#", "JNAME", CITY_ID) VALUES ('J6', 'EDS', 5)     -- Oslo
    INTO J ("J#", "JNAME", CITY_ID) VALUES ('J7', 'Tape', 1)    -- London
SELECT 1 FROM DUAL;

INSERT ALL
    INTO SP ("S#", "P#", "QTY") VALUES ('S1', 'P1', 300)
    INTO SP ("S#", "P#", "QTY") VALUES ('S1', 'P2', 200)
    INTO SP ("S#", "P#", "QTY") VALUES ('S1', 'P3', 400)
    INTO SP ("S#", "P#", "QTY") VALUES ('S1', 'P4', 200)
    INTO SP ("S#", "P#", "QTY") VALUES ('S1', 'P5', 100)
    INTO SP ("S#", "P#", "QTY") VALUES ('S1', 'P6', 100)
    INTO SP ("S#", "P#", "QTY") VALUES ('S2', 'P1', 300)
    INTO SP ("S#", "P#", "QTY") VALUES ('S2', 'P2', 400)
    INTO SP ("S#", "P#", "QTY") VALUES ('S3', 'P2', 200)
    INTO SP ("S#", "P#", "QTY") VALUES ('S4', 'P2', 200)
    INTO SP ("S#", "P#", "QTY") VALUES ('S4', 'P4', 300)
    INTO SP ("S#", "P#", "QTY") VALUES ('S4', 'P5', 400)
SELECT 1 FROM DUAL;

INSERT ALL
    INTO SPJ ("S#", "P#", "J#", "QTY") VALUES ('S1', 'P1', 'J1', 200)
    INTO SPJ ("S#", "P#", "J#", "QTY") VALUES ('S1', 'P1', 'J4', 700)
    INTO SPJ ("S#", "P#", "J#", "QTY") VALUES ('S2', 'P3', 'J1', 400)
    INTO SPJ ("S#", "P#", "J#", "QTY") VALUES ('S2', 'P3', 'J2', 200)
    INTO SPJ ("S#", "P#", "J#", "QTY") VALUES ('S2', 'P3', 'J3', 200)
    INTO SPJ ("S#", "P#", "J#", "QTY") VALUES ('S2', 'P3', 'J4', 500)
    INTO SPJ ("S#", "P#", "J#", "QTY") VALUES ('S2', 'P3', 'J5', 600)
    INTO SPJ ("S#", "P#", "J#", "QTY") VALUES ('S2', 'P3', 'J6', 400)
    INTO SPJ ("S#", "P#", "J#", "QTY") VALUES ('S2', 'P3', 'J7', 800)
    INTO SPJ ("S#", "P#", "J#", "QTY") VALUES ('S2', 'P5', 'J2', 100)
    INTO SPJ ("S#", "P#", "J#", "QTY") VALUES ('S3', 'P3', 'J1', 200)
    INTO SPJ ("S#", "P#", "J#", "QTY") VALUES ('S3', 'P4', 'J2', 500)
    INTO SPJ ("S#", "P#", "J#", "QTY") VALUES ('S4', 'P6', 'J3', 300)
    INTO SPJ ("S#", "P#", "J#", "QTY") VALUES ('S4', 'P6', 'J7', 300)
    INTO SPJ ("S#", "P#", "J#", "QTY") VALUES ('S5', 'P2', 'J2', 200)
    INTO SPJ ("S#", "P#", "J#", "QTY") VALUES ('S5', 'P2', 'J4', 100)
    INTO SPJ ("S#", "P#", "J#", "QTY") VALUES ('S5', 'P5', 'J5', 500)
    INTO SPJ ("S#", "P#", "J#", "QTY") VALUES ('S5', 'P5', 'J7', 100)
    INTO SPJ ("S#", "P#", "J#", "QTY") VALUES ('S5', 'P6', 'J2', 200)
    INTO SPJ ("S#", "P#", "J#", "QTY") VALUES ('S5', 'P1', 'J4', 100)
    INTO SPJ ("S#", "P#", "J#", "QTY") VALUES ('S5', 'P3', 'J4', 200)
    INTO SPJ ("S#", "P#", "J#", "QTY") VALUES ('S5', 'P4', 'J4', 800)
    INTO SPJ ("S#", "P#", "J#", "QTY") VALUES ('S5', 'P5', 'J4', 400)
    INTO SPJ ("S#", "P#", "J#", "QTY") VALUES ('S5', 'P6', 'J4', 500)
SELECT 1 FROM DUAL;

COMMIT;

-- 1. OBTENER EL COLOR Y CIUDAD PARA LAS PARTES QUE NO SON DE PARIS, CON UN PESO MAYOR DE DIEZ
CREATE OR REPLACE PROCEDURE sp_get_parts_not_paris (
    p_result OUT SYS_REFCURSOR
) AS
BEGIN
    OPEN p_result FOR
        SELECT p.COLOR, c.CITY_NAME
        FROM P p
        JOIN CITY c ON p.CITY_ID = c.CITY_ID
        WHERE c.CITY_NAME != 'Paris' AND p.WEIGHT > 10;
END;
/

-- 2. PARA TODAS LAS PARTES, OBTENER EL NÚMERO DE PARTE Y EL PESO DE DICHAS PARTES EN GRAMOS
CREATE OR REPLACE PROCEDURE sp_get_parts_in_grams (
    p_result OUT SYS_REFCURSOR
) AS
BEGIN
    OPEN p_result FOR
        SELECT "P#", (WEIGHT * 453.592) AS WEIGHT_GRAMS
        FROM P;
END;
/

-- 3. OBTENER EL DETALLE COMPLETO DE TODOS LOS PROVEEDORES
CREATE OR REPLACE PROCEDURE sp_get_all_suppliers (
    p_result OUT SYS_REFCURSOR
) AS
BEGIN
    OPEN p_result FOR
        SELECT s."S#", s.SNAME, s.STATUS, c.CITY_NAME
        FROM S s
        JOIN CITY c ON s.CITY_ID = c.CITY_ID;
END;
/

-- 4. OBTENER TODAS LA SCOMBINACIONES DE PROVEEDORES Y PARTES PARA LOS PROVEEDORES Y PARTES CO-LOCALIZACOS
CREATE OR REPLACE PROCEDURE sp_get_colocated_s_p (
    p_result OUT SYS_REFCURSOR
) AS
BEGIN
    OPEN p_result FOR
        SELECT s.SNAME AS SUPPLIER, p.PNAME AS PART, c.CITY_NAME AS CITY
        FROM S s
        JOIN P p ON s.CITY_ID = p.CITY_ID
        JOIN CITY c ON s.CITY_ID = c.CITY_ID;
END;
/

-- 5. OBTENER LOS PARES DE NOMBRES DE CIUDADES DE TAL FORMA QUE EL PROVEEDOR LOCALIZADO EN LA PRIMERA CIUDAD
-- DEL PAR ABASTECE UNA PARTE ALMACENADA DE LA SEGUNDA CIUDAD DEL PAR
CREATE OR REPLACE PROCEDURE sp_get_shipping_city_pairs (
    p_result OUT SYS_REFCURSOR
) AS
BEGIN
    OPEN p_result FOR
        SELECT DISTINCT c_s.CITY_NAME AS SUPPLIER_CITY, c_p.CITY_NAME AS PART_CITY
        FROM SP sp
        JOIN S s   ON sp."S#" = s."S#"
        JOIN P p   ON sp."P#" = p."P#"
        JOIN CITY c_s ON s.CITY_ID = c_s.CITY_ID -- Ciudad del Proveedor
        JOIN CITY c_p ON p.CITY_ID = c_p.CITY_ID; -- Ciudad de la Parte
END;
/

-- 6. OBTENER TODOS LOS PARES DE NÚMERO DE PROVEEDOR TALES QUE LOS DOS PROVEEDORES DEL PAR ESTÉN CO-LOCALIZADOS
CREATE OR REPLACE PROCEDURE sp_get_colocated_suppliers (
    p_result OUT SYS_REFCURSOR
) AS
BEGIN
    OPEN p_result FOR
        SELECT s1."S#" AS SUPPLIER_1, s2."S#" AS SUPPLIER_2, c.CITY_NAME
        FROM S s1
        JOIN S s2   ON s1.CITY_ID = s2.CITY_ID AND s1."S#" < s2."S#"
        JOIN CITY c ON s1.CITY_ID = c.CITY_ID;
END;
/

-- 7. OBTENER EL NÚMERO TOTAL DE PROVEEDORES
CREATE OR REPLACE FUNCTION fn_get_total_suppliers
RETURN NUMBER
IS
    v_total NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_total
    FROM S;

    RETURN v_total;
END;
/

-- 8. OBTENER LA CANTIDAD MÍNIMA Y LA CANTIDAD MÁXIMA PARA LA PARTE P2
CREATE OR REPLACE PROCEDURE sp_get_qty_minmax_p2 (
    p_min_qty OUT NUMBER,
    p_max_qty OUT NUMBER
) AS
BEGIN
    SELECT MIN(QTY), MAX(QTY)
    INTO p_min_qty, p_max_qty
    FROM SP
    WHERE "P#" = 'P2';
END;
/

-- 9. PARA CADA PARTE ABASTECIDA, OBTENER EL NÚMERO DE PARTE Y EL TOTAL DESPACHADO
CREATE OR REPLACE PROCEDURE sp_get_part_qty_totals (
    p_result OUT SYS_REFCURSOR
) AS
BEGIN
    OPEN p_result FOR
        SELECT "P#", SUM(QTY) AS TOTAL_DESPACHADO
        FROM SP
        GROUP BY "P#";
END;
/

-- 10. OBTENER EL NÚMERO DE PARTE PARA TODAS LAS PARTES ABASTECIDAS POR MÁS DE UN PROVEEDOR
CREATE OR REPLACE PROCEDURE sp_get_parts_multi_supplier (
    p_result OUT SYS_REFCURSOR
) AS
BEGIN
    OPEN p_result FOR
        SELECT "P#"
        FROM SP
        GROUP BY "P#"
        HAVING COUNT(DISTINCT "S#") > 1;
END;
/

-- 11. OBTENER EL NOMBRE DE PROVEEDOR PARA TODOS LOS PROVEEDORES QUE ABASTECEN LA PARTE P2
CREATE OR REPLACE PROCEDURE sp_get_suppliers_for_p2 (
    p_result OUT SYS_REFCURSOR
) AS
BEGIN
    OPEN p_result FOR
        SELECT DISTINCT s.SNAME
        FROM S s
        JOIN SP sp ON s."S#" = sp."S#"
        WHERE sp."P#" = 'P2';
END;
/

-- 12. OBTENER EL NOMBRE DE PROVEEDOR DE QUIENES ABASTECEN POR LOS MENOS UNA PARTE
CREATE OR REPLACE PROCEDURE sp_get_suppliers_with_parts (
    p_result OUT SYS_REFCURSOR
) AS
BEGIN
    OPEN p_result FOR
        SELECT DISTINCT s.SNAME
        FROM S s
        JOIN SP sp ON s."S#" = sp."S#";
END;
/

-- 13. OBTENER EL NÚMERO DE PROEVEDOR PARA LOS PROVEEDORES CON ESTADO MENOS QUE EL MÁXIMO VALOR DE ESTADO
-- EN LA TABLA S
CREATE OR REPLACE PROCEDURE sp_get_suppliers_below_max (
    p_result OUT SYS_REFCURSOR
) AS
BEGIN
    OPEN p_result FOR
        SELECT "S#"
        FROM S
        WHERE STATUS < (SELECT MAX(STATUS) FROM S);
END;
/

-- 14. OBTENER EL NOMBRE DE PROVEEDOR PARA LOS PROVEEDORES QUE ABASTECEN LA PARTE P2 (APLICAR EXISTS
-- EN SU SOLUCIÓN)
CREATE OR REPLACE PROCEDURE sp_get_suppliers_for_p2_exists (
    p_result OUT SYS_REFCURSOR
) AS
BEGIN
    OPEN p_result FOR
        SELECT s.SNAME
        FROM S s
        WHERE EXISTS (
            SELECT 1
            FROM SP sp
            WHERE sp."S#" = s."S#" AND sp."P#" = 'P2'
        );
END;
/

-- 15. OBTENER EL NOMBRE DE PROVEEDOR PARA LOS PROVEEDORES QUE NO ABASTECEN LA PARTE P2
CREATE OR REPLACE PROCEDURE sp_get_suppliers_not_for_p2 (
    p_result OUT SYS_REFCURSOR
) AS
BEGIN
    OPEN p_result FOR
        SELECT s.SNAME
        FROM S s
        WHERE NOT EXISTS (
            SELECT 1
            FROM SP sp
            WHERE sp."S#" = s."S#" AND sp."P#" = 'P2'
        );
END;
/

-- 16. OBTENER EL NOMBRE DE PROVEEDOR PARA LOS PROVEEDORES QUE ABASTECEN TODAS LAS PARTES
CREATE OR REPLACE PROCEDURE sp_get_suppliers_all_parts (
    p_result OUT SYS_REFCURSOR
) AS
    v_total_parts NUMBER;
BEGIN
    -- Obtenemos el número total de partes únicas que existen
    SELECT COUNT(*) INTO v_total_parts FROM P;

    OPEN p_result FOR
        SELECT s.SNAME
        FROM SP sp
        JOIN S s ON sp."S#" = s."S#"
        GROUP BY s."S#", s.SNAME
        HAVING COUNT(DISTINCT sp."P#") = v_total_parts;
END;
/

-- 17. OBTENER EL NÚMERO DE PARTE PARA TODAS LAS PARTES QUE PESAN MÁS DE 16 LIBRAS O SON ABASTECIDAS
-- POR EL PROVEEDOR S2, O CUMPLEN CON AMBOS CRITERIOS
CREATE OR REPLACE PROCEDURE sp_get_parts_complex_filter (
    p_result OUT SYS_REFCURSOR
) AS
BEGIN
    OPEN p_result FOR
        -- Partes que pesan más de 16
        SELECT "P#"
        FROM P
        WHERE WEIGHT > 16

        UNION

        -- Partes abastecidas por S2
        SELECT "P#"
        FROM SP
        WHERE "S#" = 'S2';
END;
/