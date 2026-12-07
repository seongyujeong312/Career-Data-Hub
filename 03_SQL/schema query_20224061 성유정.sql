USE `recruitment_3nf_db`;

-- 01. industry 
CREATE TABLE IF NOT EXISTS `industry` (
    `industry_id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY, -- 산업군 고유번호
    `industry_name` VARCHAR(80) NOT NULL, -- 표준화 산업군명
    CONSTRAINT `uq_industry_1` UNIQUE (`industry_name`) -- 중복 등록 방지
) ENGINE=InnoDB;

-- 02. job_major 
CREATE TABLE IF NOT EXISTS `job_major` (
    `major_category_id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY, -- 직무 대분류 번호
    `major_category` VARCHAR(50) NOT NULL, -- 직무 대분류명
    CONSTRAINT `uq_job_major_1` UNIQUE (`major_category`) -- 중복 등록 방지
) ENGINE=InnoDB;

-- 03. skill_category 
CREATE TABLE IF NOT EXISTS `skill_category` (
    `skill_category_id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY, -- 역량 분류 번호
    `skill_category` VARCHAR(80) NOT NULL, -- 역량 분류명
    CONSTRAINT `uq_skill_category_1` UNIQUE (`skill_category`) -- 중복 등록 방지
) ENGINE=InnoDB;

-- 04. location 
CREATE TABLE IF NOT EXISTS `location` (
    `location_id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY, -- 지역 고유번호
    `city` VARCHAR(30) NOT NULL, -- 특별시, 광역시, 도
    `district` VARCHAR(50) NOT NULL, -- 시·군·구, 미확인 또는 해당 없음
    CONSTRAINT `uq_location_1` UNIQUE (`city`, `district`) -- 중복 등록 방지
) ENGINE=InnoDB;

-- 05. platform 
CREATE TABLE IF NOT EXISTS `platform` (
    `platform_id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY, -- 플랫폼 고유번호
    `platform_name` VARCHAR(80) NOT NULL, -- 플랫폼명
    `homepage_url` VARCHAR(700) NULL, -- 플랫폼 홈페이지
    CONSTRAINT `uq_platform_1` UNIQUE (`platform_name`) -- 중복 등록 방지
) ENGINE=InnoDB;

-- 06. company 
CREATE TABLE IF NOT EXISTS `company` (
    `company_id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY, -- 기업 고유번호
    `company_name` VARCHAR(100) NOT NULL, -- 기업명
    `industry_id` INT NOT NULL, -- 산업군 고유번호
    `company_size` ENUM('대기업', '중견기업', '중소기업', '공공기관', '기타', '미확인') NOT NULL, -- 기업 규모
    `headquarters_location_id` INT NOT NULL, -- 본사 소재지 번호
    CONSTRAINT `fk_company_industry_id`
        FOREIGN KEY (`industry_id`) REFERENCES `industry` (`industry_id`) ON DELETE RESTRICT ON UPDATE RESTRICT, -- industry 테이블 참조
    CONSTRAINT `fk_company_headquarters_location_id`
        FOREIGN KEY (`headquarters_location_id`) REFERENCES `location` (`location_id`) ON DELETE RESTRICT ON UPDATE RESTRICT -- location 테이블 참조
) ENGINE=InnoDB;

-- 07. job_category 
CREATE TABLE IF NOT EXISTS `job_category` (
    `category_id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY, -- 직무 고유번호
    `major_category_id` INT NOT NULL, -- 직무 대분류 번호
    `sub_category` VARCHAR(80) NOT NULL, -- 직무 소분류
    CONSTRAINT `uq_job_category_1` UNIQUE (`major_category_id`, `sub_category`), -- 중복 등록 방지
    CONSTRAINT `fk_job_category_major_category_id`
        FOREIGN KEY (`major_category_id`) REFERENCES `job_major` (`major_category_id`) ON DELETE RESTRICT ON UPDATE RESTRICT -- job_major 테이블 참조
) ENGINE=InnoDB;

-- 08. skill 
CREATE TABLE IF NOT EXISTS `skill` (
    `skill_id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY, -- 역량 고유번호
    `skill_name` VARCHAR(100) NOT NULL, -- 역량명
    `skill_category_id` INT NOT NULL, -- 역량 분류 번호
    CONSTRAINT `uq_skill_1` UNIQUE (`skill_name`), -- 중복 등록 방지
    CONSTRAINT `fk_skill_skill_category_id`
        FOREIGN KEY (`skill_category_id`) REFERENCES `skill_category` (`skill_category_id`) ON DELETE RESTRICT ON UPDATE RESTRICT -- skill_category 테이블 참조
) ENGINE=InnoDB;

