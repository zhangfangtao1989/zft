CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_stat_indx_data_insert"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /* -- 作业名称: 指标数据统计 ADS_STAT_INDX_DATA表数据插入CRM库
  -- 作业编号: PRC_ADS_STAT_INDX_DATA_INSERT
  -- 处理周期: 每日
  -- 来源表: ADS_STAT_INDX_DATA
  -- 目标表: STAT_INDX_DATA
  -- 数据处理: 增量
  -- AUTHOR: 张方涛
  -- CREATE_DATE: 20260827
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC   VARCHAR(100) := '指标数据统计ADS_STAT_INDX_DATA表数据插入CRM库';
  V_PRC_NAME   VARCHAR(64)  := 'PRC_ADS_STAT_INDX_DATA_INSERT';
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
  -- 1. 第1步：删除CRM库指标数据统计当日数据
  ------------------------------------------------------------------
  V_NO_ID    := '1';
  V_BGN_DATE := SYSDATE;
  DELETE FROM CRM.STAT_INDX_DATA WHERE DATA_DATE = V_SYSDAT;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第1步：删除CRM库指标数据统计当日数据';
  V_LOG_FLG   := OUTCDE;
  SYS_PRC_STEP_LOGS(V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG, V_LOG_BUTTON);
  COMMIT;

  ------------------------------------------------------------------
  -- 2. CRMDM库指标数据统计数据插入CRM库
  ------------------------------------------------------------------
  V_NO_ID    := '2';
  V_BGN_DATE := SYSDATE;
  INSERT INTO CRM.STAT_INDX_DATA
    (INDX_CODE,-- 指标编码
     DATA_BLNG,-- 数据归属
     STATIS_DIM,-- 统计维度
     STATIS_CALIB,-- 统计口径
     CURNT_VAL,-- 本期值
     TERM_LAST_VAL,-- 上期值
     MTH_END_VAL,-- 月末值
     YR_BGN_VAL,-- 年初值
     DATA_DATE,-- 数据日期
     PERSN_LEGAL_BK_CODE -- 法人行号
    )
    SELECT INDX_CODE,-- 指标编码
       DATA_BLNG,-- 数据归属
       STATIS_DIM,-- 统计维度
       STATIS_CALIB,-- 统计口径
       CURNT_VAL,-- 本期值
       TERM_LAST_VAL,-- 上期值
       MTH_END_VAL,-- 月末值
       YR_BGN_VAL,-- 年初值
       DATA_DATE,-- 数据日期
       PERSN_LEGAL_BK_CODE -- 法人行号
      FROM ADS_STAT_INDX_DATA A;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第2步：CRMDM库指标数据统计数据插入CRM库';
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