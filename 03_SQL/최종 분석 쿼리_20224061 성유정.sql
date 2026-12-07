-- Career Data Hub / 2026-12-04 수집 스냅샷 / SELECT 전용
-- TiDB에서 각 SELECT를 개별 실행하고 결과 캡처. CSV 재계산 결과와 대조.
USE recruitment_3nf_db;

-- Q01. 직무군별 공고 수는?
SELECT c.code_name AS category, COUNT(DISTINCT pc.external_id) AS posting_count,
       ROUND(100.0 * COUNT(DISTINCT pc.external_id) / (SELECT COUNT(*) FROM alio_posting), 1) AS pct_of_postings
FROM alio_posting_code pc JOIN alio_code c
  ON pc.code_type=c.code_type AND pc.code=c.code
WHERE pc.code_type='NCS'
GROUP BY c.code, c.code_name
ORDER BY posting_count DESC, c.code_name;

-- Q02. 고용 형태별 공고 분포는?
SELECT c.code_name AS category, COUNT(DISTINCT pc.external_id) AS posting_count,
       ROUND(100.0 * COUNT(DISTINCT pc.external_id) / (SELECT COUNT(*) FROM alio_posting), 1) AS pct_of_postings
FROM alio_posting_code pc JOIN alio_code c
  ON pc.code_type=c.code_type AND pc.code=c.code
WHERE pc.code_type='HIRE'
GROUP BY c.code, c.code_name
ORDER BY posting_count DESC, c.code_name;

-- Q03. 공고가 많은 기관은?
SELECT i.institution_name, COUNT(*) AS posting_count FROM alio_posting p JOIN alio_institution i ON p.institution_code=i.institution_code GROUP BY i.institution_code,i.institution_name ORDER BY posting_count DESC,i.institution_name LIMIT 10;

-- Q04. 지역별 공고 분포는?
SELECT c.code_name AS category, COUNT(DISTINCT pc.external_id) AS posting_count,
       ROUND(100.0 * COUNT(DISTINCT pc.external_id) / (SELECT COUNT(*) FROM alio_posting), 1) AS pct_of_postings
FROM alio_posting_code pc JOIN alio_code c
  ON pc.code_type=c.code_type AND pc.code=c.code
WHERE pc.code_type='REGION'
GROUP BY c.code, c.code_name
ORDER BY posting_count DESC, c.code_name;

-- Q05. 접수 시작월별 공고 분포는?
SELECT SUBSTR(start_date,1,7) AS start_month, COUNT(*) AS posting_count FROM alio_posting GROUP BY SUBSTR(start_date,1,7) ORDER BY start_month;

-- Q06. 요구 경력별 공고 수는?
SELECT experience_type, COUNT(*) AS posting_count, ROUND(100.0*COUNT(*)/(SELECT COUNT(*) FROM alio_posting),1) AS pct_of_postings FROM alio_posting GROUP BY experience_type ORDER BY posting_count DESC,experience_type;

-- Q07. 학력 조건별 공고 분포는?
SELECT c.code_name AS category, COUNT(DISTINCT pc.external_id) AS posting_count,
       ROUND(100.0 * COUNT(DISTINCT pc.external_id) / (SELECT COUNT(*) FROM alio_posting), 1) AS pct_of_postings
FROM alio_posting_code pc JOIN alio_code c
  ON pc.code_type=c.code_type AND pc.code=c.code
WHERE pc.code_type='EDUCATION'
GROUP BY c.code, c.code_name
ORDER BY posting_count DESC, c.code_name;

-- Q08. 신입 지원 가능 청년인턴 공고 수는?
SELECT COUNT(DISTINCT p.external_id) AS posting_count FROM alio_posting p JOIN alio_posting_code pc ON p.external_id=pc.external_id WHERE p.experience_type IN ('신입','신입+경력') AND pc.code_type='HIRE' AND pc.code IN ('R1060','R1070');

-- Q09. 수집일 기준 7일 이내 마감 공고는?
SELECT p.external_id,i.institution_name,p.job_title,p.end_date FROM alio_posting p JOIN alio_institution i ON p.institution_code=i.institution_code WHERE p.start_date <= '2026-12-04' AND p.end_date BETWEEN '2026-12-04' AND '2026-12-11' ORDER BY p.end_date,p.external_id;

-- Q10. HR·DATA 검토 후보 공고는?
SELECT rc.target_group,p.external_id,i.institution_name,p.job_title,rc.evidence_text,rc.review_status FROM alio_review_candidate rc JOIN alio_posting p ON rc.external_id=p.external_id JOIN alio_institution i ON p.institution_code=i.institution_code ORDER BY rc.target_group,p.external_id;