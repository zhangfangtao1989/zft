CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_cust_others_rmnd_org_insert"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /* -- 作业名称: 其他事件提醒 ADS_CUST_OTHERS_RMND_ORG表数据插入CRM库
  -- 作业编号: PRC_ADS_CUST_OTHERS_RMND_ORG_INSERT
  -- 处理周期: 每日
  -- 来源表: ADS_CUST_OTHERS_RMND_ORG
  -- 目标表: CUST_OTHERS_RMND
  -- 数据处理: 增量
  -- AUTHOR: 张方涛
  -- CREATE_DATE: 20260827
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC   VARCHAR(100) := '其他事件提醒ADS_CUST_OTHERS_RMND_ORG表数据插入CRM库';
  V_PRC_NAME   VARCHAR(64)  := 'PRC_ADS_CUST_OTHERS_RMND_ORG_INSERT';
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
  -- 1. 第1步：删除CRM库其他事件提醒当日数据
  ------------------------------------------------------------------
  V_NO_ID    := '1';
  V_BGN_DATE := SYSDATE;
  DELETE FROM CRM.CUST_OTHERS_RMND WHERE DATA_DATE = V_SYSDAT;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第1步：删除CRM库其他事件提醒当日数据';
  V_LOG_FLG   := OUTCDE;
  SYS_PRC_STEP_LOGS(V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG, V_LOG_BUTTON);
  COMMIT;

  ------------------------------------------------------------------
  -- 2. CRMDM库其他事件提醒数据插入CRM库
  ------------------------------------------------------------------
  V_NO_ID    := '2';
  V_BGN_DATE := SYSDATE;
  INSERT INTO CRM.CUST_OTHERS_RMND
    (DATA_DATE,-- 数据日期
     PERSN_LEGAL_BK_CODE,-- 法人行号
     RMND_ID,-- 提醒ID
     RMND_CATE_BIG,-- 提醒类型(300-客户分配,301-客户回收,302-客户移交,307-客户申领,308-客户调配,100-贷款逾期提醒,101-贷款欠息提醒,102-贷款还款余额不足提醒,103-收单商户长期无交易提醒,104-销户提醒)
     RMND_CATE_SML,-- 提醒名称
     MNGR_POST_ID,-- 客户经理编号
     MNGR_NAME,-- 客户经理名称
     ORG_ID,-- 机构编号
     CUST_TYP,-- 客户类型(1-对私)
     CUST_ID,-- 客户编号
     CUST_NAME,-- 客户名称
     PHONE_NO,-- 手机号
     RMND_INF,-- 提醒内容
     HDLE_STATE,-- 处理状态(0-未读,1-已读)
     RMND_DATE,-- 提醒日期
     HDLE_TIME,-- 处理时间
     DEL_FLG,-- 删除标志
     HDLE_DSC,-- 处理说明
     CUST_HRAKY,-- 客户层级
     ACCT_NO,-- 客户账户
     HAPN_BAL,-- 交易金额
     ORG_NAME-- 归属机构
    )
    SELECT DATA_DATE,-- 数据日期
       PERSN_LEGAL_BK_CODE,-- 法人行号
       RMND_ID,-- 提醒ID
       RMND_CATE_BIG,-- 提醒类型(300-客户分配,301-客户回收,302-客户移交,307-客户申领,308-客户调配,100-贷款逾期提醒,101-贷款欠息提醒,102-贷款还款余额不足提醒,103-收单商户长期无交易提醒,104-销户提醒)
       RMND_CATE_SML,-- 提醒名称
       MNGR_POST_ID,-- 客户经理编号
       MNGR_NAME,-- 客户经理名称
       ORG_ID,-- 机构编号
       CUST_TYP,-- 客户类型(1-对私)
       CUST_ID,-- 客户编号
       CUST_NAME,-- 客户名称
       PHONE_NO,-- 手机号
       RMND_INF,-- 提醒内容
       HDLE_STATE,-- 处理状态(0-未读,1-已读)
       RMND_DATE,-- 提醒日期
       HDLE_TIME,-- 处理时间
       DEL_FLG,-- 删除标志
       HDLE_DSC,-- 处理说明
       CUST_HRAKY,-- 客户层级
       ACCT_NO,-- 客户账户
       HAPN_BAL,-- 交易金额
       ORG_NAME-- 归属机构
      FROM ADS_CUST_OTHERS_RMND_ORG A;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第2步：CRMDM库其他事件提醒数据插入CRM库';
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