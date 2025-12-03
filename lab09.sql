CREATE OR REPLACE PACKAGE PKG_EMPLOYEE_HR AS

    -- empleados con más rotación
    PROCEDURE SP_TOP_ROTATION_EMPLOYEES;

    -- contrataciones por mes
    FUNCTION FN_AVG_HIRINGS_BY_MONTH (
        p_total_months OUT NUMBER
    )
    RETURN SYS_REFCURSOR;

    -- empleados a nivel regional
    PROCEDURE SP_REGIONAL_EMPLOYEE_STATS;

    -- tiempo de servicio y vacaciones
    FUNCTION FN_CALCULATE_SERVICE_TIME (
        p_employee_id IN employees.employee_id%TYPE,
        p_vacation_days OUT NUMBER
    )
    RETURN NUMBER;

    -- horas laboradas en un mes y año
    FUNCTION FN_HOURS_WORKED_IN_MONTH (
        p_employee_id IN employees.employee_id%TYPE,
        p_month IN NUMBER,
        p_year IN NUMBER
    )
    RETURN NUMBER;

    -- horas faltadas en un mes y año
    FUNCTION FN_HOURS_MISSED_IN_MONTH (
        p_employee_id IN employees.employee_id%TYPE,
        p_month IN NUMBER,
        p_year IN NUMBER
    )
    RETURN NUMBER;

    -- sueldo calculado por horas laboradas y faltas
    PROCEDURE SP_SALARY_REPORT_BY_HOURS (
        p_month IN NUMBER,
        p_year IN NUMBER
    );

END PKG_EMPLOYEE_HR;
/

