
CREATE SCHEMA IF NOT EXISTS `cinema_booking`;
USE `cinema_booking`;

DROP TABLE IF EXISTS `Ticket`;
DROP TABLE IF EXISTS `TicketPrice`;
DROP TABLE IF EXISTS `CheckoutSettings`;
DROP TABLE IF EXISTS `ShowSeat`;
DROP TABLE IF EXISTS `BookingDraft`;
DROP TABLE IF EXISTS `FavoriteMovie`;
DROP TABLE IF EXISTS `Recommendation`;
DROP TABLE IF EXISTS `CreditCard`;
DROP TABLE IF EXISTS `Booking`;
DROP TABLE IF EXISTS `Promotion`;
DROP TABLE IF EXISTS `Admin`;
DROP TABLE IF EXISTS `UserSession`;
DROP TABLE IF EXISTS `Customer`;
DROP TABLE IF EXISTS `User`;
DROP TABLE IF EXISTS `Seat`;
DROP TABLE IF EXISTS `Showtime`;
DROP TABLE IF EXISTS `MovieRole`;
DROP TABLE IF EXISTS `TheaterHall`;
DROP TABLE IF EXISTS `Person`;
DROP TABLE IF EXISTS `Movie`;


CREATE TABLE IF NOT EXISTS `cinema_booking`.`Movie` (
    `movie_id` INT NOT NULL AUTO_INCREMENT,
    `poster` VARCHAR(500) NULL,
    `title` VARCHAR(255) NOT NULL,
    `mpaa_rating` VARCHAR(10) NULL,
    `synopsis` TEXT NULL,
    `genre` VARCHAR(255) NOT NULL,
    `status` VARCHAR(50) NOT NULL,
    `trailer_image` VARCHAR(500) NULL,
    `trailer` VARCHAR(500) NULL,
    `reviews` VARCHAR(500) NULL,
    PRIMARY KEY (`movie_id`)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `cinema_booking`.`Person` (
    `person_id` INT NOT NULL AUTO_INCREMENT,
    `first_name` VARCHAR(100) NOT NULL,
    `last_name` VARCHAR(100) NOT NULL,
    PRIMARY KEY (`person_id`)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `cinema_booking`.`MovieRole` (
    `movie_id` INT NOT NULL,
    `person_id` INT NOT NULL,
    `role` VARCHAR(50) NOT NULL,
    `character_name` VARCHAR(255) NULL,
    PRIMARY KEY (`movie_id`, `person_id`, `role`),
    FOREIGN KEY (`movie_id`)
        REFERENCES `cinema_booking`.`Movie` (`movie_id`),
    FOREIGN KEY (`person_id`)
        REFERENCES `cinema_booking`.`Person` (`person_id`)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `cinema_booking`.`TheaterHall` (
    `hall_id` INT NOT NULL AUTO_INCREMENT,
    `hall_number` INT NOT NULL,
    PRIMARY KEY (`hall_id`),
    UNIQUE (`hall_number`)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `cinema_booking`.`Showtime` (
    `showtime_id` INT NOT NULL AUTO_INCREMENT,
    `movie_id` INT NOT NULL,
    `hall_id` INT NOT NULL,
    `show_date` DATE NOT NULL,
    `show_time` VARCHAR(10) NOT NULL,
    PRIMARY KEY (`showtime_id`),
    UNIQUE (`hall_id`, `show_date`, `show_time`),
    FOREIGN KEY (`movie_id`)
        REFERENCES `cinema_booking`.`Movie` (`movie_id`),
    FOREIGN KEY (`hall_id`)
        REFERENCES `cinema_booking`.`TheaterHall` (`hall_id`)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `cinema_booking`.`Seat` (
    `seat_id` INT NOT NULL AUTO_INCREMENT,
    `seat_number` INT NOT NULL,
    `hall_id` INT NOT NULL,
    PRIMARY KEY (seat_id),
	UNIQUE (hall_id, seat_number),
    INDEX `fk_Seat_theaterhall1_idx` (`hall_id`),
    CONSTRAINT `fk_Seat_theaterhall1`
        FOREIGN KEY (`hall_id`)
        REFERENCES `cinema_booking`.`TheaterHall` (`hall_id`)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `cinema_booking`.`User` (
    `user_id` INT NOT NULL AUTO_INCREMENT,
    `first_name` VARCHAR(500) NOT NULL,
    `last_name` VARCHAR(500) NOT NULL,
    `email` VARCHAR(500) NOT NULL,
    `phone_number` VARCHAR(20) NOT NULL,
    `password` VARCHAR(300) NOT NULL,
    `role` VARCHAR(50) NOT NULL,
    UNIQUE(`email`),
    PRIMARY KEY (`user_id`)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `cinema_booking`.`UserSession` (
    `session_id` INT NOT NULL AUTO_INCREMENT,
    `user_id` INT NOT NULL,
    `expires_at` DATETIME NOT NULL,
    PRIMARY KEY (`session_id`),
    CONSTRAINT `fk_usersession_user`
        FOREIGN KEY (`user_id`)
        REFERENCES `cinema_booking`.`User` (`user_id`)
        ON DELETE CASCADE
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `cinema_booking`.`Customer` (
    `mailing_address` VARCHAR(200) NULL,
    `customer_id` INT NOT NULL,
    `status` ENUM(
        'Active',
        'Inactive',
        'Suspended'
    ) NOT NULL DEFAULT 'Inactive',
    `confirmation_code` VARCHAR(100),
    `reset_code` VARCHAR(100),
    `receive_promotion` BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (`customer_id`),
    CONSTRAINT `fk_customer_user1`
        FOREIGN KEY (`customer_id`)
        REFERENCES `cinema_booking`.`User` (`user_id`)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `cinema_booking`.`BookingDraft` (
    `draft_id` INT NOT NULL AUTO_INCREMENT,
    `showtime_id` INT NOT NULL,
    `customer_id` INT NULL,
    `adult` INT NOT NULL,
    `child` INT NOT NULL,
    `senior` INT NOT NULL,
    `access_token_hash` VARCHAR(64) NULL,
    `checkout_email` VARCHAR(254) NULL,
    PRIMARY KEY (`draft_id`),
    UNIQUE (`access_token_hash`),
    CONSTRAINT `ck_draft_counts` CHECK (`adult` >= 0 AND `child` >= 0 AND `senior` >= 0),
    CONSTRAINT `ck_draft_has_tickets` CHECK (`adult` + `child` + `senior` > 0),
    CONSTRAINT `fk_draft_customer`
        FOREIGN KEY (`customer_id`)
        REFERENCES `cinema_booking`.`Customer` (`customer_id`)
        ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT `fk_draft_showtime`
        FOREIGN KEY (`showtime_id`)
        REFERENCES `cinema_booking`.`Showtime` (`showtime_id`)
        ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `cinema_booking`.`ShowSeat` (
    `show_seat_id` INT NOT NULL AUTO_INCREMENT,
    `draft_id` INT NULL,
    `status` VARCHAR(20) NOT NULL,
    `seat_id` INT NOT NULL,
    `showtime_id` INT NOT NULL,
    PRIMARY KEY (`show_seat_id`),
    INDEX `fk_seat_seat1_idx` (`seat_id`),
    INDEX `fk_showseat_showtime1_idx` (`showtime_id`),
    UNIQUE (`showtime_id`, `seat_id`),
    CONSTRAINT `fk_showseat_draft`
        FOREIGN KEY (`draft_id`)
        REFERENCES `cinema_booking`.`BookingDraft` (`draft_id`)
        ON DELETE SET NULL ON UPDATE NO ACTION,
    CONSTRAINT `fk_seat_seat1`
        FOREIGN KEY (`seat_id`)
        REFERENCES `cinema_booking`.`Seat` (`seat_id`)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT `fk_showseat_showtime1`
        FOREIGN KEY (`showtime_id`)
        REFERENCES `cinema_booking`.`Showtime` (`showtime_id`)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `cinema_booking`.`Admin` (
    `admin_id` INT NOT NULL,
    PRIMARY KEY (`admin_id`),
    CONSTRAINT `fk_admin_user1`
        FOREIGN KEY (`admin_id`)
        REFERENCES `cinema_booking`.`User` (`user_id`)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
) ENGINE = InnoDB;

-- CREATE TABLE IF NOT EXISTS `cinema_booking`.`Promotion` (
--     `promo_code` VARCHAR(20) NOT NULL,
--     `discount` DOUBLE NOT NULL,
--     `valid` TINYINT NOT NULL,
--     PRIMARY KEY (`promo_code`)
-- ) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS Promotion (
    promo_code VARCHAR(20) NOT NULL,
    discount DECIMAL(5,2) NOT NULL,
    subject VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    expiration_date DATE NOT NULL,
    valid BOOLEAN NOT NULL DEFAULT TRUE,

    PRIMARY KEY (promo_code),

    CONSTRAINT ck_promotion_discount
        CHECK (discount > 0 AND discount <= 100)
);

CREATE TABLE IF NOT EXISTS `cinema_booking`.`CheckoutSettings` (
    `settings_id` INT NOT NULL PRIMARY KEY,
    `tax_rate` DECIMAL(5,4) NOT NULL,
    `booking_fee` DECIMAL(7,2) NOT NULL,
    CHECK (`settings_id` = 1),
    CHECK (`tax_rate` BETWEEN 0 AND 1),
    CHECK (`booking_fee` >= 0)
) ENGINE = InnoDB;

-- Demo defaults: tax applies to discounted tickets; fee is per order.
INSERT INTO CheckoutSettings (settings_id, tax_rate, booking_fee)
VALUES (1, 0.0700, 2.50);

CREATE TABLE IF NOT EXISTS `cinema_booking`.`Booking` (
    `booking_Id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `source_draft_id` INT NOT NULL UNIQUE,
    `customer_id` INT NOT NULL,
    `promo_code` VARCHAR(20) NULL,
    `subtotal` DECIMAL(10,2) NOT NULL,
    `discount_amount` DECIMAL(10,2) NOT NULL,
    `tax_rate` DECIMAL(5,4) NOT NULL,
    `tax` DECIMAL(10,2) NOT NULL,
    `booking_fee` DECIMAL(7,2) NOT NULL,
    `total` DECIMAL(10,2) NOT NULL,
    `movie_title` VARCHAR(255) NOT NULL,
    `showtime_id` INT NOT NULL,
    `show_date` DATE NOT NULL,
    `show_time` VARCHAR(10) NOT NULL,
    `hall_number` INT NOT NULL,
    `checkout_email` VARCHAR(254) NOT NULL,
    `payment_reference` VARCHAR(64) NOT NULL UNIQUE,
    `payment_mode` VARCHAR(20) NOT NULL,
    `card_last4` VARCHAR(4) NOT NULL,
    `card_brand` VARCHAR(30) NOT NULL,
    `created_at` DATETIME NOT NULL,
    `confirmation_email_sent` BOOLEAN NOT NULL DEFAULT FALSE,
    FOREIGN KEY (`customer_id`) REFERENCES Customer (`customer_id`),
    FOREIGN KEY (`showtime_id`) REFERENCES Showtime (`showtime_id`),
    FOREIGN KEY (`promo_code`) REFERENCES Promotion (`promo_code`)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `cinema_booking`.`TicketPrice` (
    `ticket_type` ENUM('Adult', 'Child', 'Senior') NOT NULL,
    `price` DECIMAL(7,2) NOT NULL,
    PRIMARY KEY (`ticket_type`),
    CONSTRAINT `ck_ticket_price_nonnegative` CHECK (`price` >= 0)
) ENGINE = InnoDB;

INSERT INTO `cinema_booking`.`TicketPrice` (`ticket_type`, `price`)
VALUES ('Adult', 12.00), ('Child', 8.00), ('Senior', 9.00);

CREATE TABLE IF NOT EXISTS `cinema_booking`.`Ticket` (
    `ticket_id` INT NOT NULL AUTO_INCREMENT,
    `show_seat_id` INT NOT NULL UNIQUE,
    `seat_number` INT NOT NULL,
    `price` DECIMAL(10,2) NOT NULL,
    `booking_Id` INT NOT NULL,
    `ticket_type` ENUM(
        'Adult',
        'Child',
        'Senior'
    ) NOT NULL,
    PRIMARY KEY (`ticket_id`),
    INDEX `fk_Ticket_showseat1_idx` (`show_seat_id`),
    INDEX `fk_Ticket_booking1_idx` (`booking_Id`),
    CONSTRAINT `fk_Ticket_showseat1`
        FOREIGN KEY (`show_seat_id`)
        REFERENCES `cinema_booking`.`ShowSeat` (`show_seat_id`)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT `fk_Ticket_booking1`
        FOREIGN KEY (`booking_Id`)
        REFERENCES `cinema_booking`.`Booking` (`booking_Id`)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `cinema_booking`.`FavoriteMovie` (
    `customer_id` INT NOT NULL,
    `movie_id` INT NOT NULL,
    PRIMARY KEY (`customer_id`, `movie_id`),
    INDEX `fk_favoritemovie_movie1_idx` (`movie_id`),
    CONSTRAINT `fk_favoritemovie_customer1`
        FOREIGN KEY (`customer_id`)
        REFERENCES `cinema_booking`.`Customer` (`customer_id`)
        ON DELETE CASCADE
        ON UPDATE NO ACTION,
    CONSTRAINT `fk_favoritemovie_movie1`
        FOREIGN KEY (`movie_id`)
        REFERENCES `cinema_booking`.`Movie` (`movie_id`)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `cinema_booking`.`Recommendation` (
    `preferences` JSON NULL,
    `customer_id` INT NOT NULL,
    `movie_id` INT NOT NULL,
    PRIMARY KEY (`customer_id`, `movie_id`),
    CONSTRAINT `fk_recommendation_customer1`
        FOREIGN KEY (`customer_id`)
        REFERENCES `cinema_booking`.`Customer` (`customer_id`)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT `fk_recommendation_movie1`
        FOREIGN KEY (`movie_id`)
        REFERENCES `cinema_booking`.`Movie` (`movie_id`)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS `cinema_booking`.`CreditCard` (
	`card_id` INT NOT NULL auto_increment,
    `customer_id` INT NOT NULL,
    `cardholder_name` varchar(100) NOT NULL,
    `card_number` varchar(512) NOT NULL,
    `billing_address` VARCHAR(200) NOT NULL,
    `expiration_date` DATE NOT NULL,
    PRIMARY KEY (`card_ID`),
    CONSTRAINT `fk_creditcard_customer1`
        FOREIGN KEY (`customer_id`)
        REFERENCES `cinema_booking`.`Customer` (`customer_id`)
        ON DELETE CASCADE
        ON UPDATE NO ACTION
) ENGINE = InnoDB;


INSERT INTO Movie
    (poster, title, mpaa_rating, synopsis, genre, status,
     trailer_image, trailer, reviews)
VALUES
    (
        'https://image.tmdb.org/t/p/w500/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg',
        'Interstellar',
        'PG-13',
        'A team of explorers travels through a wormhole in space in an attempt to ensure humanity''s survival.',
        'Sci-Fi, Drama, Adventure',
        'Currently Running',
        'https://img.youtube.com/vi/zSWdZVtXT7E/maxresdefault.jpg',
        'https://www.youtube.com/watch?v=zSWdZVtXT7E',
        'https://www.rottentomatoes.com/m/interstellar_2014#critics-reviews'
    ),
    (
        'https://image.tmdb.org/t/p/w500/qJ2tW6WMUDux911r6m7haRef0WH.jpg',
        'The Dark Knight',
        'PG-13',
        'Batman faces a criminal mastermind who plunges Gotham City into chaos.',
        'Action, Crime, Drama',
        'Currently Running',
        'https://img.youtube.com/vi/EXeTwQWrcwY/maxresdefault.jpg',
        'https://www.youtube.com/watch?v=EXeTwQWrcwY',
        'https://www.rottentomatoes.com/m/the_dark_knight#critics-reviews'
    ),
    (
        'https://image.tmdb.org/t/p/w500/8Gxv8gSFCU0XGDykEGv7zR1n2ua.jpg',
        'Oppenheimer',
        'R',
        'The story of J. Robert Oppenheimer and his role in the development of the atomic bomb.',
        'Drama, History',
        'Currently Running',
        'https://img.youtube.com/vi/uYPbbksJxIg/maxresdefault.jpg',
        'https://www.youtube.com/watch?v=uYPbbksJxIg',
        'https://www.rottentomatoes.com/m/oppenheimer_2023#critics-reviews'
    ),
    (
        'https://image.tmdb.org/t/p/w500/9cqNxx0GxF0bflZmeSMuL5tnGzr.jpg',
        'The Shawshank Redemption',
        'R',
        'A banker sentenced to life in prison forms an unlikely friendship while maintaining hope for freedom.',
        'Drama',
        'Currently Running',
        'https://img.youtube.com/vi/PLl99DlL6b4/maxresdefault.jpg',
        'https://www.youtube.com/watch?v=PLl99DlL6b4',
        'https://www.rottentomatoes.com/m/shawshank_redemption#critics-reviews'
    ),
    (
        'https://image.tmdb.org/t/p/w500/1pdfLvkbY9ohJlCjQH2CZjjYVvJ.jpg',
        'Dune: Part Two',
        'PG-13',
        'Paul Atreides unites with Chani and the Fremen while seeking revenge against those who destroyed his family.',
        'Sci-Fi, Adventure, Drama',
        'Currently Running',
        'https://img.youtube.com/vi/Way9Dexny3w/maxresdefault.jpg',
        'https://www.youtube.com/watch?v=Way9Dexny3w',
        'https://www.rottentomatoes.com/m/dune_part_two#critics-reviews'
    ),
    (
        'https://resizing.flixster.com/-XZAfHZM39UwaGJIFWKAE8fS0ak=/v3/t/assets/p34442_p_v10_aq.jpg',
        'Spider-Man 2',
        'PG-13',
        'Peter Parker struggles to balance his personal life with his responsibilities as Spider-Man while facing Doctor Octopus.',
        'Action, Adventure, Sci-Fi',
        'Currently Running',
        'https://img.youtube.com/vi/1s9Yln0YwCw/maxresdefault.jpg',
        'https://www.youtube.com/watch?v=1s9Yln0YwCw',
        'https://www.rottentomatoes.com/m/spiderman_2#critics-reviews'
    ),

    -- Coming Soon

    (
        'https://resizing.flixster.com/L4FFhrg4cS3UwcUFr9sHyEE_nlY=/ems.cHJkLWVtcy1hc3NldHMvbW92aWVzL2EzMDNkYmUyLTk4NzMtNDRkMS04Mjc4LWQ3NGU1MjNjMGQzMi5qcGc=',
        'Clayface',
        'R',
        'Matt Hagen''s rise from Gotham street kid to Hollywood leading man is cut short when he is horribly disfigured. A cutting-edge treatment restores his appearance but unexpectedly affects his grip on reality.',
        'Horror, Thriller',
        'Coming Soon',
        'https://img.youtube.com/vi/OGO4Mqvo3jI/maxresdefault.jpg',
        'https://www.youtube.com/watch?v=OGO4Mqvo3jI',
        NULL
    ),
    (
        'https://resizing.flixster.com/HI64aC1g5q3IEbUvYxwC7aD2k8E=/ems.cHJkLWVtcy1hc3NldHMvbW92aWVzLzBmZTYzOGEwLTRjMTQtNDcxYS1hMzY3LTUwOTI5OGQ1OTI0Ny5qcGc=',
        'Street Fighter',
        NULL,
        'Estranged fighters Ryu and Ken Masters are thrown back into combat when Chun-Li recruits them for the World Warrior Tournament, where a deadly conspiracy awaits.',
        'Action, Adventure',
        'Coming Soon',
		'https://img.youtube.com/vi/Xt4X4FvXk2A/maxresdefault.jpg',
	    'https://www.youtube.com/watch?v=Xt4X4FvXk2A',
        NULL
    ),
    (
        'https://resizing.flixster.com/dKU6Pe1P3KPx74Z_y3aX98rn4T4=/fit-in/352x330/v2/https://resizing.flixster.com/1t7u88QXOet-KAWbng7yel34DjY=/ems.cHJkLWVtcy1hc3NldHMvbW92aWVzLzZlODBlNGU2LWIxN2YtNGNiMC04ZGE0LWFjZDFmNTI5YTVmNC5qcGc=',
        'The Hunger Games: Sunrise on the Reaping',
        NULL,
        'Twenty-four years before the events of The Hunger Games, a young Haymitch Abernathy is selected to compete in the 50th Hunger Games, also known as the Second Quarter Quell.',
        'Action, Adventure, Drama',
        'Coming Soon',
        'https://img.youtube.com/vi/fS35YSjopjE/maxresdefault.jpg',
        'https://www.youtube.com/watch?v=fS35YSjopjE',
        NULL
    ),
    (
        'https://m.media-amazon.com/images/M/MV5BNGEwYWZkN2UtOTQ5Mi00MGQzLWEzNjYtMWMyNDBkMTkzMWNkXkEyXkFqcGc@._V1_FMjpg_UX1000_.jpg',
        'Avengers: Doomsday',
        NULL,
        'Heroes from three distinct universes are set on a deadly collision course as they face an existential threat unlike anything they have encountered before.',
        'Action, Adventure, Sci-Fi',
        'Coming Soon',
        'https://img.youtube.com/vi/fxNh27fRdYA/maxresdefault.jpg',
        'https://www.youtube.com/watch?v=fxNh27fRdYA',
        NULL
    ),
    (
        'https://resizing.flixster.com/_iIt4XxdnDsIgXQ3I2U-x0Xj_70=/ems.cHJkLWVtcy1hc3NldHMvbW92aWVzL2VkN2QzNWJhLTcyMzgtNDlkMS05NDZkLWJiZjE4ZGViZjNhNC5qcGc=',
        'Dune: Part Three',
        NULL,
        'Nearly two decades after Paul Atreides seized control of the Imperium, he must face the consequences of his reign as old allies return, new threats emerge, and betrayal lurks in every shadow.',
        'Sci-Fi, Adventure, Drama',
        'Coming Soon',
        'https://img.youtube.com/vi/iEpdGDM6x48/maxresdefault.jpg',
        'https://www.youtube.com/watch?v=iEpdGDM6x48',
        NULL
    ),
    (
        'https://resizing.flixster.com/bI1UsSOuibnXKuyDqGX6-eOpxps=/fit-in/352x330/v2/https://resizing.flixster.com/2uORLUCFbTg2oV26tr-C4oevoC0=/ems.cHJkLWVtcy1hc3NldHMvbW92aWVzLzFmYWEyMGNmLWJkMGUtNGNjNC1hNzIzLTc5ODc4M2JlMDEzYS5qcGc=',
        'The Angry Birds Movie 3',
        NULL,
        'Red faces his greatest challenge yet as he attempts to survive fatherhood while once again saving the world.',
        'Animation, Adventure, Comedy',
        'Coming Soon',
        'https://img.youtube.com/vi/n1DBDfavlQo/maxresdefault.jpg',
        'https://www.youtube.com/watch?v=n1DBDfavlQo',
        NULL
    );




-- INSERT INTO Person
--     (first_name, last_name)
-- VALUES
--     
--     ('Christopher', 'Nolan'),       
--     ('Emma', 'Thomas'),             
--     ('Frank', 'Darabont'),          
--     ('Niki', 'Marvin'),             
--     ('Denis', 'Villeneuve'),        
--     ('Mary', 'Parent'),             
--     ('Sam', 'Raimi'),               
--     ('Laura', 'Ziskin'),            
--     ('Anthony', 'Russo'),           
--     ('Joe', 'Russo'),               
--     ('Kevin', 'Feige'),             
--     ('Matt', 'Reeves'),             
--     ('Shawn', 'Levy'),              

--     ('Matthew', 'McConaughey'),     
--     ('Anne', 'Hathaway'),           
--     ('Jessica', 'Chastain'),        
--     ('Michael', 'Caine'),           
--     ('Christian', 'Bale'),          
--     ('Heath', 'Ledger'),            
--     ('Aaron', 'Eckhart'),           
--     ('Gary', 'Oldman'),             
--     ('Cillian', 'Murphy'),          
--     ('Emily', 'Blunt'),             
--     ('Robert', 'Downey Jr.'),       
--     ('Matt', 'Damon'),              
--     ('Tim', 'Robbins'),             
--     ('Morgan', 'Freeman'),          
--     ('Bob', 'Gunton'),              
--     ('William', 'Sadler'),          
--     ('Timothee', 'Chalamet'),       
--     ('Zendaya', 'Coleman'),         
--     ('Rebecca', 'Ferguson'),        
--     ('Javier', 'Bardem'),           
--     ('Tobey', 'Maguire'),           
--     ('Kirsten', 'Dunst'),           
--     ('Alfred', 'Molina'),           
--     ('James', 'Franco'),            

--     ('James', 'Watkins'),            
--     ('Kitao', 'Sakurai'),            
--     ('Francis', 'Lawrence'),         
--     ('John', 'Rice');                



-- INSERT INTO MovieRole
--     (movie_id, person_id, role, character_name)
-- VALUES
--     
--     (1, 1, 'Director', NULL),
--     (1, 2, 'Producer', NULL),
--     (1, 14, 'Actor', 'Cooper'),
--     (1, 15, 'Actor', 'Brand'),
--     (1, 16, 'Actor', 'Murph'),
--     (1, 17, 'Actor', 'Professor Brand'),

--     
--     (2, 1, 'Director', NULL),
--     (2, 2, 'Producer', NULL),
--     (2, 18, 'Actor', 'Bruce Wayne / Batman'),
--     (2, 19, 'Actor', 'Joker'),
--     (2, 20, 'Actor', 'Harvey Dent'),
--     (2, 21, 'Actor', 'James Gordon'),

--     
--     (3, 1, 'Director', NULL),
--     (3, 2, 'Producer', NULL),
--     (3, 22, 'Actor', 'J. Robert Oppenheimer'),
--     (3, 23, 'Actor', 'Kitty Oppenheimer'),
--     (3, 24, 'Actor', 'Lewis Strauss'),
--     (3, 25, 'Actor', 'Leslie Groves'),

--     
--     (4, 3, 'Director', NULL),
--     (4, 4, 'Producer', NULL),
--     (4, 26, 'Actor', 'Andy Dufresne'),
--     (4, 27, 'Actor', 'Ellis Boyd Redding'),
--     (4, 28, 'Actor', 'Warden Norton'),
--     (4, 29, 'Actor', 'Heywood'),

--     
--     (5, 5, 'Director', NULL),
--     (5, 6, 'Producer', NULL),
--     (5, 30, 'Actor', 'Paul Atreides'),
--     (5, 31, 'Actor', 'Chani'),
--     (5, 32, 'Actor', 'Lady Jessica'),
--     (5, 33, 'Actor', 'Stilgar'),

--     
--     (6, 7, 'Director', NULL),
--     (6, 8, 'Producer', NULL),
--     (6, 34, 'Actor', 'Peter Parker / Spider-Man'),
--     (6, 35, 'Actor', 'Mary Jane Watson'),
--     (6, 36, 'Actor', 'Otto Octavius / Doctor Octopus'),
--     (6, 37, 'Actor', 'Harry Osborn'),

--     
--     (7, 38, 'Director', NULL),

--     (8, 39, 'Director', NULL),

--     (9, 40, 'Director', NULL),

--     (10, 9, 'Director', NULL),
--     (10, 10, 'Director', NULL),
--     (10, 11, 'Producer', NULL),

--     (11, 5, 'Director', NULL),

--     
--     (12, 41, 'Director', NULL);



-- Demo halls and showtimes. Movie groups rotate through the three halls.
INSERT INTO TheaterHall (hall_number)
VALUES (1), (2), (3);

INSERT INTO Showtime (movie_id, hall_id, show_date, show_time)
SELECT
    m.movie_id,
    h.hall_id,
    DATE_ADD(CURRENT_DATE(), INTERVAL (
        1 + demo_day.day_offset + 3 * (m.schedule_index DIV 3)
        + CASE WHEN m.status = 'Coming Soon'
               THEN GREATEST(14, 3 * ((m.running_count + 2) DIV 3))
               ELSE 0 END
    ) DAY),
    slot.show_time
FROM (
    -- Number each group separately, so coming-soon titles leave no gaps.
    SELECT movie_id, status,
           ROW_NUMBER() OVER (PARTITION BY status ORDER BY movie_id) - 1 AS schedule_index,
           SUM(CASE WHEN status = 'Currently Running' THEN 1 ELSE 0 END) OVER () AS running_count
    FROM Movie
    WHERE status IN ('Currently Running', 'Coming Soon')
) AS m
JOIN TheaterHall AS h ON h.hall_number = MOD(m.schedule_index, 3) + 1
CROSS JOIN (SELECT 0 AS day_offset UNION ALL SELECT 1 UNION ALL SELECT 2) AS demo_day
CROSS JOIN (
    SELECT '2:00 PM' AS show_time UNION ALL SELECT '5:00 PM' UNION ALL SELECT '8:00 PM'
) AS slot
ORDER BY m.movie_id, demo_day.day_offset, slot.show_time;
-- Admin account for local testing

INSERT INTO `User` (first_name, last_name, email, phone_number, password, role)
VALUES ('Admin', 'User', 'admin@cinema.com', '7065550199',
        '$argon2id$v=19$m=65536,t=3,p=4$bYqSvJRhJE0wj9sS4yPepw$yj+E22PVPnFiJuC7Efpml9Hm762rOdj52r2S+26vghk', 'Admin');

INSERT INTO `Admin` (admin_id)
SELECT user_id FROM `User` WHERE email = 'admin@cinema.com';
--     INSERT INTO `User`
-- (first_name, last_name, email, phone_number, password)
-- VALUES
-- ('John', 'Smith', 'john.smith@example.com', '7065550101', 'test_hash_1'),
-- ('Emily', 'Johnson', 'emily.johnson@example.com', '7065550102', 'test_hash_2'),
-- ('Michael', 'Brown', 'michael.brown@example.com', NULL, 'test_hash_3'),
-- ('Sarah', 'Davis', NULL, '7065550104', 'test_hash_4'),
-- ('David', 'Wilson', 'david.wilson@example.com', '7065550105', 'test_hash_5'),
-- ('Jessica', 'Miller', 'jessica.miller@example.com', NULL, 'test_hash_6'),
-- ('Robert', 'Taylor', 'robert.taylor@example.com', '7065550107', 'test_hash_7'),
-- ('Admin', 'Manager', 'admin@example.com', '7065550199', 'admin_test_hash');

-- -- =============================================
-- -- 2. CUSTOMERS
-- -- Users 1-7 are customers
-- -- =============================================

-- INSERT INTO Customer
-- (customer_id, mailing_address, status,
--  confirmation_code, reset_code, receive_promotion)
-- VALUES
-- (1, '100 Main St, Athens, GA', 'Active', NULL, NULL, TRUE),
-- (2, '200 Broad St, Athens, GA', 'Active', NULL, NULL, TRUE),
-- (3, '300 College Ave, Athens, GA', 'Active', NULL, NULL, FALSE),
-- (4, '400 Baxter St, Athens, GA', 'Inactive', 'CONFIRM004', NULL, FALSE),
-- (5, '500 Milledge Ave, Athens, GA', 'Active', NULL, NULL, TRUE),
-- (6, '600 Lumpkin St, Athens, GA', 'Suspended', NULL, NULL, FALSE),
-- (7, '700 Prince Ave, Athens, GA', 'Active', NULL, 'RESET007', TRUE);

-- -- =============================================
-- -- 3. ADMIN
-- -- User 8 is an administrator
-- -- =============================================

-- INSERT INTO Admin (admin_id)
-- VALUES (8);

-- -- =============================================
-- -- 4. PROMOTIONS
-- -- =============================================

-- INSERT INTO Promotion
-- (promo_code, discount, valid)
-- VALUES
-- ('WELCOME10', 0.10, 1),
-- ('STUDENT15', 0.15, 1),
-- ('FAMILY20', 0.20, 1),
-- ('EXPIRED25', 0.25, 0),
-- ('MOVIENIGHT', 0.05, 1);

-- Match the frontend seat grid: A-H, 10 seats per row.
-- Seat numbers 1-10 are A1-A10, 11-20 are B1-B10, and so on.
INSERT INTO Seat (seat_number, hall_id)
SELECT r.row_index * 10 + c.column_number, h.hall_id
FROM TheaterHall AS h
CROSS JOIN (
    SELECT 0 AS row_index UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3
    UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7
) AS r
CROSS JOIN (
    SELECT 1 AS column_number UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
    UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8
    UNION ALL SELECT 9 UNION ALL SELECT 10
) AS c
ORDER BY h.hall_id, r.row_index, c.column_number;

-- Copy each hall's physical seats to its showtimes. Match the frontend's
-- demo taken seats: A4, A5, C7, C8, D3, E5, E6, F9, G2, H10.
INSERT INTO ShowSeat (status, seat_id, showtime_id)
SELECT
    CASE WHEN s.seat_number IN (4, 5, 27, 28, 33, 45, 46, 59, 62, 80)
         THEN 'Booked' ELSE 'Available' END,
    s.seat_id,
    sh.showtime_id
FROM Showtime AS sh
JOIN Seat AS s ON s.hall_id = sh.hall_id
ORDER BY sh.showtime_id, s.seat_number;



-- -- =============================================
-- -- 7. BOOKINGS
-- -- =============================================

-- INSERT INTO Booking
-- (total, customer_id, promo_code)
-- VALUES
-- (25.00, 1, NULL),
-- (22.50, 2, 'WELCOME10'),
-- (15.00, 3, NULL),
-- (30.00, 5, 'STUDENT15'),
-- (12.50, 7, NULL);

-- -- =============================================
-- -- 8. TICKETS
-- -- Use real ShowSeat records from showtimes
-- -- =============================================

-- INSERT INTO Ticket
-- (show_seat_id, price, booking_Id, ticket_type)
-- SELECT ss.show_seat_id, 12.50, 1, 'Adult'
-- FROM ShowSeat ss
-- JOIN Seat s ON ss.seat_id = s.seat_id
-- WHERE ss.showtime_id = 1 AND s.seat_number = 1;

-- INSERT INTO Ticket
-- (show_seat_id, price, booking_Id, ticket_type)
-- SELECT ss.show_seat_id, 12.50, 1, 'Adult'
-- FROM ShowSeat ss
-- JOIN Seat s ON ss.seat_id = s.seat_id
-- WHERE ss.showtime_id = 1 AND s.seat_number = 2;

-- INSERT INTO Ticket
-- (show_seat_id, price, booking_Id, ticket_type)
-- SELECT ss.show_seat_id, 12.50, 2, 'Adult'
-- FROM ShowSeat ss
-- JOIN Seat s ON ss.seat_id = s.seat_id
-- WHERE ss.showtime_id = 2 AND s.seat_number = 3;

-- INSERT INTO Ticket
-- (show_seat_id, price, booking_Id, ticket_type)
-- SELECT ss.show_seat_id, 12.50, 2, 'Adult'
-- FROM ShowSeat ss
-- JOIN Seat s ON ss.seat_id = s.seat_id
-- WHERE ss.showtime_id = 2 AND s.seat_number = 4;

-- INSERT INTO Ticket
-- (show_seat_id, price, booking_Id, ticket_type)
-- SELECT ss.show_seat_id, 15.00, 3, 'Adult'
-- FROM ShowSeat ss
-- JOIN Seat s ON ss.seat_id = s.seat_id
-- WHERE ss.showtime_id = 3 AND s.seat_number = 5;

-- INSERT INTO Ticket
-- (show_seat_id, price, booking_Id, ticket_type)
-- SELECT ss.show_seat_id, 15.00, 4, 'Adult'
-- FROM ShowSeat ss
-- JOIN Seat s ON ss.seat_id = s.seat_id
-- WHERE ss.showtime_id = 4 AND s.seat_number = 6;

-- INSERT INTO Ticket
-- (show_seat_id, price, booking_Id, ticket_type)
-- SELECT ss.show_seat_id, 15.00, 4, 'Adult'
-- FROM ShowSeat ss
-- JOIN Seat s ON ss.seat_id = s.seat_id
-- WHERE ss.showtime_id = 4 AND s.seat_number = 7;

-- INSERT INTO Ticket
-- (show_seat_id, price, booking_Id, ticket_type)
-- SELECT ss.show_seat_id, 12.50, 5, 'Adult'
-- FROM ShowSeat ss
-- JOIN Seat s ON ss.seat_id = s.seat_id
-- WHERE ss.showtime_id = 5 AND s.seat_number = 8;

-- -- Mark purchased seats as booked
-- UPDATE ShowSeat ss
-- JOIN Ticket t ON ss.show_seat_id = t.show_seat_id
-- SET ss.status = 'Booked';

-- -- =============================================
-- -- 9. FAVORITE MOVIES
-- -- =============================================

-- INSERT INTO FavoriteMovie
-- (customer_id, movie_id)
-- VALUES
-- (1, 1),
-- (1, 2),
-- (1, 5),
-- (2, 3),
-- (2, 1),
-- (3, 4),
-- (3, 6),
-- (5, 5),
-- (5, 2),
-- (7, 1);

-- -- =============================================
-- -- 10. RECOMMENDATIONS
-- -- =============================================

-- INSERT INTO Recommendation
-- (preferences, customer_id, movie_id)
-- VALUES
-- ('{"genre":"Sci-Fi","reason":"Favorite genre"}', 1, 5),
-- ('{"genre":"Action","reason":"Liked The Dark Knight"}', 1, 6),
-- ('{"genre":"Drama","reason":"Similar viewing history"}', 2, 4),
-- ('{"genre":"Sci-Fi","reason":"Interest in space movies"}', 3, 1),
-- ('{"genre":"Action","reason":"Popular recommendation"}', 5, 2),
-- ('{"genre":"Adventure","reason":"Previous favorites"}', 7, 5);

-- -- =============================================
-- -- 11. CREDIT CARDS
-- -- Fictional non-payment test values
-- -- =============================================

-- INSERT INTO CreditCard
-- (customer_id, cardholder_name, card_number, billing_address, expiration_date)
-- VALUES
-- (1, 'John Smith', 'TEST-CARD-0001', '100 Main St, Athens, GA', '2028-12-31'),
-- (2, 'Emily Johnson', 'TEST-CARD-0002', '200 Broad St, Athens, GA', '2029-06-30'),
-- (3, 'Michael Brown', 'TEST-CARD-0003', '300 College Ave, Athens, GA', '2028-09-30'),
-- (5, 'David Wilson', 'TEST-CARD-0004', '500 Milledge Ave, Athens, GA', '2029-03-31'),
-- (7, 'Robert Taylor', 'TEST-CARD-0005', '700 Prince Ave, Athens, GA', '2028-11-30');