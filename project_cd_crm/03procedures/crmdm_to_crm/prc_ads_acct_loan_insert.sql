CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_acct_loan_insert"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /* -- 作业名称: 贷款账户 DWD_ACCT_LOAN表数据插入CRM库
  -- 作业编号: PRC_ADS_ACCT_LOAN_INSERT
  -- 处理周期: 每日
  -- 来源表: DWD_ACCT_LOAN
  -- 目标表: ACCT_LOAN_B
  -- 数据处理: 全量
  -- AUTHOR: 张方涛
  -- CREATE_DATE: 20260827
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC   VARCHAR(100) := '贷款账户DWD_ACCT_LOAN表数据插入CRM库';
  V_PRC_NAME   VARCHAR(64)  := 'PRC_ADS_ACCT_LOAN_INSERT';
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
  -- 1. 第1步：清空CRM库贷款账户数据
  ------------------------------------------------------------------
  V_NO_ID    := '1';
  V_BGN_DATE := SYSDATE;
  EXECUTE IMMEDIATE 'TRUNCATE TABLE CRM.ACCT_LOAN_B';

  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第1步：清空CRM库贷款账户数据';
  V_LOG_FLG   := OUTCDE;
  SYS_PRC_STEP_LOGS(V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG, V_LOG_BUTTON);
  COMMIT;

  ------------------------------------------------------------------
  -- 2. CRMDM库贷款账户数据插入CRM库
  ------------------------------------------------------------------
  V_NO_ID    := '2';
  V_BGN_DATE := SYSDATE;
  INSERT INTO CRM.ACCT_LOAN_B
    (PERSN_LEGAL_BK_CODE,-- 法人行号
     CUST_ID,-- 客户编号
     CUST_TYP,-- 客户类型
     ACCT_ID,-- 账户
     PRDKT_ID,-- 产品编号
     PRDKT_NAME,-- 产品名称
     PRDKT_CATE_BIG,-- 产品大类
     LOAN_ISSU_AMT,-- 借据金额
     LOAN_ISSU_DATE,-- 贷款发放日期
     BAL,-- 余额
     RATE_INTRI,-- 利率
     EXPR_DATE,-- 到期日期
     ACCT_STATE,-- 账户状态
     OPRT_ORG,-- 经办机构
     IOU_NO,-- 借据号
     INT_ARREARS_TTL,-- 欠息(合计)
     REPAY_TYP,-- 还款方式
     REPAY_ACCT_NO,-- 还款账号
     CATE_5LVL,-- 五级分类
     CTRAKT_ID,-- 合同编号
     CMS_CUST_ID,-- 信贷客户号
     OVER_DAYS,-- 逾期天数
     GUARANT_MODE-- 担保方式
    )
    SELECT PERSN_LEGAL_BK_CODE,-- 法人行号
       CUST_ID,-- 客户编号
       CUST_TYP,-- 客户类型
       ACCT_ID,-- 账户
       PRDKT_ID,-- 产品编号
       PRDKT_NAME,-- 产品名称
       PRDKT_CATE_BIG,-- 产品大类
       LOAN_ISSU_AMT,-- 借据金额
       LOAN_ISSU_DATE,-- 贷款发放日期
       BAL,-- 余额
       RATE_INTRI,-- 利率
       EXPR_DATE,-- 到期日期
       ACCT_STATE,-- 账户状态
       OPRT_ORG,-- 经办机构
       IOU_NO,-- 借据号
       INT_ARREARS_TTL,-- 欠息(合计)
       REPAY_TYP,-- 还款方式
       REPAY_ACCT_NO,-- 还款账号
       CATE_5LVL,-- 五级分类
       CTRAKT_ID,-- 合同编号
       CMS_CUST_ID,-- 信贷客户号
       OVER_DAYS,-- 逾期天数
       GUARANT_MODE -- 担保方式
      FROM DWD_ACCT_LOAN A;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第2步：CRMDM库贷款账户数据插入CRM库';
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