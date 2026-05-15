-- PHẦN 1: DDL – THIẾT KẾ CSDL
DROP DATABASE IF EXISTS FootballManagement;
CREATE DATABASE FootballManagement;
USE FootballManagement;

-- Bảng TEAMS
CREATE TABLE teams (
    team_id INT AUTO_INCREMENT PRIMARY KEY,
    team_name VARCHAR(100) NOT NULL,
    founded_year INT NOT NULL,
    stadium VARCHAR(100) NOT NULL,
    ranking_position INT DEFAULT 0
);

-- Bảng COACHES
CREATE TABLE coaches (
    coach_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    nationality VARCHAR(50) NOT NULL,
    experience_years INT DEFAULT 0,
    team_id INT,
    FOREIGN KEY (team_id) REFERENCES teams(team_id)
);

-- Bảng PLAYERS
CREATE TABLE players (
    player_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    jersey_number INT NOT NULL,
    position VARCHAR(50) NOT NULL,
    salary DECIMAL(12,2) NOT NULL,
    team_id INT,
    FOREIGN KEY (team_id) REFERENCES teams(team_id)
);

-- Bảng MATCHES
CREATE TABLE matches (
    match_id INT AUTO_INCREMENT PRIMARY KEY,
    home_team_id INT,
    away_team_id INT,
    match_date DATETIME NOT NULL,
    stadium VARCHAR(100) NOT NULL,
    match_status VARCHAR(30) DEFAULT 'Scheduled',
    FOREIGN KEY (home_team_id) REFERENCES teams(team_id),
    FOREIGN KEY (away_team_id) REFERENCES teams(team_id)
);

-- Bảng PLAYER_STATISTICS
CREATE TABLE player_statistics (
    stat_id INT AUTO_INCREMENT PRIMARY KEY,
    player_id INT,
    match_id INT,
    goals INT DEFAULT 0,
    assists INT DEFAULT 0,
    yellow_cards INT DEFAULT 0,
    rating_score DECIMAL(3,1) DEFAULT 0,
    FOREIGN KEY (player_id) REFERENCES players(player_id),
    FOREIGN KEY (match_id) REFERENCES matches(match_id)
);


-- PHẦN 2: INSERT
INSERT INTO teams VALUES
(1,'Manchester City',1880,'Etihad Stadium',1),
(2,'Real Madrid',1902,'Santiago Bernabeu',2),
(3,'Hanoi FC',2006,'Hang Day Stadium',3),
(4,'Saigon United',2015,'Thong Nhat Stadium',5),
(5,'Thep xanh Nam Dinh',1979,'Thien Truong Stadium',10);

INSERT INTO coaches VALUES
(1,'Pep Guardiola','Spanish',15,1),
(2,'Carlo Ancelotti','Italian',25,2),
(3,'Chu Dinh Nghiem','Vietnamese',12,3),
(4,'Alexandre Polking','German-Brazilian',10,4),
(5,'Park Hang-seo','Korean',30,5);

INSERT INTO players VALUES
(1,'Erling Haaland',9,'Forward',450000000,1),
(2,'Kevin De Bruyne',17,'Midfielder',400000000,1),
(3,'Nguyen Quang Hai',19,'Midfielder',60000000,3),
(4,'Kylian Mbappe',7,'Forward',500000000,2),
(5,'Nguyen Van Quyet',10,'Forward',55000000,3);

INSERT INTO matches VALUES
(1,1,2,'2026-05-10 19:00','Etihad Stadium','Finished'),
(2,3,4,'2026-05-12 18:30','Hang Day Stadium','Finished'),
(3,5,1,'2026-05-15 20:00','Thien Truong Stadium','Scheduled'),
(4,2,3,'2026-05-20 21:00','Santiago Bernabeu','Scheduled'),
(5,4,5,'2026-05-25 17:00','Thong Nhat Stadium','Scheduled');

INSERT INTO player_statistics VALUES
(1,1,1,2,1,0,9.5),
(2,4,1,1,0,1,8.2),
(3,3,2,0,2,0,8.5),
(4,5,2,3,0,0,9.0),
(5,1,4,0,0,3,5.0);


-- UPDATE & DELETE
-- Tăng 15% lương lương cho các cầu thủ: Có vị trí là Forward Và có rating_score trung bình lớn hơn 8.0

UPDATE players p
JOIN (
    SELECT player_id, AVG(rating_score) avg_rating
    FROM player_statistics
    GROUP BY player_id
) ps ON p.player_id = ps.player_id
SET p.salary = p.salary * 1.15
WHERE p.position = 'Forward' AND ps.avg_rating > 8.0;

