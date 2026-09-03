CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_cust_ctrakt_info_insert"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /* -- 作业名称: 客户合同信息 DWD_CUST_CTRAKT_INFO表数据插入CRM库
  -- 作业编号: PRC_ADS_CUST_CTRAKT_INFO_INSERT
  -- 处理周期: 每日
  -- 来源表: DWD_CUST_CTRAKT_INFO
  -- 目标表: CUST_CTRAKT_INFO_B
  -- 数据处理: 全量
  -- AUTHOR: 张方涛
  -- CREATE_DATE: 20260827
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC   VARCHAR(100) := '客户合同信息DWD_CUST_CTRAKT_INFO表数据插入CRM库';
  V_PRC_NAME   VARCHAR(64)  := 'PRC_ADS_CUST_CTRAKT_INFO_INSERT';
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
  -- 1. 第1步：清空CRM库客户合同信息数据
  ------------------------------------------------------------------
  V_NO_ID    := '1';
  V_BGN_DATE := SYSDATE;
  EXECUTE IMMEDIATE 'TRUNCATE TABLE CRM.CUST_CTRAKT_INFO_B';

  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第1步：清空CRM库客户合同信息数据';
  V_LOG_FLG   := OUTCDE;
  SYS_PRC_STEP_LOGS(V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG, V_LOG_BUTTON);
  COMMIT;

  ------------------------------------------------------------------
  -- 2. CRMDM库客户合同信息数据插入CRM库
  ------------------------------------------------------------------
  V_NO_ID    := '2';
  V_BGN_DATE := SYSDATE;
  INSERT INTO CRM.CUST_CTRAKT_INFO_B
    (CUST_ID,-- 客户编号
     CTRAKT_ID,-- 合同编号
     LOAN_ACCT,-- 贷款账号
     CRDT_LMT,-- 授信额度
     LOAN_BAL,-- 贷款余额
     GUARANT_MODE,-- 担保方式
     CATE_5LVL,-- 五级分类
     CCY_CD,-- 币种
     RATE_INTRI,-- 利率
     CONTR_AMT,-- 合同金额
     BGN_DATE,-- 发放日期
     END_DATE,-- 结束日期
     OPRTR,-- 经办人
     OPRT_ORG,-- 经办机构
     PERSN_LEGAL_BK_CODE,-- 法人行号
     CYCL_TYP,-- 是否可循环
     CMS_CUST_ID,-- 客户编号
     PRDKT_ID,-- 产品编号
     PRDKT_NAME -- 产品名称
    )
    SELECT CUST_ID,-- 客户编号
       CTRAKT_ID,-- 合同编号
       LOAN_ACCT,-- 贷款账号
       CRDT_LMT,-- 授信额度
       LOAN_BAL,-- 贷款余额
       GUARANT_MODE,-- 担保方式
       CATE_5LVL,-- 五级分类
       CCY_CD,-- 币种
       RATE_INTRI,-- 利率
       CONTR_AMT,-- 合同金额
       BGN_DATE,-- 发放日期
       END_DATE,-- 结束日期
       OPRTR,-- 经办人
       OPRT_ORG,-- 经办机构
       PERSN_LEGAL_BK_CODE,-- 法人行号
       CYCL_TYP,-- 是否可循环
       CMS_CUST_ID,-- 客户编号
       PRDKT_ID,-- 产品编号
       PRDKT_NAME -- 产品名称
      FROM DWD_CUST_CTRAKT_INFO A;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第2步：CRMDM库客户合同信息数据插入CRM库';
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