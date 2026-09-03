CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_cust_new_cust_statis_insert"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /* -- 作业名称: 新客经营统计表 ADS_CUST_NEW_CUST_STATIS表数据插入CRM库
  -- 作业编号: PRC_ADS_CUST_NEW_CUST_STATIS_INSERT
  -- 处理周期: 每日
  -- 来源表: ADS_CUST_NEW_CUST_STATIS
  -- 目标表: CUST_NEW_CUST_STATIS
  -- 数据处理: 增量
  -- AUTHOR: 张方涛
  -- CREATE_DATE: 20260827
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC   VARCHAR(100) := '新客经营统计表ADS_CUST_NEW_CUST_STATIS表数据插入CRM库';
  V_PRC_NAME   VARCHAR(64)  := 'PRC_ADS_CUST_NEW_CUST_STATIS_INSERT';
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
  -- 1. 第1步：删除CRM库新客经营统计表当日数据
  ------------------------------------------------------------------
  V_NO_ID    := '1';
  V_BGN_DATE := SYSDATE;
  DELETE FROM CRM.CUST_NEW_CUST_STATIS WHERE DATA_DATE = V_SYSDAT;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第1步：删除CRM库新客经营统计表当日数据';
  V_LOG_FLG   := OUTCDE;
  SYS_PRC_STEP_LOGS(V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG, V_LOG_BUTTON);
  COMMIT;

  ------------------------------------------------------------------
  -- 2. CRMDM库新客经营统计表数据插入CRM库
  ------------------------------------------------------------------
  V_NO_ID    := '2';
  V_BGN_DATE := SYSDATE;
  INSERT INTO CRM.CUST_NEW_CUST_STATIS
    (PERSN_LEGAL_BK_CODE,-- 法人行号
     DATA_DATE,-- 数据日期
     STATIS_OBJ,-- 统计对象
     STATIS_CYCLE,-- 统计周期(月/季/年)
     NEW_CUST_CYCLE,-- 新客周期
     NEW_CUST_CNT,-- 新客数
     CNTCT_CUST_CNT,-- 已接触客户
     ASSET_BAL_SEG1_CUST_CNT,-- 资产余额区间1客户数
     ASSET_BAL_SEG2_CUST_CNT,-- 资产余额区间2客户数
     ASSET_BAL_SEG3_CUST_CNT,-- 资产余额区间3客户数
     ASSET_BAL_SEG4_CUST_CNT,-- 资产余额区间4客户数
     ASSET_BAL_SEG5_CUST_CNT,-- 资产余额区间5客户数
     CNTCT_RATE,-- 接触率
     KYC_CUST_CNT,-- KYC客户
     COMP_RATE -- 完成率
    )
    SELECT PERSN_LEGAL_BK_CODE,-- 法人行号
       DATA_DATE,-- 数据日期
       STATIS_OBJ,-- 统计对象
       STATIS_CYCLE,-- 统计周期(月/季/年)
       NEW_CUST_CYCLE,-- 新客周期
       NEW_CUST_CNT,-- 新客数
       CNTCT_CUST_CNT,-- 已接触客户
       ASSET_BAL_SEG1_CUST_CNT,-- 资产余额区间1客户数
       ASSET_BAL_SEG2_CUST_CNT,-- 资产余额区间2客户数
       ASSET_BAL_SEG3_CUST_CNT,-- 资产余额区间3客户数
       ASSET_BAL_SEG4_CUST_CNT,-- 资产余额区间4客户数
       ASSET_BAL_SEG5_CUST_CNT,-- 资产余额区间5客户数
       CNTCT_RATE,-- 接触率
       KYC_CUST_CNT,-- KYC客户
       COMP_RATE -- 完成率
      FROM ADS_CUST_NEW_CUST_STATIS A;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第2步：CRMDM库新客经营统计表数据插入CRM库';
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