CREATE OR REPLACE PACKAGE BODY PKG_EMPLOYEE_HR AS

    /*
        3.1.1 4 EMPLEADOS CON MÁS ROTACIÓN
    */
    PROCEDURE SP_TOP_ROTATION_EMPLOYEES
    IS
        CURSOR c_top_rotation IS
            SELECT
                e.employee_id,
                e.last_name,
                e.first_name,
                e.job_id AS current_job_id,
                j.job_title AS current_job_title,
                COUNT(jh.employee_id) AS rotation_count
            FROM employees e
            JOIN jobs j ON e.job_id = j.job_id
            LEFT JOIN job_history jh ON e.employee_id = jh.employee_id
            GROUP BY e.employee_id, e.last_name, e.first_name, e.job_id, j.job_title
            ORDER BY rotation_count DESC
            FETCH FIRST 4 ROWS ONLY;
    BEGIN
        DBMS_OUTPUT.PUT_LINE(CHR(10) || '--- 🏆 TOP 4 EMPLEADOS CON MÁS ROTACIÓN DE PUESTO ---');
        DBMS_OUTPUT.PUT_LINE(RPAD('ID Empleado', 15) || RPAD('Apellido y Nombre', 30) || RPAD('Cód. Puesto', 15) || RPAD('Nombre Puesto', 35) || 'Cambios');
        DBMS_OUTPUT.PUT_LINE(RPAD('-', 15, '-') || RPAD('-', 30, '-') || RPAD('-', 15, '-') || RPAD('-', 35, '-') || RPAD('-', 7, '-'));

        FOR rec IN c_top_rotation LOOP
            DBMS_OUTPUT.PUT_LINE(
                RPAD(rec.employee_id, 15) ||
                RPAD(rec.last_name || ', ' || rec.first_name, 30) ||
                RPAD(rec.current_job_id, 15) ||
                RPAD(rec.current_job_title, 35) ||
                rec.rotation_count
            );
        END LOOP;

        IF c_top_rotation%NOTFOUND THEN
            DBMS_OUTPUT.PUT_LINE('No se encontraron empleados o datos en el historial de trabajo.');
        END IF;

    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Error en SP_TOP_ROTATION_EMPLOYEES: ' || SQLERRM);
            RAISE;
    END SP_TOP_ROTATION_EMPLOYEES;

    /*
        3.1.2 RESUMEN ESTADÍSTICO DE CONTRATACIONES
    */
    FUNCTION FN_AVG_HIRINGS_BY_MONTH (
        p_total_months OUT NUMBER
    )
    RETURN SYS_REFCURSOR
    IS
        v_ref_cursor SYS_REFCURSOR;
    BEGIN
        OPEN v_ref_cursor FOR
            WITH MonthlyHirings AS (
                -- contrataciones por mes y año
                SELECT
                    TO_CHAR(hire_date, 'MM') AS month_num,
                    TO_CHAR(hire_date, 'Month', 'NLS_DATE_LANGUAGE=Spanish') AS month_name,
                    TO_CHAR(hire_date, 'YYYY') AS year_val,
                    COUNT(employee_id) AS total_hirings
                FROM employees
                GROUP BY
                    TO_CHAR(hire_date, 'MM'),
                    TO_CHAR(hire_date, 'Month', 'NLS_DATE_LANGUAGE=Spanish'),
                    TO_CHAR(hire_date, 'YYYY')
            ),
            AvgMonthlyHirings AS (
                -- promedio de contrataciones por mes
                SELECT
                    month_num,
                    month_name,
                    AVG(total_hirings) AS avg_hirings
                FROM MonthlyHirings
                GROUP BY month_num, month_name
                ORDER BY TO_NUMBER(month_num)
            )
            SELECT
                month_name AS "Nombre del Mes",
                ROUND(avg_hirings, 2) AS "Promedio Contrataciones"
            FROM AvgMonthlyHirings;

        SELECT COUNT(DISTINCT TO_CHAR(hire_date, 'MM')) INTO p_total_months FROM employees;

        RETURN v_ref_cursor;
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Error en FN_AVG_HIRINGS_BY_MONTH: ' || SQLERRM);
            p_total_months := 0;
            RAISE;
    END FN_AVG_HIRINGS_BY_MONTH;

    /*
        3.1.3 GASTOS EN SALARIO Y ESTADÍSTICA DE EMPLEADOS A NIVEL REGIONAL
    */
    PROCEDURE SP_REGIONAL_EMPLOYEE_STATS
    IS
        CURSOR c_regional_stats IS
            SELECT
                r.region_name,
                SUM(e.salary) AS total_salary_expense,
                COUNT(e.employee_id) AS total_employees,
                MIN(e.hire_date) AS oldest_employee_hire_date
            FROM employees e
            JOIN departments d ON e.department_id = d.department_id
            JOIN locations l ON d.location_id = l.location_id
            JOIN countries c ON l.country_id = c.country_id
            JOIN regions r ON c.region_id = r.region_id
            GROUP BY r.region_name
            ORDER BY r.region_name;
    BEGIN
        DBMS_OUTPUT.PUT_LINE(CHR(10) || '--- 📊 GASTO Y ESTADÍSTICA DE EMPLEADOS POR REGIÓN ---');
        DBMS_OUTPUT.PUT_LINE(RPAD('Región', 25) || RPAD('Suma Salarios', 20) || RPAD('Cant. Empleados', 18) || 'Fecha Ingreso más Antiguo');
        DBMS_OUTPUT.PUT_LINE(RPAD('-', 25, '-') || RPAD('-', 20, '-') || RPAD('-', 18, '-') || RPAD('-', 28, '-'));

        FOR rec IN c_regional_stats LOOP
            DBMS_OUTPUT.PUT_LINE(
                RPAD(rec.region_name, 25) ||
                RPAD(TO_CHAR(rec.total_salary_expense, 'FM999G999D00'), 20) ||
                RPAD(rec.total_employees, 18) ||
                TO_CHAR(rec.oldest_employee_hire_date, 'DD-MON-YYYY')
            );
        END LOOP;

        IF c_regional_stats%NOTFOUND THEN
            DBMS_OUTPUT.PUT_LINE('No se encontraron datos de empleados a nivel regional.');
        END IF;

    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Error en SP_REGIONAL_EMPLOYEE_STATS: ' || SQLERRM);
            RAISE;
    END SP_REGIONAL_EMPLOYEE_STATS;

    /*
        3.1.4 TIEMPO DE SERVICIO
    */
    FUNCTION FN_CALCULATE_SERVICE_TIME (
        p_employee_id IN employees.employee_id%TYPE,
        p_vacation_days OUT NUMBER
    )
    RETURN NUMBER
    IS
        v_hire_date employees.hire_date%TYPE;
        v_service_years NUMBER;
        v_total_amount NUMBER := 0;
    BEGIN
        SELECT hire_date, salary INTO v_hire_date, v_total_amount
        FROM employees WHERE employee_id = p_employee_id;

        v_service_years := MONTHS_BETWEEN(SYSDATE, v_hire_date) / 12;

        p_vacation_days := TRUNC(v_service_years) * 30;

        RETURN ROUND(v_service_years, 2);
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20003, 'Empleado con ID ' || p_employee_id || ' no encontrado.');
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Error en FN_CALCULATE_SERVICE_TIME: ' || SQLERRM);
            p_vacation_days := 0;
            RAISE;
    END FN_CALCULATE_SERVICE_TIME;

    /*
        3.1.5 HORAS LABORADAS EN UN MES
    */
    FUNCTION FN_HOURS_WORKED_IN_MONTH (
        p_employee_id IN employees.employee_id%TYPE,
        p_month IN NUMBER,
        p_year IN NUMBER
    )
    RETURN NUMBER
    IS
        v_total_worked_hours NUMBER := 0;
    BEGIN
        SELECT
            SUM((a.hora_termino_real - a.hora_inicio_real) * 24)
        INTO v_total_worked_hours
        FROM asistencia_empleado a
        WHERE a.codigo_empleado = p_employee_id
          AND EXTRACT(MONTH FROM a.fecha_real) = p_month
          AND EXTRACT(YEAR FROM a.fecha_real) = p_year;

        RETURN NVL(v_total_worked_hours, 0);
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN 0;
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Error en FN_HOURS_WORKED_IN_MONTH: ' || SQLERRM);
            RAISE;
    END FN_HOURS_WORKED_IN_MONTH;

    /*
        3.1.6 HORAS FALTADAS EN UN MES
    */
    FUNCTION FN_HOURS_MISSED_IN_MONTH (
        p_employee_id IN employees.employee_id%TYPE,
        p_month IN NUMBER,
        p_year IN NUMBER
    )
    RETURN NUMBER
    IS
        v_total_scheduled_hours NUMBER := 0;
        v_total_worked_hours NUMBER;
    BEGIN
        SELECT
            SUM((h.hora_termino - h.hora_inicio) * 24) * COUNT(DISTINCT a.fecha_real)
        INTO v_total_scheduled_hours
        FROM horario h
        JOIN empleado_horario eh ON h.dia_semana = eh.dia_semana AND h.turno = eh.turno
        LEFT JOIN asistencia_empleado a ON eh.codigo_empleado = a.codigo_empleado
                                       AND eh.dia_semana = a.dia_semana
                                       AND EXTRACT(MONTH FROM a.fecha_real) = p_month
                                       AND EXTRACT(YEAR FROM a.fecha_real) = p_year
        WHERE eh.codigo_empleado = p_employee_id
          AND EXTRACT(MONTH FROM a.fecha_real) = p_month
          AND EXTRACT(YEAR FROM a.fecha_real) = p_year;

        v_total_worked_hours := FN_HOURS_WORKED_IN_MONTH(p_employee_id, p_month, p_year);

        RETURN NVL(v_total_scheduled_hours, 0) - v_total_worked_hours;
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Error en FN_HOURS_MISSED_IN_MONTH: ' || SQLERRM);
            RAISE;
    END FN_HOURS_MISSED_IN_MONTH;

    /*
        3.1.7 SUELDO POR HORAS
    */
    PROCEDURE SP_SALARY_REPORT_BY_HOURS (
        p_month IN NUMBER,
        p_year IN NUMBER
    )
    IS
        v_employees_cursor SYS_REFCURSOR;
        v_employee_id employees.employee_id%TYPE;
        v_first_name employees.first_name%TYPE;
        v_last_name employees.last_name%TYPE;
        v_base_salary employees.salary%TYPE;

        v_hours_worked NUMBER;
        v_hours_missed NUMBER;
        v_hourly_rate NUMBER;
        v_proportional_salary NUMBER;

        v_avg_work_days_month CONSTANT NUMBER := 20;
        v_hours_per_day CONSTANT NUMBER := 8;
        v_monthly_work_hours CONSTANT NUMBER := v_avg_work_days_month * v_hours_per_day;

    BEGIN
        OPEN v_employees_cursor FOR
            SELECT employee_id, first_name, last_name, salary
            FROM employees;

        DBMS_OUTPUT.PUT_LINE(CHR(10) || '--- 💸 REPORTE DE SUELDO POR HORAS (' || p_month || '/' || p_year || ') ---');
        DBMS_OUTPUT.PUT_LINE(RPAD('ID Empleado', 12) || RPAD('Nombre', 20) || RPAD('Apellido', 25) || RPAD('Salario Base', 15) || 'Salario Calculado');
        DBMS_OUTPUT.PUT_LINE(RPAD('-', 12, '-') || RPAD('-', 20, '-') || RPAD('-', 25, '-') || RPAD('-', 15, '-') || RPAD('-', 20, '-'));

        LOOP
            FETCH v_employees_cursor INTO v_employee_id, v_first_name, v_last_name, v_base_salary;
            EXIT WHEN v_employees_cursor%NOTFOUND;

            v_hours_worked := PKG_EMPLOYEE_HR.FN_HOURS_WORKED_IN_MONTH(v_employee_id, p_month, p_year);

            IF v_base_salary IS NULL OR v_monthly_work_hours = 0 THEN
                v_hourly_rate := 0;
            ELSE
                v_hourly_rate := v_base_salary / v_monthly_work_hours;
            END IF;

            v_proportional_salary := v_hours_worked * v_hourly_rate;

            DBMS_OUTPUT.PUT_LINE(
                RPAD(v_employee_id, 12) ||
                RPAD(v_first_name, 20) ||
                RPAD(v_last_name, 25) ||
                RPAD(TO_CHAR(v_base_salary, 'FM999G999D00'), 15) ||
                TO_CHAR(v_proportional_salary, 'FM999G999D00')
            );

        END LOOP;

        CLOSE v_employees_cursor;
    EXCEPTION
        WHEN OTHERS THEN
            IF v_employees_cursor%ISOPEN THEN
                CLOSE v_employees_cursor;
            END IF;
            DBMS_OUTPUT.PUT_LINE('Error en SP_SALARY_REPORT_BY_HOURS: ' || SQLERRM);
            RAISE;
    END SP_SALARY_REPORT_BY_HOURS;

    /*
        3.1.1 HORAS TOTALES DE CAPACITACION
    */
    FUNCTION FN_TOTAL_TRAINING_HOURS (
        p_employee_id IN employees.employee_id%TYPE
    )
    RETURN NUMBER
    IS
        v_total_hours NUMBER := 0;
    BEGIN
        SELECT
            SUM(c.horas_capacitacion)
        INTO v_total_hours
        FROM capacitacion c
        JOIN empleadocapacitacion ec ON c.codigo_capacitacion = ec.codigo_capacitacion
        WHERE ec.codigo_empleado = p_employee_id;

        RETURN NVL(v_total_hours, 0);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Error en FN_TOTAL_TRAINING_HOURS: ' || SQLERRM);
            RAISE;
    END FN_TOTAL_TRAINING_HOURS;

    /*
        3.1.2 LISTA CAPACITACIONES Y EMPLEADOS
    */
    PROCEDURE SP_TRAINING_REPORT_BY_HOURS
    IS
        CURSOR c_training_report IS
            SELECT
                c.nombre_capacitacion,
                e.first_name,
                e.last_name,
                c.horas_capacitacion,
                PKG_EMPLOYEE_HR.FN_TOTAL_TRAINING_HOURS(e.employee_id) AS total_employee_hours
            FROM capacitacion c
            JOIN empleadocapacitacion ec ON c.codigo_capacitacion = ec.codigo_capacitacion
            JOIN employees e ON ec.codigo_empleado = e.employee_id
            ORDER BY total_employee_hours DESC, c.nombre_capacitacion, e.last_name;
    BEGIN
        DBMS_OUTPUT.PUT_LINE(CHR(10) || '--- 🎓 REPORTE DE CAPACITACIONES POR HORAS DE EMPLEADO ---');
        DBMS_OUTPUT.PUT_LINE(RPAD('Capacitación', 35) || RPAD('Empleado', 30) || 'Total Horas');
        DBMS_OUTPUT.PUT_LINE(RPAD('-', 35, '-') || RPAD('-', 30, '-') || RPAD('-', 12, '-'));

        FOR rec IN c_training_report LOOP
            DBMS_OUTPUT.PUT_LINE(
                RPAD(rec.nombre_capacitacion, 35) ||
                RPAD(rec.last_name || ', ' || rec.first_name, 30) ||
                rec.total_employee_hours
            );
        END LOOP;

        IF c_training_report%NOTFOUND THEN
            DBMS_OUTPUT.PUT_LINE('No se encontraron datos de capacitaciones o empleados capacitados.');
        END IF;

    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Error en SP_TRAINING_REPORT_BY_HOURS: ' || SQLERRM);
            RAISE;
    END SP_TRAINING_REPORT_BY_HOURS;

