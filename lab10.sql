SET SERVEROUTPUT ON;

DECLARE
    v_rows_updated_90 NUMBER;
    v_rows_updated_60 NUMBER;
BEGIN
    -- 1. Aumentar en un 10% el salario de los empleados del departamento 90
    UPDATE employees
    SET salary = salary * 1.10
    WHERE department_id = 90;
    v_rows_updated_90 := SQL%ROWCOUNT;
    DBMS_OUTPUT.PUT_LINE('Empleados del Depto 90 actualizados: ' || v_rows_updated_90);

    -- 2. Guardar un SAVEPOINT llamado punto1
    SAVEPOINT punto1;
    DBMS_OUTPUT.PUT_LINE('SAVEPOINT "punto1" establecido.');

    -- 3. Aumentar en un 5% el salario de los empleados del departamento 60
    UPDATE employees
    SET salary = salary * 1.05
    WHERE department_id = 60;
    v_rows_updated_60 := SQL%ROWCOUNT;
    DBMS_OUTPUT.PUT_LINE('Empleados del Depto 60 actualizados: ' || v_rows_updated_60);

    -- 4. Realizar un ROLLBACK al SAVEPOINT punto1
    ROLLBACK TO punto1;
    DBMS_OUTPUT.PUT_LINE('ROLLBACK PARCIAL realizado a "punto1".');

    -- 5. COMMIT
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('COMMIT ejecutado. Transacción finalizada.');

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/

/*
    a. Departamento 90.
    b. Deshizo todas las operaciones de DML (INSERT, UPDATE, DELETE) realizadas después de establecer punto1.
       Revirtió el aumento de salario del Departamento 60 (5%).
    c. Se desharía toda la transacción desde el último COMMIT o inicio de sesión, lo que revierte los aumentos de salario.
*/

-- Sesión 1: Bloquear la fila del empleado 103
UPDATE employees
SET salary = salary + 500
WHERE employee_id = 103;

-- COMMIT ni ROLLBACK aún

-- Sesión 2: Intentar modificar la misma fila
UPDATE employees
SET last_name = 'Bloqueado'
WHERE employee_id = 103;

-- Esta sesión se queda PENDIENTE/BLOQUEADA ya que espera que la Sesión 1 termine su transacción

-- Sesión 1: Liberar el bloqueo
ROLLBACK;

/*
    a. La Sesión 1 ejecutó un UPDATE, adquirió un bloqueo de fila exclusivo sobre la fila del employee_id = 103.
    Este bloqueo impide que cualquier otra transacción (Sesión 2) modifique la misma fila hasta que la Sesión 1 ejecute COMMIT o ROLLBACK
    b. commit y rollback.
    c. V\$LOCK (muestra todos los bloqueos)
    V\$SESSION (muestra el estado de las sesiones, incluyendo las que están WAITING por un bloqueo)
    DBA\_BLOCKERS y DBA\_WAITERS o las columnas BLOCKING\_SESSION y EVENT en V\$SESSION (para identificar a la sesión que está causando el bloqueo)
*/

SET SERVEROUTPUT ON;

DECLARE
    v_employee_id CONSTANT employees.employee_id%TYPE := 104;
    v_new_department_id CONSTANT departments.department_id%TYPE := 110;
    v_old_department_id employees.department_id%TYPE;
    v_old_job_id employees.job_id%TYPE;
    v_hire_date employees.hire_date%TYPE;
