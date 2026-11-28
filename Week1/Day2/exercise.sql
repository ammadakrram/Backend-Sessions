-- Create all 3 tables
CREATE TABLE dealers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100)
);

CREATE TABLE cars (
    id SERIAL PRIMARY KEY,
    model VARCHAR(100),
    year INTEGER,
    price DECIMAL(12,2),
    dealer_id INTEGER
);

CREATE TABLE inspections (
    id SERIAL PRIMARY KEY,
    car_id INTEGER,
    passed BOOLEAN
);

-- add a foreign key to cars table for dealers
ALTER TABLE cars
ADD CONSTRAINT fk_dealer
FOREIGN KEY (dealer_id)
REFERENCES dealers(id);

-- add a foreign key to inspections table for cars
ALTER TABLE inspections
ADD CONSTRAINT fk_cars
FOREIGN KEY (car_id)
REFERENCES cars(id);

-- seed 20 dealers
INSERT INTO dealers (name)
SELECT 'Dealer ' || generate_series
FROM generate_series(1,20);

-- seed 300 cars
INSERT INTO cars (model, year, price, dealer_id)
SELECT 
    CASE
        WHEN n % 4 = 0 THEN 'Corolla' 
        WHEN n % 4 = 1 THEN 'Civic'
        WHEN n % 4 = 2 THEN 'BMW x5'
        WHEN n % 4 = 3 THEN 'Vitzz'
    END,
    2015 + (n % 11),
    10000000 + (n * 15000),
    ((n - 1) % 20) + 1
FROM generate_series(1,300) AS gs(n);

-- seed 600 inspections
INSERT INTO inspections (car_id, passed)
SELECT
    ((n - 1) % 300) + 1,
    (n % 5 <> 0) -- fail every 5 inspections
FROM generate_series(1, 600) AS gs(n);

-- Query time
--1
SELECT * FROM cars;
--2
SELECT id, model FROM cars;
--3 Get all Corolla's with failed inspection
SELECT * FROM cars
JOIN inspections
ON cars.id = inspections.car_id
WHERE cars.model = 'Corolla'
AND inspections.passed = FALSE;
--4 All dealerships that have more than 10 corollas
SELECT dealer_id, COUNT(*) AS count_corolla
FROM cars
WHERE model = 'Corolla'
GROUP BY dealer_id
HAVING COUNT(*) > 10
ORDER BY count_corolla DESC;
--5 all cars named Corolla that have no inspection(should return zero for now as all inspection columns have one of the 4 cars)
SELECT *
FROM cars
LEFT JOIN inspections
ON cars.id = inspections.car_id
WHERE cars.model = 'Corolla'
AND inspections.id IS NULL;
--6 But if I insert a new car without adding any value for inspection the same query would return that row
INSERT INTO cars (model, year, price, dealer_id) VALUES ('Camry', 2008, 900000, 7);
-- 7
SELECT *
FROM cars
LEFT JOIN inspections
ON cars.id = inspections.car_id
WHERE cars.model = 'Camry'
AND inspections.id IS NULL;

-- running explain analyze query before index
\timing on

EXPLAIN ANALYZE
SELECT * FROM inspections WHERE car_id = 4242;
-- Output below
/*
                                                          QUERY PLAN                                                        
--------------------------------------------------------------------------------------------------------------------------
 Gather  (cost=1000.00..22227.87 rows=2 width=9) (actual time=2.644..55.445 rows=2 loops=1)
   Workers Planned: 2
   Workers Launched: 2
   ->  Parallel Seq Scan on inspections  (cost=0.00..21227.67 rows=1 width=9) (actual time=14.233..36.132 rows=1 loops=3)
         Filter: (car_id = 4242)
         Rows Removed by Filter: 666666
 Planning Time: 7.478 ms
 Execution Time: 56.973 ms
(8 rows)

Time: 77.832 ms
*/
-- Thoughts: time to beat is 56.973ms
-- creating index
CREATE INDEX idx_inspections_car_id ON inspections (car_id);
CREATE INDEX idx_cars_dealer_id ON cars (dealer_id);
-- creating composite index
CREATE INDEX idx_cars_dealer_model_id ON cars (dealer_id, model);
-- seeding 1million cars and 2million inspections. Code not shown here as it was written by claude. Not neccessary for the excersise
-- Rerunning the same query with explain analyze but this time after adding the index

/*
                                                             QUERY PLAN                                                              
-------------------------------------------------------------------------------------------------------------------------------------
 Index Scan using idx_inspections_car_id on inspections  (cost=0.43..11.46 rows=2 width=9) (actual time=0.862..0.886 rows=2 loops=1)
   Index Cond: (car_id = 4242)
 Planning Time: 3.739 ms
 Execution Time: 2.184 ms
(4 rows)

Time: 27.739 ms
*/
-- Thoughts: Executing time went from 56.973ms -> 2.184 ms A 26x IMPROVEMENT!!!


