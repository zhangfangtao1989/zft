CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_mkt_salon_act_statis"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /*-- 作业名称: 沙龙活动客户AUM余额汇总
  -- 作业编号: PRC_ADS_MKT_SALON_ACT_STATIS
  -- 处理周期: 每日
  -- 来源表: DWD_SALON_CUST_DTL
			DWS_CUST_ASSE_LIAB
  -- 目标表: ADS_MKT_SALON_ACT_STATIS
  --AUTHOR:张方涛
  --CREATE DATE: 20260821
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC    VARCHAR(100) := '沙龙活动客户AUM余额汇总';
  V_PRC_NAME    VARCHAR(64)  := 'PRC_ADS_MKT_SALON_ACT_STATIS';
  V_LOG_MSG     VARCHAR(4000);
  V_LOG_FLG     INTEGER;
  V_LOG_BUTTON  INTEGER := 1;
  V_NO_ID       VARCHAR(10);
  V_BGN_DATE    DATE;
  V_END_DATE    DATE;
  V_DURA_DATE   INTEGER;
  V_CURR_DATE   DATE;
  V_LAST_DAY	VARCHAR(8);
  V_LAST_MTH	VARCHAR(8);
  V_LAST_QRT	VARCHAR(8);
  V_LAST_YEAR	VARCHAR(8);
  
BEGIN

  IF V_SYSDAT IS NULL OR NOT REGEXP_LIKE(V_SYSDAT, '^[0-9]{8}$') THEN
    RAISE_APPLICATION_ERROR(-20001, 'V_SYSDAT必须为YYYYMMDD格式');
  END IF;

  V_CURR_DATE := TO_DATE(V_SYSDAT, 'YYYYMMDD');
  V_LAST_DAY := sys_fun_deal_date(V_SYSDAT,1);
  V_LAST_MTH := sys_fun_deal_date(V_SYSDAT,2);
  V_LAST_QRT := sys_fun_deal_date(V_SYSDAT,3);
  V_LAST_YEAR := sys_fun_deal_date(V_SYSDAT,4);
  
  ------------------------------------------------------------------
  -- 1. 清空临时表和目标表数据
  ------------------------------------------------------------------
  V_NO_ID := '1';
  V_BGN_DATE := SYSDATE;
  EXECUTE IMMEDIATE 'TRUNCATE TABLE ADS_MKT_SALON_ACT_STATIS';  
  OUTCDE := 0;
  V_END_DATE := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG := '第1步清空目标表数据';
  V_LOG_FLG := OUTCDE;
  SYS_PRC_STEP_LOGS( V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG,V_LOG_BUTTON);
  COMMIT;
  
  ------------------------------------------------------------------
  -- 2. 统计沙龙活动客户AUM余额汇总
  ------------------------------------------------------------------
  V_NO_ID := '2';
  V_BGN_DATE := SYSDATE;
   INSERT INTO ADS_MKT_SALON_ACT_STATIS(
   	  PERSN_LEGAL_BK_CODE , -- 法人行号
	  DATA_DATE , -- 数据日期
	  ACT_ID  , -- 沙龙活动ID
      AUM_BAL , -- AUM余额
	  DEPO_BAL , -- 存款余额
	  FIN_BAL , -- 理财余额
	  INSUR_BAL --保险余额
   )
   SELECT 
   	  B.PERSN_LEGAL_BK_CODE AS PERSN_LEGAL_BK_CODE , -- 法人行号
	  V_SYSDAT AS DATA_DATE , -- 数据日期
	  A.ACT_ID AS ACT_ID  , -- 沙龙活动ID
      SUM(B.AUM_BAL) AS AUM_BAL , -- AUM余额
	  SUM(B.DEPO_BAL) AS DEPO_BAL , -- 存款余额
	  SUM(FIN_BAL) AS FIN_BAL , -- 理财余额
	  SUM(INSUR_BAL) AS INSUR_BAL --保险余额
   FROM DWD_SALON_CUST_DTL A 
  INNER JOIN DWS_CUST_ASSE_LIAB B 
     ON A.CORE_CUST_ID = B.CUST_ID 
    AND B.BAL_TYPE  = '1' --余额
    AND B.data_date  = V_SYSDAT
  GROUP BY B.PERSN_LEGAL_BK_CODE,A.ACT_ID
   ;
   COMMIT;
  OUTCDE := 0;
  V_END_DATE := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG := '第2步统计沙龙活动客户AUM余额汇总数据装载完成';
  V_LOG_FLG := OUTCDE;
  SYS_PRC_STEP_LOGS( V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG,V_LOG_BUTTON);
  COMMIT;
   
EXCEPTION
  WHEN OTHERS THEN
    OUTCDE := -1;
    ROLLBACK;
    V_END_DATE := SYSDATE;
    V_DURA_DATE := CASE
                     WHEN V_BGN_DATE IS NULL OR V_END_DATE IS NULL THEN NULL
                     ELSE TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60)
                   END;
    V_LOG_MSG := SUBSTR(SQLERRM, 1, 1000);
    V_LOG_FLG := OUTCDE;

    SYS_PRC_STEP_LOGS(
        V_SYSDAT,
        V_PRC_NAME,
        V_PRC_DESC,
        V_NO_ID,
        V_BGN_DATE,
        V_END_DATE,
        V_DURA_DATE,
        V_LOG_MSG,
        V_LOG_FLG,
        V_LOG_BUTTON
    );
    RAISE;
END