BEGIN
    SELECT department_id, job_id, hire_date
    INTO v_old_department_id, v_old_job_id, v_hire_date
    FROM employees
    WHERE employee_id = v_employee_id;

    -- Paso A: Actualizar el registro anterior en JOB_HISTORY
    UPDATE job_history
    SET end_date = SYSDATE - 1
    WHERE employee_id = v_employee_id
      AND end_date IS NULL;

    -- Paso B: Actualizar el department_id del empleado 104 al departamento 110
    UPDATE employees
    SET department_id = v_new_department_id,
        job_id = v_old_job_id
    WHERE employee_id = v_employee_id;

    -- Paso C: Insertar el nuevo registro en JOB_HISTORY
    INSERT INTO job_history (employee_id, start_date, end_date, job_id, department_id)
    VALUES (v_employee_id, SYSDATE, NULL, v_old_job_id, v_new_department_id);

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Transacción exitosa: Empleado ' || v_employee_id || ' transferido al departamento ' || v_new_department_id);

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('ERROR en la transferencia del empleado ' || v_employee_id || ': ' || SQLERRM);
END;
/

/*
    a. Para garantizar la consistencia de la base de datos. Si se actualiza el departamento en Employees pero falla la inserción en Job_History,
    la base de datos queda en un estado inconsistente (el empleado está en el nuevo dpto., pero no hay registro de la transferencia).
    La atomicidad asegura que ambas operaciones se completen juntas (COMMIT) o ninguna (ROLLBACK).
    b. EXCEPTION se activa. Se ejecuta el ROLLBACK, que deshace todas las operaciones DML (UPDATE e INSERT) realizadas desde el inicio de la transacción,
    volviendo a un estado consistente anterior
    c. El EMPLOYEE_ID en JOB_HISTORY es una FK que referencia al EMPLOYEE_ID en EMPLOYEES.
    JOB_ID y DEPARTMENT_ID en JOB_HISTORY también son FKs que referencian a JOBS y DEPARTMENTS.
*/

SET SERVEROUTPUT ON;

DECLARE
    v_rows_updated_100 NUMBER;
    v_rows_updated_80 NUMBER;
    v_rows_deleted_50 NUMBER;
BEGIN
    -- 1. Aumentar salario en 8% para empleados del departamento 100
    UPDATE employees
    SET salary = salary * 1.08
    WHERE department_id = 100;
    v_rows_updated_100 := SQL%ROWCOUNT;
    DBMS_OUTPUT.PUT_LINE('Empleados del Depto 100 (8%) actualizados: ' || v_rows_updated_100);

    -- → SAVEPOINT A.
    SAVEPOINT A;
    DBMS_OUTPUT.PUT_LINE('SAVEPOINT "A" establecido.');

    -- 2. Aumentar salario en 5% para empleados del departamento 80
    UPDATE employees
    SET salary = salary * 1.05
    WHERE department_id = 80;
    v_rows_updated_80 := SQL%ROWCOUNT;
    DBMS_OUTPUT.PUT_LINE('Empleados del Depto 80 (5%) actualizados: ' || v_rows_updated_80);

    -- → SAVEPOINT B.
    SAVEPOINT B;
    DBMS_OUTPUT.PUT_LINE('SAVEPOINT "B" establecido.');

    -- 3. Eliminar los empleados del departamento 50
    DELETE FROM employees
    WHERE department_id = 50;
    v_rows_deleted_50 := SQL%ROWCOUNT;
    DBMS_OUTPUT.PUT_LINE('Empleados del Depto 50 eliminados: ' || v_rows_deleted_50);

    -- 4. Revierte los cambios hasta el SAVEPOINT B
    ROLLBACK TO B;
    DBMS_OUTPUT.PUT_LINE('ROLLBACK PARCIAL realizado a "B".');

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('COMMIT ejecutado. Transacción finalizada.');

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/

/*
    a. El aumento del 8% al salario de los empleados del Departamento 100
    El aumento del 5% al salario de los empleados del Departamento 80
    b. Son restauradas
    c. Antes del COMMIT: Desde la misma sesión donde se ejecuta el bloque, se puede usar un comando SELECT * FROM employees WHERE... para ver los cambios
    Desde otra sesión, los cambios no son visibles
    Después del COMMIT: Los cambios realizados por el bloque (Dpto. 100 y Dpto. 80) son visibles para todas las sesiones de la base de datos
*/