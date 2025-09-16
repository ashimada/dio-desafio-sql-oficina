-- Criação do database, tabelas, atributos e relacionamento:

create database if not exists diooficina;
use diooficina;


CREATE TABLE clients (
  idclient int UNSIGNED NOT NULL AUTO_INCREMENT,
  name varchar(50) NOT NULL,
  email varchar(50) NOT NULL,
  phone varchar(16) NOT NULL,
  cpf char(11) NOT NULL,
  birthdate date NOT NULL,
  address varchar(100) NOT NULL,
  city varchar(50) NOT NULL,
  state char(2) NOT NULL,
  zipcode char(10) NOT NULL,
  newsletter tinyint(1) DEFAULT '0',
  PRIMARY KEY (idclient),
  CONSTRAINT unique_cpf_client UNIQUE (cpf)
);

CREATE TABLE cars (
  idcar int UNSIGNED NOT NULL AUTO_INCREMENT,
  brand varchar(40) NOT NULL,
  model varchar(40) NOT NULL,
  plate varchar(7) NOT NULL,
  idclient int UNSIGNED NOT NULL,
  PRIMARY KEY (idcar),
  CONSTRAINT plate UNIQUE (plate),
  CONSTRAINT fk_cars_idclient FOREIGN KEY (idclient) REFERENCES clients (idclient)
);

CREATE TABLE mechanics (
  idmechanic int UNSIGNED NOT NULL AUTO_INCREMENT,
  name varchar(50) NOT NULL,
  phone varchar(15) NOT NULL,
  PRIMARY KEY (idmechanic)
) ;

CREATE TABLE parts (
  idpart int UNSIGNED NOT NULL AUTO_INCREMENT,
  part varchar(50) NOT NULL,
  description text NOT NULL,
  value decimal(15,2) NOT NULL,
  PRIMARY KEY (idpart),
  CONSTRAINT unique_parts_part UNIQUE (part)
);

CREATE TABLE services (
  idservice int UNSIGNED NOT NULL AUTO_INCREMENT,
  service varchar(50) NOT NULL,
  description text NOT NULL,
  PRIMARY KEY (idservice),
  CONSTRAINT unique_services_service UNIQUE  (service)
) ;

CREATE TABLE service_orders (
  idserviceorder int UNSIGNED NOT NULL AUTO_INCREMENT,
  start_date date NOT NULL,
  end_date date,
  status enum('Aberto','Em execução','Concluído','Cancelado','Aguardando peça') NOT NULL,
  budget decimal(15,2) NOT NULL,
  final_value decimal(15,2) NOT NULL,
  idclient int UNSIGNED NOT NULL,
  PRIMARY KEY (idserviceorder),
  CONSTRAINT fk_service_order_idclient FOREIGN KEY (idclient) REFERENCES clients (idclient)
);

CREATE TABLE service_orders_parts (
  idserviceorder int UNSIGNED NOT NULL,
  idpart int UNSIGNED NOT NULL,
  quantity int NOT NULL,
  value decimal(15,2) NOT NULL,
  CONSTRAINT fk_service_order_parts_idpart FOREIGN KEY (idpart) REFERENCES parts (idpart),
  CONSTRAINT fk_service_order_parts_idserviceorder FOREIGN KEY (idserviceorder) REFERENCES service_orders (idserviceorder)
);

CREATE TABLE service_orders_services (
  idserviceorder int UNSIGNED NOT NULL,
  idservice int UNSIGNED NOT NULL,
  value decimal(15,2) NOT NULL,
  idmechanic int UNSIGNED NOT NULL,
  CONSTRAINT fk_service_order_services_idmechanic FOREIGN KEY (idmechanic) REFERENCES mechanics (idmechanic),
  CONSTRAINT fk_service_order_services_idservice FOREIGN KEY (idservice) REFERENCES services (idservice),
  CONSTRAINT fk_service_order_services_idserviceorder FOREIGN KEY (idserviceorder) REFERENCES service_orders (idserviceorder)
);



-- Persistência dos dados:

-- idclient, name, email, phone, cpf, birthdate, address, city, state, zipcode, newsletter, 
insert into clients values 
  (default, 'João Santos', 'jsantos@gmail.com', '(61) 23456-7891', '00101012098', '2000-01-14', 'Rua A, 123', 'Brasilia', 'RJ', '70000-001', false),
  (default, 'José Silva', 'jsilva@hotmail.com', '(11) 99999-8899', '25051488056', '1990-02-15', 'Av faria lima, 100', 'São Paulo', 'SP', '12345-100', true),
  (default, 'Maria do Bairro', 'maria@uol.com.br', '(41) 4444-5566', '34511653097', '1999-03-20', 'Rua Campos Sales, 111', 'Curitiba', 'PR', '81000-110', true)
;
    
-- idcar, brand, model, plate, idclient, 
insert into cars values 
  (default, 'VW', 'GOL', 'ABC1234', '1'),
  (default, 'Fiat', 'Strada', 'BRA2K20', '2'),
  (default, 'Ford', 'Ka', 'ABC2112', '3')
;


-- idmechanic, name, phone, 
insert into mechanics values 
  (default, 'Zé', '4444-5555'),
  (default, 'Jão', '9999-1234')
;


-- idpart, part, description, value, 
insert into parts values 
  (default, 'repimboca', 'repimboca da parafuseta', 100.00),
  (default, 'pneu 14', 'pneu aro 14', 200.00),
  (default, 'pneu 15', 'pneu aro 15', 200.00)
;


-- idservice, service, description, 
insert into services values 
  (default, 'motor', 'ajustes no motor'),
  (default, 'balanceamento', '')
;


-- idserviceorder, start_date, end_date, status, budget, final_value, idclient, 
insert into service_orders values 
  (default, '2025-08-16', '2025-08-25', 'Aguardando peça', 1000.00, 0.00, 1),
  (default, '2025-09-01', '2025-09-10', 'Concluído', 600.00, 600.00, 2),
  (default, '2025-09-16', '2025-10-01', 'Aberto', 500.00, 0.00, 3)
;

-- idserviceorder, idpart, quantity, value, 
insert into service_orders_parts values 
  (1, 1, 1, 100.00),
  (2, 2, 2, 400.00),
  (3, 3, 2, 600.00)
;

-- idserviceorder, idservice, value, idmechanic, 
insert into service_orders_services values 
  (1, 1, 500.00, 1),
  (2, 2, 200.00, 2),
  (3, 2, 200.00, 2)
;



-- Queries de recuperação:

-- lista de ordens de serviços e a quantidade de serviços e peças 
select idserviceorder, status, c.name as client, start_date, end_date, count(idservice) as services, count(idpart) as parts
from service_orders so
inner join clients c using(idclient)
left join service_orders_parts sop using(idserviceorder)
left join parts p using(idpart)
left join service_orders_services sos using(idserviceorder)
left join services s using(idservice)
where status != 'Cancelado'
group by 1,2,3,4,5;


-- lista de serviços realizados por cada mecanico
select m.name as mechanic, idserviceorder, status, start_date, end_date, service
from mechanics m
inner join service_orders_services sos using(idmechanic)
inner join services s using(idservice)
inner join service_orders so using(idserviceorder)
where idmechanic = 1
UNION ALL 
select m.name as mechanic, idserviceorder, status, start_date, end_date, service
from mechanics m
inner join service_orders_services sos using(idmechanic)
inner join services s using(idservice)
inner join service_orders so using(idserviceorder)
where idmechanic = 2
order by 1,2;
