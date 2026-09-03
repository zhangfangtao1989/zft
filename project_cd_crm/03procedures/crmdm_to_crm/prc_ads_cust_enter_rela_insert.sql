CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_cust_enter_rela_insert"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /* -- 作业名称: 客户关系图谱 DWD_CUST_ENTER_RELA表数据插入CRM库
  -- 作业编号: PRC_ADS_CUST_ENTER_RELA_INSERT
  -- 处理周期: 每日
  -- 来源表: DWD_CUST_ENTER_RELA
  -- 目标表: CUST_ENTER_RELA_B
  -- 数据处理: 全量
  -- AUTHOR: 张方涛
  -- CREATE_DATE: 20260827
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC   VARCHAR(100) := '客户关系图谱DWD_CUST_ENTER_RELA表数据插入CRM库';
  V_PRC_NAME   VARCHAR(64)  := 'PRC_ADS_CUST_ENTER_RELA_INSERT';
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
  -- 1. 第1步：清空CRM库客户关系图谱数据
  ------------------------------------------------------------------
  V_NO_ID    := '1';
  V_BGN_DATE := SYSDATE;
  EXECUTE IMMEDIATE 'TRUNCATE TABLE CRM.CUST_ENTER_RELA_B';

  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第1步：清空CRM库客户关系图谱数据';
  V_LOG_FLG   := OUTCDE;
  SYS_PRC_STEP_LOGS(V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG, V_LOG_BUTTON);
  COMMIT;

  ------------------------------------------------------------------
  -- 2. CRMDM库客户关系图谱数据插入CRM库
  ------------------------------------------------------------------
  V_NO_ID    := '2';
  V_BGN_DATE := SYSDATE;
  INSERT INTO CRM.CUST_ENTER_RELA_B
    (PERSN_LEGAL_BK_CODE,-- 法人行号
     CUST_ID,-- 客户编号
     REL_TYP,-- 关系类型(2-资金往来 3-任职企业)
     REL_CUST_ID,-- 关联人客户编号
     REL_CUST_NAME,-- 关联人客户名称
     REL_VAL,-- 关联值
     BK_SELF_CUST_FLG,-- 是否我行客户(0-否 1-是)
     REL_INF -- 关系内容
    )
    SELECT PERSN_LEGAL_BK_CODE,-- 法人行号
       CUST_ID,-- 客户编号
       REL_TYP,-- 关系类型(2-资金往来 3-任职企业)
       REL_CUST_ID,-- 关联人客户编号
       REL_CUST_NAME,-- 关联人客户名称
       REL_VAL,-- 关联值
       BK_SELF_CUST_FLG,-- 是否我行客户(0-否 1-是)
       REL_INF -- 关系内容
      FROM DWD_CUST_ENTER_RELA A;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第2步：CRMDM库客户关系图谱数据插入CRM库';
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