END PKG_EMPLOYEE_HR;
/

/* 3.2 */
CREATE OR REPLACE TRIGGER TRG_VERIFY_ASISTENCIA
BEFORE INSERT ON Asistencia_Empleado
FOR EACH ROW
DECLARE
    v_scheduled_start_time Horario.hora_inicio%TYPE;
    v_scheduled_end_time Horario.hora_termino%TYPE;
    v_scheduled_day Horario.dia_semana%TYPE;
    v_scheduled_turno Horario.turno%TYPE;
    v_current_day_name VARCHAR2(9);
BEGIN
    v_current_day_name := TO_CHAR(:NEW.fecha_real, 'Day', 'NLS_DATE_LANGUAGE=Spanish');
    v_current_day_name := TRIM(v_current_day_name); -- Eliminar espacios

    BEGIN
        SELECT h.hora_inicio, h.hora_termino, h.dia_semana, h.turno
        INTO v_scheduled_start_time, v_scheduled_end_time, v_scheduled_day, v_scheduled_turno
        FROM Horario h
        JOIN Empleado_Horario eh ON h.dia_semana = eh.dia_semana AND h.turno = eh.turno
        WHERE eh.codigo_empleado = :NEW.codigo_empleado
          AND eh.dia_semana = v_current_day_name;

        :NEW.dia_semana := v_scheduled_day;

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20005, 'El empleado no tiene horario planificado para el día ' || v_current_day_name);
    END;

    IF TO_CHAR(:NEW.hora_inicio_real, 'HH24:MI') != TO_CHAR(v_scheduled_start_time, 'HH24:MI') THEN
        NULL;
    END IF;

    IF TO_CHAR(:NEW.hora_termino_real, 'HH24:MI') != TO_CHAR(v_scheduled_end_time, 'HH24:MI') THEN
        NULL;
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error en TRG_VERIFY_ASISTENCIA: ' || SQLERRM);
        RAISE;
