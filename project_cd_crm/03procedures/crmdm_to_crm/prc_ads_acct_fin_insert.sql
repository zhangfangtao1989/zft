CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_acct_fin_insert"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /* -- 作业名称: 理财账户 DWD_ACCT_FIN表数据插入CRM库
  -- 作业编号: PRC_ADS_ACCT_FIN_INSERT
  -- 处理周期: 每日
  -- 来源表: DWD_ACCT_FIN
  -- 目标表: ACCT_FIN_B
  -- 数据处理: 全量
  -- AUTHOR: 张方涛
  -- CREATE_DATE: 20260827
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC   VARCHAR(100) := '理财账户DWD_ACCT_FIN表数据插入CRM库';
  V_PRC_NAME   VARCHAR(64)  := 'PRC_ADS_ACCT_FIN_INSERT';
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
  -- 1. 第1步：清空CRM库理财账户数据
  ------------------------------------------------------------------
  V_NO_ID    := '1';
  V_BGN_DATE := SYSDATE;
  EXECUTE IMMEDIATE 'TRUNCATE TABLE CRM.ACCT_FIN_B';

  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第1步：清空CRM库理财账户数据';
  V_LOG_FLG   := OUTCDE;
  SYS_PRC_STEP_LOGS(V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG, V_LOG_BUTTON);
  COMMIT;

  ------------------------------------------------------------------
  -- 2. CRMDM库理财账户数据插入CRM库
  ------------------------------------------------------------------
  V_NO_ID    := '2';
  V_BGN_DATE := SYSDATE;
  INSERT INTO CRM.ACCT_FIN_B
    (CUST_ID,-- 客户编号
     CUST_TYP,-- 客户类型
     ACCT_ID,-- 账户
     CARD_NO,-- 卡/折号
     PRDKT_ID,-- 产品ID
     PRDKT_NAME,-- 产品名称
     PRDKT_CATE_BIG,-- 产品大类
     ESTAB_DATE,-- 成立日期
     FIN_AMT,-- 理财余额
     RATE_INTRI,-- 收益率
     ACCT_STATE,-- 账户状态
     INTRI_BGN_DATE,-- 起息日期
     EXPR_DATE,-- 到期日期
     OPRT_ORG,-- 经办机构
     CHNL_NO,-- 办理渠道
     PERSN_LEGAL_BK_CODE,-- 法人行号
     ISSU_ORG,-- 发行机构
     ISSU_DATE,-- 办理日期
     RISK_LVL,-- 风险等级
     CFM_AMT -- 确认金额
    )
    SELECT CUST_ID,-- 客户编号
       CUST_TYP,-- 客户类型
       ACCT_ID,-- 账户
       CARD_NO,-- 卡/折号
       PRDKT_ID,-- 产品ID
       PRDKT_NAME,-- 产品名称
       PRDKT_CATE_BIG,-- 产品大类
       ESTAB_DATE,-- 成立日期
       FIN_AMT,-- 理财余额
       RATE_INTRI,-- 收益率
       ACCT_STATE,-- 账户状态
       INTRI_BGN_DATE,-- 起息日期
       EXPR_DATE,-- 到期日期
       OPRT_ORG,-- 经办机构
       CHNL_NO,-- 办理渠道
       PERSN_LEGAL_BK_CODE,-- 法人行号
       ISSU_ORG,-- 发行机构
       ISSU_DATE,-- 办理日期
       RISK_LVL,-- 风险等级
       CFM_AMT -- 确认金额
      FROM DWD_ACCT_FIN A;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第2步：CRMDM库理财账户数据插入CRM库';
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