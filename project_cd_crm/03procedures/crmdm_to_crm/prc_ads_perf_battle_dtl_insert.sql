CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_perf_battle_dtl_insert"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /* -- 作业名称: 业绩战报明细表 ADS_PERF_BATTLE_DTL表数据插入CRM库
  -- 作业编号: PRC_ADS_PERF_BATTLE_DTL_INSERT
  -- 处理周期: 每日
  -- 来源表: ADS_PERF_BATTLE_DTL
  -- 目标表: PERF_BATTLE_DTL
  -- 数据处理: 增量
  -- AUTHOR: 张方涛
  -- CREATE_DATE: 20260827
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC   VARCHAR(100) := '业绩战报明细表ADS_PERF_BATTLE_DTL表数据插入CRM库';
  V_PRC_NAME   VARCHAR(64)  := 'PRC_ADS_PERF_BATTLE_DTL_INSERT';
  V_LOG_MSG    VARCHAR(4000);
  V_LOG_FLG    INTEGER;
  V_LOG_BUTTON INTEGER := 1;
  V_NO_ID      VARCHAR(10);
  V_BGN_DATE   DATE;
  V_END_DATE   DATE;
  V_DURA_DATE  INTEGER;
  V_CURR_DATE  DATE;

BEGIN

  IF V_SYSDAT IS NULL OR NOT REGEXP_LIKE(V_SYSDAT, '^[0-9]{8}$') THEN
    RAISE_APPLICATION_ERROR(-20001, 'V_SYSDAT必须为YYYYMMDD格式');
  END IF;

  V_CURR_DATE := TO_DATE(V_SYSDAT, 'YYYYMMDD');

  ------------------------------------------------------------------
  -- 1. 第1步：删除CRM库业绩战报明细表当日数据
  ------------------------------------------------------------------
  V_NO_ID    := '1';
  V_BGN_DATE := SYSDATE;
  DELETE FROM CRM.PERF_BATTLE_DTL WHERE DATA_DATE = V_SYSDAT;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第1步：删除CRM库业绩战报明细表当日数据';
  V_LOG_FLG   := OUTCDE;
  SYS_PRC_STEP_LOGS(V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG, V_LOG_BUTTON);
  COMMIT;

  ------------------------------------------------------------------
  -- 2. CRMDM库业绩战报明细表数据插入CRM库
  ------------------------------------------------------------------
  V_NO_ID    := '2';
  V_BGN_DATE := SYSDATE;
  INSERT INTO CRM.PERF_BATTLE_DTL
    (DATA_DATE,-- 数据日期
     PERSN_LEGAL_BK_CODE,-- 法人行号
     CUST_ID,-- 客户编号
     CUST_NAME,-- 客户名称
     ORG_ID,-- 管户机构
     POST_ID,-- 管户经理
     DEPO_SALE_AMT,-- 存款销量
     FIN_SALE_AMT,-- 理财销量
     INSUR_SALE_AMT,-- 保险销量
     LOAN_SALE_AMT-- 贷款销量
    )
    SELECT DATA_DATE,-- 数据日期
       PERSN_LEGAL_BK_CODE,-- 法人行号
       CUST_ID,-- 客户编号
       CUST_NAME,-- 客户名称
       ORG_ID,-- 管户机构
       POST_ID,-- 管户经理
       DEPO_SALE_AMT,-- 存款销量
       FIN_SALE_AMT,-- 理财销量
       INSUR_SALE_AMT,-- 保险销量
       LOAN_SALE_AMT-- 贷款销量
      FROM ADS_PERF_BATTLE_DTL A;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第2步：CRMDM库业绩战报明细表数据插入CRM库';
  V_LOG_FLG   := OUTCDE;
  SYS_PRC_STEP_LOGS(V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG, V_LOG_BUTTON);
  COMMIT;

EXCEPTION
  WHEN OTHERS THEN
    OUTCDE := -1;
    ROLLBACK;
    V_END_DATE  := SYSDATE;
    V_DURA_DATE := CASE
                     WHEN V_BGN_DATE IS NULL OR V_END_DATE IS NULL THEN
                      NULL
                     ELSE
                      TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60)
                   END;
    V_LOG_MSG   := SUBSTR(SQLERRM, 1, 1000);
    V_LOG_FLG   := OUTCDE;

    SYS_PRC_STEP_LOGS(V_SYSDAT,
                      V_PRC_NAME,
                      V_PRC_DESC,
                      V_NO_ID,
                      V_BGN_DATE,
                      V_END_DATE,
                      V_DURA_DATE,
                      V_LOG_MSG,
                      V_LOG_FLG,
                      V_LOG_BUTTON);
    RAISE;
END