END;
/

/* 3.3 */
CREATE OR REPLACE TRIGGER TRG_SALARY_RANGE_CHECK
BEFORE INSERT OR UPDATE OF salary, job_id ON Employees
FOR EACH ROW
DECLARE
    v_min_salary Jobs.min_salary%TYPE;
    v_max_salary Jobs.max_salary%TYPE;
BEGIN
    SELECT min_salary, max_salary
    INTO v_min_salary, v_max_salary
    FROM Jobs
    WHERE job_id = :NEW.job_id;

    IF :NEW.salary < v_min_salary OR :NEW.salary > v_max_salary THEN
        RAISE_APPLICATION_ERROR(-20006,
            'El salario (' || :NEW.salary ||
            ') para el puesto ' || :NEW.job_id ||
            ' está fuera del rango permitido (' || v_min_salary || ' - ' || v_max_salary || ').'
        );
    END IF;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20007, 'Job ID ' || :NEW.job_id || ' no encontrado en la tabla Jobs.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error en TRG_SALARY_RANGE_CHECK: ' || SQLERRM);
        RAISE;
END;
/

/* 3.4 */
CREATE OR REPLACE TRIGGER TRG_RESTRICT_EARLY_LATE_ENTRY
BEFORE INSERT ON Asistencia_Empleado
FOR EACH ROW
DECLARE
    v_scheduled_start_time Horario.hora_inicio%TYPE;
    v_current_day_name VARCHAR2(9);
    v_planned_entry_time DATE;
    v_earliest_entry_time DATE;
    v_latest_entry_time DATE;