-- 09. job_posting 
CREATE TABLE IF NOT EXISTS `job_posting` (
    `posting_id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY, -- 공고 고유번호
    `company_id` INT NOT NULL, -- 모집 기업 번호
    `category_id` INT NOT NULL, -- 모집 직무 번호
    `location_id` INT NULL, -- 근무 지역 번호
    `job_title` VARCHAR(200) NOT NULL, -- 채용공고 제목
    `employment_type` ENUM('정규직', '계약직', '인턴', '기타', '미확인') NOT NULL, -- 고용 형태
    `experience_type` ENUM('신입', '경력', '신입·경력', '무관', '미확인') NOT NULL, -- 요구 경력 유형
    `min_experience_years` DECIMAL(4,1) NULL, -- 최소 요구 경력 연수
    `posted_date` DATE NULL, -- 공고 게시일
    `deadline` DATE NULL, -- 공고 마감일
    `deadline_type` ENUM('기한 마감', '채용 시 마감', '상시 채용', '미확인') NOT NULL, -- 마감 유형
    `status` ENUM('모집 중', '모집 마감', '채용 완료', '확인 필요') NOT NULL DEFAULT '확인 필요', -- 모집 상태
    `status_checked_at` DATETIME NULL, -- 모집 상태 확인 일시
    CONSTRAINT `fk_job_posting_company_id`
        FOREIGN KEY (`company_id`) REFERENCES `company` (`company_id`) ON DELETE RESTRICT ON UPDATE RESTRICT, -- company 테이블 참조
    CONSTRAINT `fk_job_posting_category_id`
        FOREIGN KEY (`category_id`) REFERENCES `job_category` (`category_id`) ON DELETE RESTRICT ON UPDATE RESTRICT, -- job_category 테이블 참조
    CONSTRAINT `fk_job_posting_location_id`
        FOREIGN KEY (`location_id`) REFERENCES `location` (`location_id`) ON DELETE RESTRICT ON UPDATE RESTRICT, -- location 테이블 참조
    CONSTRAINT `ck_job_posting_nonnegative_exp` CHECK (min_experience_years IS NULL OR min_experience_years >= 0), -- 값의 일관성 검사
    CONSTRAINT `ck_job_posting_date_order` CHECK (deadline IS NULL OR posted_date IS NULL OR deadline >= posted_date), -- 값의 일관성 검사
    CONSTRAINT `ck_job_posting_deadline_type` CHECK ((deadline_type = '기한 마감' AND deadline IS NOT NULL) OR (deadline_type <> '기한 마감' AND deadline IS NULL)), -- 값의 일관성 검사
    INDEX `idx_job_posting_1` (`status`, `deadline`), -- 조회 성능을 위한 인덱스
    INDEX `idx_job_posting_2` (`posted_date`) -- 조회 성능을 위한 인덱스
) ENGINE=InnoDB;

-- 10. user 
CREATE TABLE IF NOT EXISTS `user` (
    `user_id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY, -- 이용자 고유번호
    `user_name` VARCHAR(60) NOT NULL, -- 이용자 이름
    `email` VARCHAR(254) NOT NULL, -- 이메일
    `preferred_category_id` INT NULL, -- 희망 직무 번호
    `preferred_location_id` INT NULL, -- 희망 근무 지역 번호
    `preferred_employment_type` ENUM('정규직', '계약직', '인턴', '기타', '미확인') NULL, -- 희망 고용 형태
    CONSTRAINT `uq_user_1` UNIQUE (`email`), -- 중복 등록 방지
    CONSTRAINT `fk_user_preferred_category_id`
        FOREIGN KEY (`preferred_category_id`) REFERENCES `job_category` (`category_id`) ON DELETE RESTRICT ON UPDATE RESTRICT, -- job_category 테이블 참조
    CONSTRAINT `fk_user_preferred_location_id`
        FOREIGN KEY (`preferred_location_id`) REFERENCES `location` (`location_id`) ON DELETE RESTRICT ON UPDATE RESTRICT -- location 테이블 참조
) ENGINE=InnoDB;

