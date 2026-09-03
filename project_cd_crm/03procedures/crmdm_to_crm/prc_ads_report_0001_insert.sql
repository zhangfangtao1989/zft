CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_report_0001_insert"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /* -- 作业名称: 机构客户层级资产月报表 ADS_REPORT_0001表数据插入CRM库
  -- 作业编号: PRC_ADS_REPORT_0001_INSERT
  -- 处理周期: 每日
  -- 来源表: ADS_REPORT_0001
  -- 目标表: REPORT_0001
  -- 数据处理: 增量
  -- AUTHOR: 张方涛
  -- CREATE_DATE: 20260827
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC   VARCHAR(100) := '机构客户层级资产月报表ADS_REPORT_0001表数据插入CRM库';
  V_PRC_NAME   VARCHAR(64)  := 'PRC_ADS_REPORT_0001_INSERT';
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
  -- 1. 第1步：删除CRM库机构客户层级资产月报表当日数据
  ------------------------------------------------------------------
  V_NO_ID    := '1';
  V_BGN_DATE := SYSDATE;
  DELETE FROM CRM.REPORT_0001 WHERE DATA_DATE = V_SYSDAT;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第1步：删除CRM库机构客户层级资产月报表当日数据';
  V_LOG_FLG   := OUTCDE;
  SYS_PRC_STEP_LOGS(V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG, V_LOG_BUTTON);
  COMMIT;

  ------------------------------------------------------------------
  -- 2. CRMDM库机构客户层级资产月报表数据插入CRM库
  ------------------------------------------------------------------
  V_NO_ID    := '2';
  V_BGN_DATE := SYSDATE;
  INSERT INTO CRM.REPORT_0001
    (DATA_DATE,-- 数据日期
     BLNG_BRCH,-- 所属分行
     BLNG_BRCH_SUB,-- 所属支行
     BLNG_BRCH_NET,-- 所属网点
     ORG_PATH,-- 机构路径
     CUST_LVL,-- 客户层级
     CUST_CNT,-- 01一级 02二级 03三级 04四级 05五级 06六级  07七级 08八级 09九级 10十级 11未分级
     AUM_BAL,-- AUM余额
     AUM_MTH_AVG,-- AUM月日均
     COMN_FIXD_BAL,-- 普通定期存款余额
     LEHUI_BAL,-- 乐慧存存款余额
     LARGEDP_BAL,-- 大额存单存款余额
     FIXD_BAL,-- 定期存款余额汇总
     DEPO_CURNT_DEPO_BAL,-- 活期存款余额
     DEOP_BAL,-- 存款余额汇总
     BIZ_SELF_FIN_BAL,-- 自营理财余额
     PROXY_SELL_FIN_BAL,-- 代销理财余额
     FIN_BAL,-- 理财余额
     INSUR_BAL,-- 保险余额
     LOAN_BAL-- 贷款余额
    )
    SELECT DATA_DATE,-- 数据日期
       BLNG_BRCH,-- 所属分行
       BLNG_BRCH_SUB,-- 所属支行
       BLNG_BRCH_NET,-- 所属网点
       ORG_PATH,-- 机构路径
       CUST_LVL,-- 客户层级
       CUST_CNT,-- 01一级 02二级 03三级 04四级 05五级 06六级  07七级 08八级 09九级 10十级 11未分级
       AUM_BAL,-- AUM余额
       AUM_MTH_AVG,-- AUM月日均
       COMN_FIXD_BAL,-- 普通定期存款余额
       LEHUI_BAL,-- 乐慧存存款余额
       LARGEDP_BAL,-- 大额存单存款余额
       FIXD_BAL,-- 定期存款余额汇总
       DEPO_CURNT_DEPO_BAL,-- 活期存款余额
       DEOP_BAL,-- 存款余额汇总
       BIZ_SELF_FIN_BAL,-- 自营理财余额
       PROXY_SELL_FIN_BAL,-- 代销理财余额
       FIN_BAL,-- 理财余额
       INSUR_BAL,-- 保险余额
       LOAN_BAL-- 贷款余额
      FROM ADS_REPORT_0001 A;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第2步：CRMDM库机构客户层级资产月报表数据插入CRM库';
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