BEGIN
    v_current_day_name := TO_CHAR(:NEW.fecha_real, 'Day', 'NLS_DATE_LANGUAGE=Spanish');
    v_current_day_name := TRIM(v_current_day_name);

    BEGIN
        SELECT h.hora_inicio
        INTO v_scheduled_start_time
        FROM Horario h
        JOIN Empleado_Horario eh ON h.dia_semana = eh.dia_semana AND h.turno = eh.turno
        WHERE eh.codigo_empleado = :NEW.codigo_empleado
          AND eh.dia_semana = v_current_day_name;

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN;
    END;

    v_planned_entry_time := TO_DATE(
        TO_CHAR(:NEW.fecha_real, 'DD-MON-YYYY') || ' ' || TO_CHAR(v_scheduled_start_time, 'HH24:MI:SS'),
        'DD-MON-YYYY HH24:MI:SS'
    );

    v_earliest_entry_time := v_planned_entry_time - (30 / (24 * 60));
    v_latest_entry_time := v_planned_entry_time + (30 / (24 * 60));

    IF :NEW.hora_inicio_real < v_earliest_entry_time OR :NEW.hora_inicio_real > v_latest_entry_time THEN

        RAISE_APPLICATION_ERROR(-20008, 'Registro de ingreso fuera de la ventana permitida. Se considera inasistencia.');

    END IF;

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error en TRG_RESTRICT_EARLY_LATE_ENTRY: ' || SQLERRM);
        RAISE;
END;
/