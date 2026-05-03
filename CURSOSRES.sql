--EN BASE al uso de cursores generar todos los registros de la tabla doctors 
--asignar al doctor de nombre a todos los pacientes que se tiene
SET SERVEROUTPUT ON;
CREATE TYPE row_DATP AS OBJECT -- AQUI CREAMOS UN OBJETO DE FILA DE ASIGNACION
(-- COMO ESTRUCTURA 
PATIENT_ID NUMBER,
STAFF_ID NUMBER,
DATE_FROM DATE,
DATE_TO DATE
);

CREATE TYPE DATA_DATP AS TABLE OF ROW_DATP;
SELECT *
FROM DOCTORS doc
WHERE doc.STAFF_ID = 65;

SELECT *
FROM PATIENTS pa;

CREATE OR REPLACE FUNCTION generate_data_for_datp(
    id_doctor NUMBER
)
RETURN DATA_DATP IS

    filas DATA_DATP := DATA_DATP();

    CURSOR cursor_doctor IS 
        SELECT * 
        FROM DOCTORS 
        WHERE STAFF_ID = id_doctor;

    CURSOR cursor_patients IS 
        SELECT * 
        FROM PATIENTS;

BEGIN

    FOR fila_doctors IN cursor_doctor LOOP

        FOR fila_patients IN cursor_patients LOOP

            INSERT INTO DOCTORS_ASSIGNED_TO_PATIENTS
            (PATIENT_ID, STAFF_ID, DATE_FROM, DATE_TO)
            VALUES
            (fila_patients.PATIENT_ID, fila_doctors.STAFF_ID, SYSDATE, SYSDATE);

            filas.EXTEND;

            filas(filas.COUNT) := row_DATP(
                fila_patients.PATIENT_ID,
                fila_doctors.STAFF_ID,
                SYSDATE,
                SYSDATE
            );

        END LOOP;

    END LOOP;

    COMMIT;

    RETURN filas;

END;
/


SELECT * FROM DOCTORS;

SELECT * FROM PATIENTS;


SELECT * 
FROM TABLE(generate_data_for_datp(1));-- UNA FUNCION NO PERMITE USAR UN SELECT 

declare 
 all_data DATA_DATP;
begin
all_data := generate_data_for_datp(1);
end;

SELECT * FROM DOCTORS_ASSIGNED_TO_PATIENTS;


DECLARE
    CURSOR cursor_doctors IS SELECT * FROM DOCTORS;
BEGIN
    FOR fila_doctors IN cursor_doctors
        LOOP
            DBMS_OUTPUT.PUT_LINE(
                fila_doctors.DOCTOR_NAME || ' ' ||
                fila_doctors.DOCTOR_LASTNAME || ' ' ||
                fila_doctors.DOCTOR_AGE
            );
        end loop;
END;

DECLARE
    CURSOR cursor_doctors(data_age NUMBER) IS
        SELECT * FROM DOCTORS
        WHERE DOCTOR_AGE > data_age;
BEGIN
    FOR fila_doctors IN cursor_doctors(10) LOOP
        DBMS_OUTPUT.PUT_LINE(
            fila_doctors.DOCTOR_NAME || ' ' ||
            fila_doctors.DOCTOR_LASTNAME || ' ' ||
            fila_doctors.DOCTOR_AGE
        );
    END LOOP;
END;
/

