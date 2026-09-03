CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_prdkt_info_zb_insert"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /* -- 作业名称: 存款产品属性表 DWD_PRDKT_INFO_ZB表数据插入CRM库
  -- 作业编号: PRC_ADS_PRDKT_INFO_ZB_INSERT
  -- 处理周期: 每日
  -- 来源表: DWD_PRDKT_INFO_ZB
  -- 目标表: PRDKT_INFO_ZB_B
  -- 数据处理: 全量
  -- AUTHOR: 张方涛
  -- CREATE_DATE: 20260827
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC   VARCHAR(100) := '存款产品属性表DWD_PRDKT_INFO_ZB表数据插入CRM库';
  V_PRC_NAME   VARCHAR(64)  := 'PRC_ADS_PRDKT_INFO_ZB_INSERT';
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
  -- 1. 第1步：清空CRM库存款产品属性表数据
  ------------------------------------------------------------------
  V_NO_ID    := '1';
  V_BGN_DATE := SYSDATE;
  EXECUTE IMMEDIATE 'TRUNCATE TABLE CRM.PRDKT_INFO_ZB_B';

  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第1步：清空CRM库存款产品属性表数据';
  V_LOG_FLG   := OUTCDE;
  SYS_PRC_STEP_LOGS(V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG, V_LOG_BUTTON);
  COMMIT;

  ------------------------------------------------------------------
  -- 2. CRMDM库存款产品属性表数据插入CRM库
  ------------------------------------------------------------------
  V_NO_ID    := '2';
  V_BGN_DATE := SYSDATE;
  INSERT INTO CRM.PRDKT_INFO_ZB_B
    (PERSN_LEGAL_BK_CODE,-- 法人行号
     DATA_DATE,-- 数据日期
     PRDKT_ID,-- 产品编号
     PRDKT_TERM,-- 存期
     PRDKT_CCY,-- 币种
     PRDKT_RATE,-- 实际利率
     PRDKT_LIMIT_AMT,-- 起存金额
     IS_SELL -- 是否在售
    )
    SELECT PERSN_LEGAL_BK_CODE,-- 法人行号
       DATA_DATE,-- 数据日期
       PRDKT_ID,-- 产品编号
       PRDKT_TERM,-- 存期
       PRDKT_CCY,-- 币种
       PRDKT_RATE,-- 实际利率
       PRDKT_LIMIT_AMT,-- 起存金额
       IS_SELL -- 是否在售
      FROM DWD_PRDKT_INFO_ZB A;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第2步：CRMDM库存款产品属性表数据插入CRM库';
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