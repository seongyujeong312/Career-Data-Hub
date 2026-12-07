USE recruitment_3nf_db;
SELECT '01. 실제 공고 ID 중복' AS check_item, COUNT(*) - COUNT(DISTINCT external_id) AS error_count FROM alio_posting
UNION ALL SELECT '02. 원본 데이터 연결 오류', COUNT(*) FROM alio_posting p LEFT JOIN raw_job_posting r ON p.external_id=r.external_id WHERE r.external_id IS NULL
UNION ALL SELECT '03. 정제되지 않은 원본 데이터', COUNT(*) FROM raw_job_posting r LEFT JOIN alio_posting p ON r.external_id=p.external_id WHERE p.external_id IS NULL
UNION ALL SELECT '04. 공공기관 연결 오류', COUNT(*) FROM alio_posting p LEFT JOIN alio_institution i ON p.institution_code=i.institution_code WHERE i.institution_code IS NULL
UNION ALL SELECT '05. 채용공고 연결 오류', COUNT(*) FROM alio_posting_code pc LEFT JOIN alio_posting p ON pc.external_id=p.external_id WHERE p.external_id IS NULL
UNION ALL SELECT '06. 분류 코드 연결 오류', COUNT(*) FROM alio_posting_code pc LEFT JOIN alio_code c ON pc.code_type=c.code_type AND pc.code=c.code WHERE c.code IS NULL
UNION ALL SELECT '07. 채용공고 날짜 오류', COUNT(*) FROM alio_posting WHERE end_date < start_date
UNION ALL SELECT '08. 직무 검토 후보 연결 오류', COUNT(*) FROM alio_review_candidate rc LEFT JOIN alio_posting p ON rc.external_id=p.external_id WHERE p.external_id IS NULL
ORDER BY check_item;
