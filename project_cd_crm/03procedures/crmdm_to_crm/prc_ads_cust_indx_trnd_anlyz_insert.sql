CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_cust_indx_trnd_anlyz_insert"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /* -- 作业名称: 客户指标趋势分析 ADS_CUST_INDX_TRND_ANLYZ表数据插入CRM库
  -- 作业编号: PRC_ADS_CUST_INDX_TRND_ANLYZ_INSERT
  -- 处理周期: 每日
  -- 来源表: ADS_CUST_INDX_TRND_ANLYZ
  -- 目标表: CUST_INDX_TRND_ANLYZ_B
  -- 数据处理: 全量
  -- AUTHOR: 张方涛
  -- CREATE_DATE: 20260827
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC   VARCHAR(100) := '客户指标趋势分析ADS_CUST_INDX_TRND_ANLYZ表数据插入CRM库';
  V_PRC_NAME   VARCHAR(64)  := 'PRC_ADS_CUST_INDX_TRND_ANLYZ_INSERT';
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
  -- 1. 第1步：清空CRM库客户指标趋势分析数据
  ------------------------------------------------------------------
  V_NO_ID    := '1';
  V_BGN_DATE := SYSDATE;
  EXECUTE IMMEDIATE 'TRUNCATE TABLE CRM.CUST_INDX_TRND_ANLYZ_B';

  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第1步：清空CRM库客户指标趋势分析数据';
  V_LOG_FLG   := OUTCDE;
  SYS_PRC_STEP_LOGS(V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG, V_LOG_BUTTON);
  COMMIT;

  ------------------------------------------------------------------
  -- 2. CRMDM库客户指标趋势分析数据插入CRM库
  ------------------------------------------------------------------
  V_NO_ID    := '2';
  V_BGN_DATE := SYSDATE;
  INSERT INTO CRM.CUST_INDX_TRND_ANLYZ_B
    (PERSN_LEGAL_BK_CODE,-- 法人行号
     CUST_ID,-- 客户编号
     INDX_CODE,-- 指标编号
     VALUE_01,-- 当前值
     VALUE_02,-- 前1个月末值
     VALUE_03,-- 前2个月末值
     VALUE_04,-- 前3个月末值
     VALUE_05,-- 前4个月末值
     VALUE_06,-- 前5个月末值
     VALUE_07,-- 前6个月末值
     VALUE_08,-- 前7个月末值
     VALUE_09,-- 前8个月末值
     VALUE_10,-- 前9个月末值
     VALUE_11,-- 前10个月末值
     VALUE_12,-- 前11个月末值
     VALUE_13,-- 前12个月末值
     DATA_DATE -- 数据日期
    )
    SELECT PERSN_LEGAL_BK_CODE,-- 法人行号
       CUST_ID,-- 客户编号
       INDX_CODE,-- 指标编号
       VALUE_01,-- 当前值
       VALUE_02,-- 前1个月末值
       VALUE_03,-- 前2个月末值
       VALUE_04,-- 前3个月末值
       VALUE_05,-- 前4个月末值
       VALUE_06,-- 前5个月末值
       VALUE_07,-- 前6个月末值
       VALUE_08,-- 前7个月末值
       VALUE_09,-- 前8个月末值
       VALUE_10,-- 前9个月末值
       VALUE_11,-- 前10个月末值
       VALUE_12,-- 前11个月末值
       VALUE_13,-- 前12个月末值
       DATA_DATE -- 数据日期
      FROM ADS_CUST_INDX_TRND_ANLYZ A;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第2步：CRMDM库客户指标趋势分析数据插入CRM库';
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