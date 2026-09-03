CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_cust_deadline_rmnd_statis_insert"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /* -- 作业名称: 到期承接统计表 ADS_CUST_DEADLINE_RMND_STATIS表数据插入CRM库
  -- 作业编号: PRC_ADS_CUST_DEADLINE_RMND_STATIS_INSERT
  -- 处理周期: 每日
  -- 来源表: ADS_CUST_DEADLINE_RMND_STATIS
  -- 目标表: CUST_DEADLINE_RMND_STATIS
  -- 数据处理: 增量
  -- AUTHOR: 张方涛
  -- CREATE_DATE: 20260827
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC   VARCHAR(100) := '到期承接统计表ADS_CUST_DEADLINE_RMND_STATIS表数据插入CRM库';
  V_PRC_NAME   VARCHAR(64)  := 'PRC_ADS_CUST_DEADLINE_RMND_STATIS_INSERT';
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
  -- 1. 第1步：删除CRM库到期承接统计表当日数据
  ------------------------------------------------------------------
  V_NO_ID    := '1';
  V_BGN_DATE := SYSDATE;
  DELETE FROM CRM.CUST_DEADLINE_RMND_STATIS WHERE DATA_DATE = V_SYSDAT;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第1步：删除CRM库到期承接统计表当日数据';
  V_LOG_FLG   := OUTCDE;
  SYS_PRC_STEP_LOGS(V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG, V_LOG_BUTTON);
  COMMIT;

  ------------------------------------------------------------------
  -- 2. CRMDM库到期承接统计表数据插入CRM库
  ------------------------------------------------------------------
  V_NO_ID    := '2';
  V_BGN_DATE := SYSDATE;
  INSERT INTO CRM.CUST_DEADLINE_RMND_STATIS
    (PERSN_LEGAL_BK_CODE,-- 法人行号
     DATA_DATE,-- 数据日期
     STATIS_OBJ,-- 统计对象
     STATIS_CYCLE,-- 统计周期
     STATIS_TYP,-- 承接类型0-全部1-存款2-理财
     EXPR_CUST_CNT,-- 已到期客户数
     TTL_EXPR_CUST_CNT,-- 总到期客户数
     EXPR_AMT,-- 已到期金额
     TTL_EXPR_AMT,-- 总到期金额
     CUST_UNDTAKE_RATE,-- 客户承接率
     ASSET_KEEP_RATE,-- 资产留存率
     ASSET_UNDTAKE_RATE,-- 资产承接率
     DEPO_TO_FIN_CONVRS_RATE,-- 存款转理财转化率
     INSUR_CONVRS_RATE,-- 保险转化率
     FIN_TO_DEPO_CONVRS_RATE -- 理财转存款转化率
    )
    SELECT PERSN_LEGAL_BK_CODE,-- 法人行号
       DATA_DATE,-- 数据日期
       STATIS_OBJ,-- 统计对象
       STATIS_CYCLE,-- 统计周期
       STATIS_TYP,-- 承接类型0-全部1-存款2-理财
       EXPR_CUST_CNT,-- 已到期客户数
       TTL_EXPR_CUST_CNT,-- 总到期客户数
       EXPR_AMT,-- 已到期金额
       TTL_EXPR_AMT,-- 总到期金额
       CUST_UNDTAKE_RATE,-- 客户承接率
       ASSET_KEEP_RATE,-- 资产留存率
       ASSET_UNDTAKE_RATE,-- 资产承接率
       DEPO_TO_FIN_CONVRS_RATE,-- 存款转理财转化率
       INSUR_CONVRS_RATE,-- 保险转化率
       FIN_TO_DEPO_CONVRS_RATE -- 理财转存款转化率
      FROM ADS_CUST_DEADLINE_RMND_STATIS A;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第2步：CRMDM库到期承接统计表数据插入CRM库';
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