CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_acct_insur_insert"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /* -- 作业名称: 保险账户信息 DWD_ACCT_INSUR表数据插入CRM库
  -- 作业编号: PRC_ADS_ACCT_INSUR_INSERT
  -- 处理周期: 每日
  -- 来源表: DWD_ACCT_INSUR
  -- 目标表: ACCT_INSUR_B
  -- 数据处理: 全量
  -- AUTHOR: 张方涛
  -- CREATE_DATE: 20260827
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC   VARCHAR(100) := '保险账户信息DWD_ACCT_INSUR表数据插入CRM库';
  V_PRC_NAME   VARCHAR(64)  := 'PRC_ADS_ACCT_INSUR_INSERT';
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
  -- 1. 第1步：清空CRM库保险账户信息数据
  ------------------------------------------------------------------
  V_NO_ID    := '1';
  V_BGN_DATE := SYSDATE;
  EXECUTE IMMEDIATE 'TRUNCATE TABLE CRM.ACCT_INSUR_B';

  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第1步：清空CRM库保险账户信息数据';
  V_LOG_FLG   := OUTCDE;
  SYS_PRC_STEP_LOGS(V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG, V_LOG_BUTTON);
  COMMIT;

  ------------------------------------------------------------------
  -- 2. CRMDM库保险账户信息数据插入CRM库
  ------------------------------------------------------------------
  V_NO_ID    := '2';
  V_BGN_DATE := SYSDATE;
  INSERT INTO CRM.ACCT_INSUR_B
    (CUST_ID,-- 客户编号
     CUST_TYP,-- 客户类型
     ACCT_ID,-- 账户
     PRDKT_ID,-- 产品ID
     PRDKT_NAME,-- 产品名称
     PRDKT_CATE_BIG,-- 产品大类
     INSUR_BID_FORM_NO,-- 投保单号
     TX_DATE,-- 交易日期
     TX_ORG,-- 交易机构
     TX_CHNL,-- 交易渠道
     MKT_ORG,-- 归属机构
     BGN_INSUR_DATE,-- 起保日期
     CANCL_INSUR_DATE,-- 退保日期
     PAY_UPTO_DATE,-- 缴费截止日期
     INSUR_PERIOD_TYP,-- 保险期间类型
     INSUR_PERIOD,-- 保险期间值
     PAY_PERIOD_TYP,-- 缴费期间类型
     PAY_PERIOD,-- 缴费期间值
     PAY_PATRN,-- 缴费方式
     INSUR_AMT,-- 保费金额
     POLICY_STATE,-- 保单状态
     TX_TYP,-- 交易类型
     PERSN_LEGAL_BK_CODE,-- 法人行号
     LAST_TX_DATE,-- 最近交易日期
     ACTL_TERM_DATE,-- 实际终止日期
     NEW_INSUR_AMT -- 首期保费(新单保费)
    )
    SELECT CUST_ID,-- 客户编号
       CUST_TYP,-- 客户类型
       ACCT_ID,-- 账户
       PRDKT_ID,-- 产品ID
       PRDKT_NAME,-- 产品名称
       PRDKT_CATE_BIG,-- 产品大类
       INSUR_BID_FORM_NO,-- 投保单号
       TX_DATE,-- 交易日期
       TX_ORG,-- 交易机构
       TX_CHNL,-- 交易渠道
       MKT_ORG,-- 归属机构
       BGN_INSUR_DATE,-- 起保日期
       CANCL_INSUR_DATE,-- 退保日期
       PAY_UPTO_DATE,-- 缴费截止日期
       INSUR_PERIOD_TYP,-- 保险期间类型
       INSUR_PERIOD,-- 保险期间值
       PAY_PERIOD_TYP,-- 缴费期间类型
       PAY_PERIOD,-- 缴费期间值
       PAY_PATRN,-- 缴费方式
       INSUR_AMT,-- 保费金额
       POLICY_STATE,-- 保单状态
       TX_TYP,-- 交易类型
       PERSN_LEGAL_BK_CODE,-- 法人行号
       LAST_TX_DATE,-- 最近交易日期
       ACTL_TERM_DATE,-- 实际终止日期
       NEW_INSUR_AMT -- 首期保费(新单保费)
      FROM DWD_ACCT_INSUR A;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第2步：CRMDM库保险账户信息数据插入CRM库';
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