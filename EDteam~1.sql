CREATE TABLE permision_role(
   id SERIAL NOT NULL,
   permission_id INT NOT NULL,
   role_id INT NOT NULL,
   CONSTRAINT permission_role_id_pk PRIMARY KEY (id),
   CONSTRAINT permission_role_permission_id_role_id_uk
   UNIQUE(permission_id, role_id),
   CONSTRAINT permission_role_permission_id_fk
   FOREIGN KEY (permission_id) REFERENCES permissions (id)
   ON UPDATE RESTRICT ON DELETE RESTRICT,
   CONSTRAINT permission_role_role_id_fk
   FOREIGN KEY (role_id) REFERENCES roles (id)
   ON UPDATE RESTRICT ON DELETE RESTRICT   
);

CREATE TABLE combustibles(
id NUMBER GENERATED ALWAYS AS IDENTITY,
name VARCHAR(50) NOT NULL,
CONSTRAINT combustible_id_pk PRIMARY KEY(id),
CONSTRAINT combustible_name_uk UNIQUE(name)
);

COMMENT ON TABLE combustibles IS 'Combustible';

--ESTA TABLA NO ESTA EJECUTADA 
CREATE TABLE countries(
id NUMBER GENERATED ALWAYS AS IDENTITY,
name varchar(50) NOT NULL,
CONSTRAINT countries_id_pk PRIMARY KEY (id),
CONSTRAINT countries_name_uk UNIQUE (name)
);

COMMENT ON TABLE countries IS ''

COMMENT ON TABLE countries IS '';

CREATE TABLE cities(
    id NUMBER GENERATED ALWAYS AS IDENTITY,
    country_id INT NOT NULL,
    name VARCHAR2(100) NOT NULL,

    CONSTRAINT cities_id_pk PRIMARY KEY (id),

    CONSTRAINT cities_country_id_fk
        FOREIGN KEY (country_id)
        REFERENCES countries(id)
);


CREATE TABLE service_stations(
id NUMBER GENERATED ALWAYS AS IDENTITY 
name VARCHAR(100) NOT NULL,
city_id INT NOT NULL,
latitude NUMERIC(3,7) NOT NULL DEFAULT 0,
longitude DOUBLE NOT NULL DEFAULT 0,
CONSTRAINT service_stations_id_pk PRIMARY KEY (id),
CONSTRAINT service_stations_city_id_fk 
FOREIGN KEY(city_id) REFERENCES cities (id)
);


