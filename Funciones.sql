-- Crear una funcion que me permita saber el año actual
--¿que hace to_char?  sirve para convertir los datos a texto ahora la fecha seera un varchar2 yyyy es el formato en como queremos que aparezca 
SELECT SYSDATE
FROM DUAL;
select to_char(sysdate, 'YYYY') from dual;

-- Solucion
CREATE FUNCTION get_current_year--esta parte es el nombre de la función
    RETURN DATE IS -- especificamos que tipo de datos vamos a retornar si date int booleano
        current_year DATE; --creamos la variable de tipo date 
    BEGIN--aqui empieza la logica del codigo 
        SELECT SYSDATE INTO current_year-- en la variable current_year introducimos la funcion sysdate
        FROM DUAL;

        return current_year;
    END;
/

SELECT get_current_year FROM DUAL;


-- Crear una funcion que me permita generar un reporte(nombres, apellidos y edad) de los doctores registrados.
-- El nombre y apellido debe ser concatenados en una sola columna. Siento que esto es más una función para unir dos palabras a concatenar 
SELECT CONCAT('William', CONCAT(' ', 'Barra')) FROM DUAL;

-- SOLUCION
CREATE OR REPLACE FUNCTION concat_name_and_lastname(--creamos el nombre de la funcion 
    par1 IN VARCHAR, par2 IN VARCHAR -- ponemos que va recibir parametros no va retornar 
)
    RETURN CLOB IS
        response CLOB := '';
    BEGIN
        SELECT CONCAT(par1, CONCAT(' ', par2)) INTO response--aqui ponemos como va a funcionar la variable va a recibir dos texto y los va a unir 
        FROM DUAL;
        RETURN response;
    END;

SELECT concat_name_and_lastname(doc.DOCTOR_NAME, doc.DOCTOR_LASTNAME) AS FULL_NAME
FROM DOCTORS doc;



-- Vemos cual es el formato de fecha
SELECT
  value
FROM
  V$NLS_PARAMETERS
WHERE
  parameter = 'NLS_DATE_FORMAT';

-- fmDD-MM-RR

ALTER SESSION SET NLS_DATE_FORMAT = 'YYYY-MM-DD';
ALTER SESSION SET NLS_DATE_FORMAT = 'fmDD-MM-RR';

SELECT TO_CHAR(TO_DATE('2000-06-10'), 'Day' )
FROM DUAL;

CREATE FUNCTION format_table_patients(fecha varchar)--ponemos el nombre de la funcion ponemos el parametros que va recibir tipo varchar
    RETURN CLOB IS--va a regresar una cadena de caracteres
        response CLOB := '';
        fec_nac DATE;
    BEGIN
        fec_nac := TO_DATE(fecha);--para que la funcion to_char funcion en el parametro debemos hacer que se convierta en fecha 
        -- para poder convertirlo en un dia de la semana 
        SELECT TO_CHAR(fec_nac, 'Day' ) INTO response
        FROM DUAL;
        RETURN response;
    END;
    
  --para probar la funcion de que días es 
  SELECT format_table_patients('2026-12-04')
FROM DUAL;
    

CREATE OR REPLACE FUNCTION get_gender(gender varchar)--aqui ponemos el parametro para poder trabajar 
    return clob is
        response clob := ''; -- la cadena de caracteres
    begin
        case gender-- ponemos una condición depediendo de la letra la varieable guardara el valor y lo va a impirmir 
            when 'f' THEN response := 'femenino';
            when 'm' THEN response := 'masculino';
        end case;
        return response;
    end;

SELECT pat.PATIENT_NAME,
       pat.PATIENT_LASTNAME,
       pat.PATIENT_DATE_OF_BIRTH,
       get_gender(pat.PATIENT_GENDER) AS GENDER,
       format_table_patients(pat.PATIENT_DATE_OF_BIRTH) AS DAY
FROM PATIENTS pat;



-- Clase final modulo 2
CREATE TYPE type_row_doctors AS OBJECT
(
  name VARCHAR(15),
  lastname VARCHAR(15),
  age INTEGER
);

CREATE TYPE type_table_doctors AS TABLE OF type_row_doctors;

CREATE FUNCTION get_report_doctors
  RETURN type_table_doctors AS
  BEGIN
    return type_table_doctors(
      type_row_doctors('William', 'Barra', 32),
      type_row_doctors('Micaela', 'mar', 24)
    );
  END;

SELECT get_report_doctors FROM DUAL; 
SELECT * FROM get_report_doctors;
SELECT * FROM TABLE (get_report_doctors);
SELECT info.name, info.lastname
FROM TABLE (get_report_doctors) info; 

CREATE OR REPLACE FUNCTION get_report_doctors_v2
  RETURN type_table_doctors IS
    data_table type_table_doctors := type_table_doctors();
  BEGIN
   data_table.extend;
   data_table(data_table.COUNT) := type_row_doctors('William', 'Barra', 32);

   data_table.extend;
   data_table(data_table.COUNT) := type_row_doctors('Micaela', 'mar', 24);

   RETURN data_table;
  END;

SELECT v2.*
FROM TABLE (get_report_doctors_v2) v2;

SELECT info.name, info.lastname, info.age
FROM TABLE (get_report_doctors_v2) info
WHERE info.age = 32;