-- Viết câu lệnh xóa các bản ghi trong player_statistics thỏa mãn: Có số thẻ vàng lớn hơn 2
DELETE FROM player_statistics
WHERE yellow_cards > 2;


-- PHẦN 3: TRUY VẤN CƠ BẢN

-- Câu 1: Liệt kê các thông tin cầu thủ gồm: full_name, jersey_number, position
-- của những cầu thủ có mức lương lớn hơn 50.000.000 hoặc chơi ở vị trí Midfielder.

SELECT full_name, jersey_number, position
FROM players
WHERE salary > 50000000 OR position = 'Midfielder';

-- Câu 2: Liệt kê các thông tin đội bóng gồm: team_name, stadium
-- của những đội có thứ hạng từ 1 đến 5 và tên sân vận động bắt đầu bằng chữ “S”.
SELECT team_name, stadium
FROM teams
WHERE ranking_position BETWEEN 1 AND 5
AND stadium LIKE 'S%';

-- Câu 3: Liệt kê các thông tin trận đấu gồm: match_id, stadium, match_date
-- trong đó danh sách được sắp xếp theo ngày thi đấu mới nhất và chỉ hiển thị 3 trận ở trang thứ hai.
SELECT match_id, stadium, match_date
FROM matches
ORDER BY match_date DESC
LIMIT 3 OFFSET 3;


-- PHẦN 4: NÂNG CAO

-- Câu 1: Liệt kê các thông tin cầu thủ gồm: họ tên cầu thủ, tên đội bóng, số bàn thắng, số kiến tạo
-- với dữ liệu được lấy từ các bảng liên quan trong hệ thống.
SELECT p.full_name, t.team_name, ps.goals, ps.assists
FROM players p
JOIN teams t ON p.team_id = t.team_id
JOIN player_statistics ps ON p.player_id = ps.player_id;

-- Câu 2: Liệt kê các thông tin đội bóng gồm: tên đội bóng, tổng số bàn thắng của các cầu thủ thuộc đội đó
-- chỉ hiển thị những đội có tổng số bàn thắng lớn hơn 10.
SELECT t.team_name, SUM(ps.goals) AS total_goals
FROM teams t
JOIN players p ON t.team_id = p.team_id
JOIN player_statistics ps ON p.player_id = ps.player_id
GROUP BY t.team_id
HAVING total_goals > 10;

-- Câu 3: Liệt kê các thông tin cầu thủ gồm: player_id, full_name, salary
-- của những cầu thủ có mức lương cao nhất trong toàn bộ hệ thống.

SELECT player_id, full_name, salary
FROM players
WHERE salary = (SELECT MAX(salary) FROM players);


-- PHẦN 5: INDEX & VIEW

-- Câu 1: Tạo một chỉ mục trên bảng players dựa trên hai thông tin: position, salary nhằm phục vụ việc tối ưu truy vấn.
CREATE INDEX idx_position_salary
ON players(position, salary);

-- Tạo một khung nhìn dữ liệu hiển thị: tên đội bóng, tổng số cầu thủ, tổng quỹ lương của đội bóng
-- trong đó không tính các cầu thủ có mức lương bằng 0.
CREATE VIEW team_summary AS
SELECT 
    t.team_name,
    COUNT(p.player_id) AS total_players,
    SUM(p.salary) AS total_salary
FROM teams t
JOIN players p ON t.team_id = p.team_id
WHERE p.salary > 0
GROUP BY t.team_id;


-- PHẦN 6: TRIGGER
-- Câu 1: Viết một trigger sao cho khi thêm mới bản ghi vào bảng player_statistics mà: goals > 10
-- thì hệ thống tự động tăng lương của cầu thủ tương ứng thêm 5%.

DELIMITER //

CREATE TRIGGER trg_increase_salary
AFTER INSERT ON player_statistics
FOR EACH ROW
BEGIN
    IF NEW.goals > 10 THEN
        UPDATE players
        SET salary = salary * 1.05
        WHERE player_id = NEW.player_id;
    END IF;
END//

DELIMITER ;


-- Câu 2: Viết một trigger sao cho khi trạng thái của một trận đấu trong bảng matches được cập nhật sang Finished thì:
-- hệ thống tự động thêm 1 vào ranking_position cho đội thắng trận.
DELIMITER //

CREATE TRIGGER trg_update_ranking
AFTER UPDATE ON matches
FOR EACH ROW
BEGIN
    IF NEW.match_status = 'Finished' AND OLD.match_status <> 'Finished' THEN
        UPDATE teams
        SET ranking_position = ranking_position + 1
        WHERE team_id = NEW.home_team_id;
    END IF;
END//

DELIMITER ;
