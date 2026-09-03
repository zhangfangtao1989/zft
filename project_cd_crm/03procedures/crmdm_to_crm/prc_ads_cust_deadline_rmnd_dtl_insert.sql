CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_cust_deadline_rmnd_dtl_insert"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /* -- 作业名称: 到期承接明细表 ADS_CUST_DEADLINE_RMND_DTL表数据插入CRM库
  -- 作业编号: PRC_ADS_CUST_DEADLINE_RMND_DTL_INSERT
  -- 处理周期: 每日
  -- 来源表: ADS_CUST_DEADLINE_RMND_DTL
  -- 目标表: CUST_DEADLINE_RMND_DTL
  -- 数据处理: 增量
  -- AUTHOR: 张方涛
  -- CREATE_DATE: 20260827
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC   VARCHAR(100) := '到期承接明细表ADS_CUST_DEADLINE_RMND_DTL表数据插入CRM库';
  V_PRC_NAME   VARCHAR(64)  := 'PRC_ADS_CUST_DEADLINE_RMND_DTL_INSERT';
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
  -- 1. 第1步：删除CRM库到期承接明细表当日数据
  ------------------------------------------------------------------
  V_NO_ID    := '1';
  V_BGN_DATE := SYSDATE;
  DELETE FROM CRM.CUST_DEADLINE_RMND_DTL WHERE DATA_DATE = V_SYSDAT;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第1步：删除CRM库到期承接明细表当日数据';
  V_LOG_FLG   := OUTCDE;
  SYS_PRC_STEP_LOGS(V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG, V_LOG_BUTTON);
  COMMIT;

  ------------------------------------------------------------------
  -- 2. CRMDM库到期承接明细表数据插入CRM库
  ------------------------------------------------------------------
  V_NO_ID    := '2';
  V_BGN_DATE := SYSDATE;
  INSERT INTO CRM.CUST_DEADLINE_RMND_DTL
    (PERSN_LEGAL_BK_CODE,-- 法人行号
     DATA_DATE,-- 数据日期
     CUST_ID,-- 客户编号
     CUST_NAME,-- 客户名称
     CUST_LVL,-- 客户等级
     DEPO_CURNT_DEPO_BAL,-- 活期余额
     FIXD_DEPO_BAL,-- 定期余额
     FIN_AMT,-- 理财余额
     STAT_PERD,-- 统计周期
     STATIS_TYP,-- 承接类型0-全部1-存款2-理财
     EXPR_AMT,-- 到期金额
     MATURE_TTL_AMT,-- 到期总金额
     TAKE_RATE,-- 承接率
     FIX_DEPO_MATURE_AMT,-- 定期存款到期金额
     FIX_DEPO_MATURE_TTL_AMT,-- 定期存款到期总金额
     FIX_DEPO_TAKE_RATE,-- 定期存款承接率
     CNTCT_STATE,-- 接触状态
     UNDTAKE_STATE,-- 承接状态
     FIXED_FIN_MATURE_TRAN_INSUR_AMT,-- 定期理财到期转保险金额
     FIN_MATURE_TRAN_FIXED_AMT,-- 理财到期转定期金额
     FIXED_MATURE_TRAN_FIN_AMT,-- 定期到期转理财金额
     FRST_MATURE_PK_BF_DAY_AUM_BAL,-- 本期第一笔到期产品前一日AUM余额
     LAST_END_DATE,-- 本期最后一笔到期产品日期
     POST_ID,-- 管户经理
     ORG_ID -- 归属机构
    )
    SELECT PERSN_LEGAL_BK_CODE,-- 法人行号
       DATA_DATE,-- 数据日期
       CUST_ID,-- 客户编号
       CUST_NAME,-- 客户名称
       CUST_LVL,-- 客户等级
       DEPO_CURNT_DEPO_BAL,-- 活期余额
       FIXD_DEPO_BAL,-- 定期余额
       FIN_AMT,-- 理财余额
       STAT_PERD,-- 统计周期
       STATIS_TYP,-- 承接类型0-全部1-存款2-理财
       EXPR_AMT,-- 到期金额
       MATURE_TTL_AMT,-- 到期总金额
       TAKE_RATE,-- 承接率
       FIX_DEPO_MATURE_AMT,-- 定期存款到期金额
       FIX_DEPO_MATURE_TTL_AMT,-- 定期存款到期总金额
       FIX_DEPO_TAKE_RATE,-- 定期存款承接率
       CNTCT_STATE,-- 接触状态
       UNDTAKE_STATE,-- 承接状态
       FIXED_FIN_MATURE_TRAN_INSUR_AMT,-- 定期理财到期转保险金额
       FIN_MATURE_TRAN_FIXED_AMT,-- 理财到期转定期金额
       FIXED_MATURE_TRAN_FIN_AMT,-- 定期到期转理财金额
       FRST_MATURE_PK_BF_DAY_AUM_BAL,-- 本期第一笔到期产品前一日AUM余额
       LAST_END_DATE,-- 本期最后一笔到期产品日期
       POST_ID,-- 管户经理
       ORG_ID -- 归属机构
      FROM ADS_CUST_DEADLINE_RMND_DTL A;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第2步：CRMDM库到期承接明细表数据插入CRM库';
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