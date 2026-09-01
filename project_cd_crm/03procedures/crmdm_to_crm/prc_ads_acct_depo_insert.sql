CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_acct_depo_insert"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /* 作业名称: 存款账户日均余额表ADS_ACCT_DEPO的数据插入CRM结果表中
  -- 作业编号: PRC_ADS_ACCT_DEPO_INSERT
  -- 处理周期: 每日
  -- 来源表: ADS_ACCT_DEPO
  -- 目标表: ACCT_DEPO
  -- AUTHOR: 张方涛
  -- CREATE_DATE: 20260827
  -- 适配数据库: KINGBASE/ORACLE兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC   VARCHAR(100) := '存款账户日均余额表ADS_ACCT_DEPO的数据插入CRM结果表中';
  V_PRC_NAME   VARCHAR(64) := '`PRC_ADS_ACCT_DEPO_INSERT';
  V_LOG_MSG    VARCHAR(4000);
  V_LOG_FLG    INTEGER;
  V_LOG_BUTTON INTEGER := 1;
  V_NO_ID      VARCHAR(10);
  V_BGN_DATE   DATE;
  V_END_DATE   DATE;
  V_DURA_DATE  INTEGER;
  V_CURR_DATE  DATE;

BEGIN
  V_CURR_DATE := TO_DATE(V_SYSDAT, 'YYYYMMDD');

  ------------------------------------------------------------------
  -- 1. 清空CRM存款账户日均余额表数据
  ------------------------------------------------------------------
  V_NO_ID    := '1';
  V_BGN_DATE := SYSDATE;
  EXECUTE IMMEDIATE 'TRUNCATE TABLE CRM.ACCT_DEPO_B';
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第1步清空CRM存款账户日均余额表数据完成';
  V_LOG_FLG   := OUTCDE;
  SYS_PRC_STEP_LOGS(V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG,V_LOG_BUTTON);
  COMMIT;
  ------------------------------------------------------------------
  -- 2 CRMDM存款账户日均余额表数据插入CRM结果表中
  ------------------------------------------------------------------
  V_NO_ID    := '2';
  V_BGN_DATE := SYSDATE;
  INSERT INTO CRM.ACCT_DEPO_B
    (PERSN_LEGAL_BK_CODE, -- 法人行号
     CUST_ID, -- 客户编号
     CUST_NAME, -- 客户名称
     CUST_TYP, -- 客户类型
     ACCT_ID, -- 账户
     CARD_NO, -- 卡/折号
     PRDKT_ID, -- 产品编号
     PRDKT_NAME, -- 产品名称
     PRDKT_CATE_BIG, -- 产品大类
     ACCT_TYP, -- 账户类型
     CCY_CD, -- 币种
     BAL, -- 余额
     RMB_BAL, -- 折人民币余额
     OPEN_ACCT_ORG, -- 归属机构
     OPEN_DATE, -- 开户日期
     RATE_INTRI, -- 利率
     INTRI_BGN_DATE, -- 起息日期
     EXPR_DATE, -- 到期日期
     ACCT_CLOZ_DATE, -- 销户日期
     ACCT_STATE, -- 账户状态
     VCHR_TYP, -- 凭证类型
     CUNQ, -- 存期
     FIX_CURNT_FLG, -- 定活标志
     DEPO_BAL, -- 当日存款金额
     CUNKZLEI, -- 存款种类
     KAIHUQUD, -- 开户渠道
     OPEN_CARD_ORG, -- 开卡机构
     BAL_MTH_AVG_DAY, -- 余额月日均
     BAL_QRT_AVG_DAY, -- 余额季日均
     BAL_YR_AVG_DAY -- 余额年日均
     )
    SELECT PERSN_LEGAL_BK_CODE, -- 法人行号
           CUST_ID, -- 客户编号
           CUST_NAME, -- 客户名称
           CUST_TYP, -- 客户类型
           ACCT_ID, -- 账户
           CARD_NO, -- 卡/折号
           PRDKT_ID, -- 产品编号
           PRDKT_NAME, -- 产品名称
           PRDKT_CATE_BIG, -- 产品大类
           ACCT_TYP, -- 账户类型
           CCY_CD, -- 币种
           BAL, -- 余额
           RMB_BAL, -- 折人民币余额
           OPEN_ACCT_ORG, -- 归属机构
           OPEN_DATE, -- 开户日期
           RATE_INTRI, -- 利率
           INTRI_BGN_DATE, -- 起息日期
           EXPR_DATE, -- 到期日期
           ACCT_CLOZ_DATE, -- 销户日期
           ACCT_STATE, -- 账户状态
           VCHR_TYP, -- 凭证类型
           CUNQ, -- 存期
           FIX_CURNT_FLG, -- 定活标志
           DEPO_BAL, -- 当日存款金额
           CUNKZLEI, -- 存款种类
           KAIHUQUD, -- 开户渠道
           OPEN_CARD_ORG, -- 开卡机构
           BAL_MTH_AVG_DAY, -- 余额月日均
           BAL_QRT_AVG_DAY, -- 余额季日均
           BAL_YR_AVG_DAY -- 余额年日均
      FROM ADS_ACCT_DEPO A;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第2步CRMDM存款账户日均余额表数据插入CRM结果表中完成';
  V_LOG_FLG   := OUTCDE;
  SYS_PRC_STEP_LOGS(V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG,V_LOG_BUTTON);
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