-- 11. posting_source 
CREATE TABLE IF NOT EXISTS `posting_source` (
    `source_id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY, -- 출처 고유번호
    `posting_id` INT NOT NULL, -- 채용공고 번호
    `platform_id` INT NOT NULL, -- 플랫폼 번호
    `posting_url` VARCHAR(700) NOT NULL, -- 채용공고 원문 URL
    `collected_date` DATE NOT NULL, -- 최초 수집일
    `last_checked_at` DATETIME NOT NULL, -- 최종 확인 일시
    CONSTRAINT `uq_posting_source_1` UNIQUE (`posting_url`), -- 중복 등록 방지
    CONSTRAINT `fk_posting_source_posting_id`
        FOREIGN KEY (`posting_id`) REFERENCES `job_posting` (`posting_id`) ON DELETE RESTRICT ON UPDATE RESTRICT, -- job_posting 테이블 참조
    CONSTRAINT `fk_posting_source_platform_id`
        FOREIGN KEY (`platform_id`) REFERENCES `platform` (`platform_id`) ON DELETE RESTRICT ON UPDATE RESTRICT, -- platform 테이블 참조
    CONSTRAINT `ck_posting_source_check_date` CHECK (DATE(last_checked_at) >= collected_date), -- 값의 일관성 검사
    INDEX `idx_posting_source_1` (`platform_id`, `posting_id`) -- 조회 성능을 위한 인덱스
) ENGINE=InnoDB;

-- 12. qualification 
CREATE TABLE IF NOT EXISTS `qualification` (
    `qualification_id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY, -- 자격요건 고유번호
    `posting_id` INT NOT NULL, -- 채용공고 번호
    `qualification_type` ENUM('업무', '지원 자격', '필수', '우대') NOT NULL, -- 업무, 지원 자격, 필수, 우대 (중복되지 않는 추가 원문만 저장)
    `content` TEXT NOT NULL, -- 세부 내용
    CONSTRAINT `fk_qualification_posting_id`
        FOREIGN KEY (`posting_id`) REFERENCES `job_posting` (`posting_id`) ON DELETE RESTRICT ON UPDATE RESTRICT -- job_posting 테이블 참조
) ENGINE=InnoDB;

