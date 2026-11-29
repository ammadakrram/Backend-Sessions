CREATE TABLE dealers (
  id         bigserial PRIMARY KEY,
  name       varchar(100) NOT NULL,
  phone      varchar(20)  NOT NULL,
  created_at timestamptz  NOT NULL DEFAULT now()
);

CREATE TABLE buyers (
  id         bigserial PRIMARY KEY,
  name       varchar(100) NOT NULL,
  email      varchar(255) NOT NULL UNIQUE,
  created_at timestamptz  NOT NULL DEFAULT now()
);

CREATE TABLE cars (
  id          bigserial PRIMARY KEY,
  dealer_id   bigint       NOT NULL REFERENCES dealers (id),
  buyer_id    bigint       REFERENCES buyers (id),              -- NULL until sold
  vin         varchar(17)  NOT NULL UNIQUE,
  model       varchar(100) NOT NULL,
  year        integer      NOT NULL CHECK (year BETWEEN 1900 AND 2100),
  price_cents bigint       NOT NULL CHECK (price_cents >= 0),
  status      varchar(20)  NOT NULL DEFAULT 'available'
                           CHECK (status IN ('available', 'sold')),
  created_at  timestamptz  NOT NULL DEFAULT now(),
  CHECK ((status = 'sold') = (buyer_id IS NOT NULL))           -- sold <=> has a buyer
);

CREATE TABLE features (
  id   bigserial PRIMARY KEY,
  name varchar(100) NOT NULL UNIQUE
);

CREATE TABLE car_features (                                    -- join table (many-to-many)
  car_id     bigint NOT NULL REFERENCES cars (id) ON DELETE CASCADE,
  feature_id bigint NOT NULL REFERENCES features (id),
  PRIMARY KEY (car_id, feature_id)                             -- no duplicate links
);

CREATE TABLE inspections (
  id           bigserial PRIMARY KEY,
  car_id       bigint      NOT NULL REFERENCES cars (id),
  passed       boolean     NOT NULL,
  notes        text,
  inspected_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE offers (
  id           bigserial PRIMARY KEY,
  car_id       bigint      NOT NULL REFERENCES cars (id),
  buyer_id     bigint      NOT NULL REFERENCES buyers (id),
  amount_cents bigint      NOT NULL CHECK (amount_cents > 0),
  status       varchar(20) NOT NULL DEFAULT 'pending'
                           CHECK (status IN ('pending', 'accepted', 'rejected')),
  created_at   timestamptz NOT NULL DEFAULT now()
);

-- Index every foreign key 
CREATE INDEX idx_cars_dealer_id          ON cars (dealer_id);
CREATE INDEX idx_cars_buyer_id           ON cars (buyer_id);
CREATE INDEX idx_car_features_feature_id ON car_features (feature_id);  -- car_id is covered by the PK
CREATE INDEX idx_inspections_car_id      ON inspections (car_id);
CREATE INDEX idx_offers_car_id           ON offers (car_id);
CREATE INDEX idx_offers_buyer_id         ON offers (buyer_id);

-- Seed: 1 dealer, 2 buyers, 1 car, 2 pending offers on that car
INSERT INTO dealers (name, phone) VALUES ('Desert Motors', '04 555 0101');
INSERT INTO buyers (name, email) VALUES ('Ali', 'ali@x.com'), ('Sara', 'sara@x.com');
INSERT INTO cars (dealer_id, vin, model, year, price_cents)
VALUES (1, 'JTDBR32E720012345', 'Corolla', 2021, 6500000);
INSERT INTO features (name) VALUES ('Sunroof'), ('Cruise control');
INSERT INTO car_features VALUES (1, 1), (1, 2);
INSERT INTO inspections (car_id, passed) VALUES (1, true);
INSERT INTO offers (car_id, buyer_id, amount_cents) VALUES (1, 1, 6000000), (1, 2, 6200000);ß