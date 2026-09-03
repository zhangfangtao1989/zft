CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_report_0001"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /* 作业名称: 客户分级数据报表
  -- 作业编号: PRC_ADS_REPORT_0001
  -- 处理周期: 每月末
  -- 来源表: DWS_CUST_LVL_INFO
   	         DWS_CUST_ASSE_LIAB
  			DWD_SYS_ORG
  -- 目标表: ADS_REPORT_0001
  -- author：张方涛
  -- create_date：2026-08-21
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC    VARCHAR(100) := '客户分级数据报表';
  V_PRC_NAME    VARCHAR(64)  := 'PRC_ADS_REPORT_0001';
  V_LOG_MSG     VARCHAR(4000);
  V_LOG_FLG     INTEGER;
  V_LOG_BUTTON  INTEGER := 1;
  V_NO_ID       VARCHAR(10);
  V_BGN_DATE    DATE;
  V_END_DATE    DATE;
  V_DURA_DATE   INTEGER;
  V_CURR_DATE   DATE;
  V_CNT			INTEGER;
  
BEGIN

  IF V_SYSDAT IS NULL OR NOT REGEXP_LIKE(V_SYSDAT, '^[0-9]{8}$') THEN
    RAISE_APPLICATION_ERROR(-20001, 'V_SYSDAT必须为YYYYMMDD格式');
  END IF;

  V_CURR_DATE := TO_DATE(V_SYSDAT, 'YYYYMMDD');
  IF V_SYSDAT = TO_CHAR(LAST_DAY(TO_DATE(V_SYSDAT,'YYYY/MM/DD')),'YYYYMMDD') THEN
  ------------------------------------------------------------------
  -- 1. 删除目标表当期数据数据
  ------------------------------------------------------------------
  V_NO_ID := '1';
  V_BGN_DATE := SYSDATE;
  SELECT COUNT(1) INTO V_CNT FROM ADS_REPORT_0001 WHERE DATA_DATE = V_SYSDAT;
  IF V_CNT <> 0 THEN 
  DELETE FROM ADS_REPORT_0001 WHERE DATA_DATE = V_SYSDAT;
  COMMIT;
  END IF;
  OUTCDE := 0;
  V_END_DATE := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG := '第1步删除目标表当期数据数据完成';
  V_LOG_FLG := OUTCDE;
  SYS_PRC_STEP_LOGS( V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG,V_LOG_BUTTON);
  COMMIT;
  ------------------------------------------------------------------
  -- 2 客户分级指标数据插入目标表
  ------------------------------------------------------------------
  V_NO_ID := '2.1';
  V_BGN_DATE := SYSDATE;  
   INSERT INTO ADS_REPORT_0001(
   	   DATA_DATE , --数据日期
   	   BLNG_BRCH, --所属分行
	   BLNG_BRCH_SUB,--所属支行
	   BLNG_BRCH_NET, --所属网点
	   ORG_PATH, --机构路径
	   CUST_LVL, --客户层级
	   CUST_CNT, --客户数
	   AUM_BAL,--AUM余额
	   AUM_MTH_AVG, --AUM月日均
	   COMN_FIXD_BAL,--普通定期余额
	   LEHUI_BAL,--乐慧存余额
	   LARGEDP_BAL, --大额存单余额
	   FIXD_BAL, --定期存款余额合计
	   DEPO_CURNT_DEPO_BAL, --活期存款余额
	   DEOP_BAL, --存款余额合计
	   BIZ_SELF_FIN_BAL, --自营理财余额
	   PROXY_SELL_FIN_BAL, --代销理财余额
	   FIN_BAL,--理财余额合计
	   INSUR_BAL, --保险余额
	   LOAN_BAL --贷款余额
   )
   SELECT V_SYSDAT AS DATA_DATE,--数据日期
          NVL(ORG2.SUP_ORG_ID,ORG1.SUP_ORG_ID) AS BLNG_BRCH,--所属分行
	      ORG1.SUP_ORG_ID AS BLNG_BRCH_SUB,--所属支行
	   	  T.ORG_ID AS BLNG_BRCH_NET,--所属网点
	   	  ORG1.ORG_PATH AS ORG_PATH, --机构路径
	   	  T.CUST_LVL AS CUST_LVL,--客户层级
	      COUNT(1) AS CUST_CNT,--客户数
	      SUM(NVL(T1.AUM_BAL,0)) AS AUM_BAL,--AUM余额
	      SUM(NVL(T2.AUM_BAL,0)) AS AUM_MTH_AVG,--AUM月日均
	      SUM(NVL(T1.FIXD_DEPO_BAL,0)) AS COMN_FIXD_BAL,--普通定期余额
	      SUM(NVL(T1.LEHUI_BAL,0)) AS LEHUI_BAL,--乐慧存余额
	      SUM(NVL(T1.LARGEDP_BAL,0)) AS LARGEDP_BAL, --大额存单余额
	      SUM(NVL(T1.FIXD_DEPO_BAL,0) + NVL(T1.LEHUI_BAL,0) + NVL(T1.LARGEDP_BAL,0)) AS FIXD_BAL,--定期存款余额合计
	      SUM(NVL(T1.DEPO_CURNT_DEPO_BAL,0)) AS DEPO_CURNT_DEPO_BAL,--活期存款余额
	      SUM(NVL(T1.FIXD_DEPO_BAL,0) + NVL(T1.LEHUI_BAL,0) + NVL(T1.LARGEDP_BAL,0) + NVL(T1.DEPO_CURNT_DEPO_BAL,0)) AS DEOP_BAL,--存款余额合计
	      SUM(NVL(T1.CLOSE_SELF_FIN_BAL,0) + NVL(T1.OPEN_SELF_FIN_BAL,0)) AS BIZ_SELF_FIN_BAL,--自营理财余额
	      SUM(NVL(T1.CLOSE_AGEN_FIN_BAL,0) + NVL(T1.OPEN_AGEN_FIN_BAL,0)) AS PROXY_SELL_FIN_BAL,--代销理财余额
	      SUM(NVL(T1.CLOSE_SELF_FIN_BAL,0) + NVL(T1.OPEN_SELF_FIN_BAL,0) + NVL(T1.CLOSE_AGEN_FIN_BAL,0) + NVL(T1.OPEN_AGEN_FIN_BAL,0)) AS FIN_BAL,--理财余额合计
	      SUM(NVL(T1.INSUR_BAL,0)) AS INSUR_BAL,--保险余额
	      SUM(NVL(T1.LOAN_BAL,0)) AS LOAN_BAL --贷款余额
 FROM DWS_CUST_LVL_INFO T 