-- 13. posting_skill 
CREATE TABLE IF NOT EXISTS `posting_skill` (
    `posting_skill_id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY, -- 공고별 역량 고유번호
    `posting_id` INT NOT NULL, -- 채용공고 번호
    `skill_id` INT NOT NULL, -- 요구 역량 번호
    `requirement_type` ENUM('필수', '우대') NOT NULL, -- 필수, 우대 구분
    CONSTRAINT `uq_posting_skill_1` UNIQUE (`posting_id`, `skill_id`), -- 중복 등록 방지
    CONSTRAINT `fk_posting_skill_posting_id`
        FOREIGN KEY (`posting_id`) REFERENCES `job_posting` (`posting_id`) ON DELETE RESTRICT ON UPDATE RESTRICT, -- job_posting 테이블 참조
    CONSTRAINT `fk_posting_skill_skill_id`
        FOREIGN KEY (`skill_id`) REFERENCES `skill` (`skill_id`) ON DELETE RESTRICT ON UPDATE RESTRICT, -- skill 테이블 참조
    INDEX `idx_posting_skill_1` (`skill_id`, `requirement_type`) -- 조회 성능을 위한 인덱스
) ENGINE=InnoDB;

-- 14. bookmark 
CREATE TABLE IF NOT EXISTS `bookmark` (
    `bookmark_id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY, -- 관심 공고 고유번호
    `user_id` INT NOT NULL, -- 이용자 번호
    `posting_id` INT NOT NULL, -- 채용공고 번호
    `saved_at` DATETIME NOT NULL, -- 저장 일시
    CONSTRAINT `uq_bookmark_1` UNIQUE (`user_id`, `posting_id`), -- 중복 등록 방지
    CONSTRAINT `fk_bookmark_user_id`
        FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`) ON DELETE RESTRICT ON UPDATE RESTRICT, -- user 테이블 참조
    CONSTRAINT `fk_bookmark_posting_id`
        FOREIGN KEY (`posting_id`) REFERENCES `job_posting` (`posting_id`) ON DELETE RESTRICT ON UPDATE RESTRICT -- job_posting 테이블 참조
) ENGINE=InnoDB;

-- 15. application 
CREATE TABLE IF NOT EXISTS `application` (
    `application_id` INT NOT NULL AUTO_INCREMENT PRIMARY KEY, -- 지원 고유번호
    `user_id` INT NOT NULL, -- 이용자 번호
    `posting_id` INT NOT NULL, -- 채용공고 번호
    `applied_date` DATE NULL, -- 지원일
    `application_status` ENUM('지원 예정', '서류 제출', '서류 합격', '면접', '최종 합격', '불합격', '지원 철회') NOT NULL, -- 현재 지원 상태
    `updated_at` DATETIME NOT NULL, -- 최종 수정 일시
    `memo` TEXT NULL, -- 특이사항 및 메모
    CONSTRAINT `uq_application_1` UNIQUE (`user_id`, `posting_id`), -- 중복 등록 방지
    CONSTRAINT `fk_application_user_id`
        FOREIGN KEY (`user_id`) REFERENCES `user` (`user_id`) ON DELETE RESTRICT ON UPDATE RESTRICT, -- user 테이블 참조
    CONSTRAINT `fk_application_posting_id`
        FOREIGN KEY (`posting_id`) REFERENCES `job_posting` (`posting_id`) ON DELETE RESTRICT ON UPDATE RESTRICT, -- job_posting 테이블 참조
    CONSTRAINT `ck_application_update_date` CHECK (applied_date IS NULL OR DATE(updated_at) >= applied_date), -- 값의 일관성 검사
    CONSTRAINT `ck_application_planned_date` CHECK ((application_status = '지원 예정' AND applied_date IS NULL) OR (application_status <> '지원 예정')), -- 값의 일관성 검사
    INDEX `idx_application_1` (`application_status`) -- 조회 성능을 위한 인덱스
) ENGINE=InnoDB;

SHOW TABLES;


USE recruitment_3nf_db;
-- Additive schema only. Existing 15 tables are not altered.
CREATE TABLE IF NOT EXISTS raw_job_posting (
 external_id BIGINT PRIMARY KEY,
 collected_at_kst DATETIME(3) NOT NULL,
 raw_data JSON NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS alio_institution (
 institution_code VARCHAR(20) PRIMARY KEY,
 standard_code VARCHAR(20) NOT NULL,
 institution_name VARCHAR(150) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS alio_posting (
 external_id BIGINT PRIMARY KEY,
 institution_code VARCHAR(20) NOT NULL,
 job_title VARCHAR(300) NOT NULL,
 experience_type VARCHAR(30) NOT NULL,
 headcount INT NOT NULL,
 start_date DATE NOT NULL,
 end_date DATE NOT NULL,
 ongoing_yn CHAR(1) NOT NULL,
 replacement_yn CHAR(1) NOT NULL,
 source_url VARCHAR(700) NOT NULL,
 CONSTRAINT fk_alio_posting_raw FOREIGN KEY (external_id) REFERENCES raw_job_posting(external_id),
 CONSTRAINT fk_alio_posting_inst FOREIGN KEY (institution_code) REFERENCES alio_institution(institution_code),
 INDEX idx_alio_dates(start_date,end_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS alio_code (
 code_type VARCHAR(20) NOT NULL,
 code VARCHAR(20) NOT NULL,
 code_name VARCHAR(100) NOT NULL,
 PRIMARY KEY(code_type,code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS alio_posting_code (
 external_id BIGINT NOT NULL,
 code_type VARCHAR(20) NOT NULL,
 code VARCHAR(20) NOT NULL,
 PRIMARY KEY(external_id,code_type,code),
 CONSTRAINT fk_alio_pc_post FOREIGN KEY(external_id) REFERENCES alio_posting(external_id),
 CONSTRAINT fk_alio_pc_code FOREIGN KEY(code_type,code) REFERENCES alio_code(code_type,code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS alio_review_candidate (
 external_id BIGINT NOT NULL,
 target_group VARCHAR(10) NOT NULL,
 evidence_field VARCHAR(40) NOT NULL,
 evidence_text VARCHAR(300) NOT NULL,
 review_status VARCHAR(20) NOT NULL DEFAULT 'CANDIDATE',
 PRIMARY KEY(external_id,target_group),
 CONSTRAINT fk_alio_candidate_post FOREIGN KEY(external_id) REFERENCES alio_posting(external_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
-- Read-only combined search view. No personal records or qualification text exposed.
CREATE OR REPLACE VIEW v_career_postings AS
 SELECT CONCAT('SAMPLE:',jp.posting_id) AS posting_key, 'SAMPLE' AS data_type,
 c.company_name AS employer_name,jp.job_title,jp.posted_date AS start_date,jp.deadline AS end_date,
 CAST(jp.experience_type AS CHAR) AS experience_type, CAST(jp.status AS CHAR) AS source_status
 FROM job_posting jp JOIN company c ON c.company_id=jp.company_id
 UNION ALL
 SELECT CONCAT('ALIO:',p.external_id),'REAL',i.institution_name,p.job_title,p.start_date,p.end_date,
 p.experience_type,p.ongoing_yn FROM alio_posting p JOIN alio_institution i ON i.institution_code=p.institution_code;

SHOW TABLES;