LEFT JOIN DWS_CUST_ASSE_LIAB T1 
   ON T.CUST_ID = T1.CUST_ID 
  AND T.PERSN_LEGAL_BK_CODE = T1.PERSN_LEGAL_BK_CODE
  AND T1.BAL_TYPE = '1' -- 余额
  AND T1.DATA_DATE = V_SYSDAT
LEFT JOIN DWS_CUST_ASSE_LIAB T2 
   ON T.CUST_ID = T2.CUST_ID 
  AND T.PERSN_LEGAL_BK_CODE = T2.PERSN_LEGAL_BK_CODE
  AND T2.BAL_TYPE = '2' -- 月日均
  AND T2.DATA_DATE = V_SYSDAT
INNER JOIN DWD_SYS_ORG ORG1
   ON T.ORG_ID = ORG1.ORG_ID
  AND T.PERSN_LEGAL_BK_CODE = ORG1.PERSN_LEGAL_BK_CODE
 LEFT JOIN DWD_SYS_ORG ORG2
  ON ORG1.SUP_ORG_ID = ORG2.ORG_ID
 AND ORG1.PERSN_LEGAL_BK_CODE = ORG2.PERSN_LEGAL_BK_CODE
WHERE T.DATA_DATE  = V_SYSDAT
GROUP BY NVL(ORG2.SUP_ORG_ID,ORG1.SUP_ORG_ID),
	     ORG1.SUP_ORG_ID,
	     T.ORG_ID,
	     ORG1.ORG_PATH,
	     T.CUST_LVL;
   COMMIT;
  OUTCDE := 0;
  V_END_DATE := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG := '第2步客户分级指标数据插入目标表完成';
  V_LOG_FLG := OUTCDE;
  SYS_PRC_STEP_LOGS( V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG,V_LOG_BUTTON);
  COMMIT;
  END IF;
   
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