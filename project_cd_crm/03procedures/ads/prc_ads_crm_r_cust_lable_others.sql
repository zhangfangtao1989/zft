CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_crm_r_cust_lable_others"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /*-- 作业名称: 客户标签-参加活动次数、电话联系次数、企微沟通次数
  -- 作业编号: PRC_ADS_CRM_R_CUST_LABLE_OTHERS
  -- 处理周期: 每日
  -- 来源表:  CRM.MKT_SALON_ACT_CUST_DTL沙龙活动客户明细表
			 CRM.MKT_SALON_ACT沙龙活动表
			 CRM.MKT_TSK_INFO营销任务表
     		 CRM.MKT_ACT_INFO营销活动表
     		 CRM.MKT_REC_INFO营销记录表	 
  -- 目标表: ADS_CRM_R_CUST_LABLE_OTHERS
  -- AUTHID : 张方涛
  -- CREATE_DATE: 20260901
  -- 适配数据库: Kingbase/Oracle兼容模式*/
  ------------------------------------------------------------------
  V_PRC_DESC    VARCHAR(100) := '客户标签-参加活动次数、电话联系次数、企微沟通次数';
  V_PRC_NAME    VARCHAR(64)  := 'PRC_ADS_CRM_R_CUST_LABLE_OTHERS';
  V_LOG_MSG     VARCHAR(4000);
  V_LOG_FLG     INTEGER;
  V_LOG_BUTTON  INTEGER := 1;
  V_NO_ID       VARCHAR(10);
  V_BGN_DATE    DATE;
  V_END_DATE    DATE;
  V_DURA_DATE   INTEGER;
  V_CURR_DATE   DATE;
  V_6MTH_AGO	VARCHAR2(8);
BEGIN
	
  IF V_SYSDAT IS NULL OR NOT REGEXP_LIKE(V_SYSDAT, '^[0-9]{8}$') THEN
    RAISE_APPLICATION_ERROR(-20001, 'V_SYSDAT必须为YYYYMMDD格式');
  END IF;		
  V_CURR_DATE := TO_DATE(V_SYSDAT, 'YYYYMMDD');
  V_6MTH_AGO := sys_fun_deal_date(V_SYSDAT,21); --6个月前
  
  ------------------------------------------------------------------
  -- 1. 清空临时表和目标表数据
  ------------------------------------------------------------------
  V_NO_ID := '1';
  V_BGN_DATE := SYSDATE;
  EXECUTE IMMEDIATE 'TRUNCATE TABLE TMP_ADS_CRM_R_CUST_LABLE_OTHERS';
  EXECUTE IMMEDIATE 'TRUNCATE TABLE ADS_CRM_R_CUST_LABLE_OTHERS';
  OUTCDE := 0;
  V_END_DATE := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG := '第1步清空临时表和目标表数据完成';
  V_LOG_FLG := OUTCDE;
  SYS_PRC_STEP_LOGS( V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG,V_LOG_BUTTON);
  COMMIT;
  
  ------------------------------------------------------------------
  -- 2. 近6个月参加沙龙活动的客户数量插入临时表
  ------------------------------------------------------------------
  V_NO_ID := '2';
  V_BGN_DATE := SYSDATE;
   INSERT INTO TMP_ADS_CRM_R_CUST_LABLE_OTHERS(
   	  PERSN_LEGAL_BK_CODE, --法人行号
      CUST_ID,   --客户号
      ACTIVITY_CNT, -- 参加活动次数
	  TEL_CON_CNT,  -- 电话联系次数
	  QYWX_CON_CNT  -- 企微沟通次数
   )
   SELECT CASE WHEN SUBSTR(B.CREAT_ORG,1,2) = '12' THEN '1200'
			   WHEN SUBSTR(B.CREAT_ORG,1,2) = '15' THEN '1500'
			   WHEN SUBSTR(B.CREAT_ORG,1,2) = '18' THEN '1800'
		       ELSE '9999'
		   END AS PERSN_LEGAL_BK_CODE, --法人行号
      	  A.CORE_CUST_ID AS CUST_ID,   --客户号
      	  COUNT(DISTINCT A.ACT_ID) AS ACTIVITY_CNT, -- 参加活动次数
	  	  0 AS TEL_CON_CNT,  -- 电话联系次数
	  	  0 AS QYWX_CON_CNT  -- 企微沟通次数
     FROM CRM.MKT_SALON_ACT_CUST_DTL A
    INNER JOIN CRM.MKT_SALON_ACT B 
       ON A.ACT_ID = B.ACT_ID
    WHERE A.SIGN_IN_TIME BETWEEN V_6MTH_AGO AND V_SYSDAT --近六个月参加活动的客户
      AND A.SIGN_IN_STAT = '1' --签到
    GROUP BY CASE WHEN SUBSTR(B.CREAT_ORG,1,2) = '12' THEN '1200'
			   WHEN SUBSTR(B.CREAT_ORG,1,2) = '15' THEN '1500'
			   WHEN SUBSTR(B.CREAT_ORG,1,2) = '18' THEN '1800'
		       ELSE '9999'
		   END,A.CORE_CUST_ID
      ;
   COMMIT;
  OUTCDE := 0;
  V_END_DATE := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG := '第2步近6个月参加沙龙活动的客户数量插入临时表完成';
  V_LOG_FLG := OUTCDE;
  SYS_PRC_STEP_LOGS( V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG,V_LOG_BUTTON);
  COMMIT;
  ------------------------------------------------------------------
  -- 3. 近6个月参加营销活动的客户数量插入临时表
  ------------------------------------------------------------------
  V_NO_ID := '3';
  V_BGN_DATE := SYSDATE;
   INSERT INTO TMP_ADS_CRM_R_CUST_LABLE_OTHERS(
   	  PERSN_LEGAL_BK_CODE, --法人行号
      CUST_ID,   --客户号
      ACTIVITY_CNT, -- 参加活动次数
	  TEL_CON_CNT,  -- 电话联系次数
	  QYWX_CON_CNT  -- 企微沟通次数
   )
   SELECT A.PERSN_LEGAL_BK_CODE AS PERSN_LEGAL_BK_CODE, --法人行号
      	  A.CUST_ID AS CUST_ID,   --客户号
      	  COUNT(1) AS ACTIVITY_CNT, -- 参加活动次数
	  	  0 AS TEL_CON_CNT,  -- 电话联系次数
	  	  0 AS QYWX_CON_CNT  -- 企微沟通次数
     FROM CRM.MKT_TSK_INFO  A 
    INNER JOIN CRM.MKT_ACT_INFO B 
       ON A.MKT_ACT_ID = B.MKT_ACT_ID
      AND B.ACT_STATE = '2' --审核通过
      AND B.ACT_END_DATE >= V_6MTH_AGO --结束时间大于等于6个月前
      AND B.ACT_BGN_DATE <= V_SYSDAT --结束时间小于等于统计日期
    GROUP BY A.PERSN_LEGAL_BK_CODE,A.CUST_ID
      ;
   COMMIT;
  OUTCDE := 0;
  V_END_DATE := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG := '第3步近近6个月参加营销活动的客户数量插入临时表完成';
  V_LOG_FLG := OUTCDE;
  SYS_PRC_STEP_LOGS( V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG,V_LOG_BUTTON);
  COMMIT;
  
  ------------------------------------------------------------------
  -- 4. 近6个月电话联系、企业微信联系客户次数插入临时表
  ------------------------------------------------------------------
  V_NO_ID := '4';
  V_BGN_DATE := SYSDATE;
   INSERT INTO TMP_ADS_CRM_R_CUST_LABLE_OTHERS(
   	  PERSN_LEGAL_BK_CODE, --法人行号
      CUST_ID,   --客户号
      ACTIVITY_CNT, -- 参加活动次数
	  TEL_CON_CNT,  -- 电话联系次数
	  QYWX_CON_CNT  -- 企微沟通次数
   )
   SELECT A.PERSN_LEGAL_BK_CODE AS PERSN_LEGAL_BK_CODE, --法人行号
      	  A.CUST_ID AS CUST_ID,   --客户号
      	  0 AS ACTIVITY_CNT, -- 参加活动次数
	  	  SUM(CASE WHEN A.mkt_typ = '2' THEN 1 ELSE 0 END) AS TEL_CON_CNT,  -- 电话联系次数
	  	  SUM(CASE WHEN A.mkt_typ = '4' THEN 1 ELSE 0 END) AS QYWX_CON_CNT  -- 企微沟通次数
     FROM CRM.MKT_REC_INFO  A 
    WHERE MKT_TIME BETWEEN V_6MTH_AGO AND V_SYSDAT --近6个月营销活动
      AND A.MKT_TYP IN ('2','4') --2电话/4企微
    GROUP BY A.PERSN_LEGAL_BK_CODE,A.CUST_ID
      ;
   COMMIT;
  OUTCDE := 0;
  V_END_DATE := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG := '第4步近6个月电话联系、企业微信联系客户次数插入临时表完成';
  V_LOG_FLG := OUTCDE;
  SYS_PRC_STEP_LOGS( V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG,V_LOG_BUTTON);
  COMMIT;
  ------------------------------------------------------------------
  -- 5. 汇总临时表数据到结果表
  ------------------------------------------------------------------
  V_NO_ID := '5';
  V_BGN_DATE := SYSDATE;
   INSERT INTO ADS_CRM_R_CUST_LABLE_OTHERS(
   	  PERSN_LEGAL_BK_CODE, --法人行号
   	  DATA_DATE,--数据日期
      CUST_ID,   --客户号
      ACTIVITY_CNT, -- 参加活动次数
	  TEL_CON_CNT,  -- 电话联系次数
	  QYWX_CON_CNT  -- 企微沟通次数
   )
   SELECT A.PERSN_LEGAL_BK_CODE AS PERSN_LEGAL_BK_CODE, --法人行号
   	  	  V_SYSDAT AS DATA_DATE,--数据日期
      	  A.CUST_ID AS CUST_ID,   --客户号
      	  SUM(ACTIVITY_CNT) AS ACTIVITY_CNT, -- 参加活动次数
	  	  SUM(TEL_CON_CNT) AS TEL_CON_CNT,  -- 电话联系次数
	  	  SUM(QYWX_CON_CNT) AS QYWX_CON_CNT  -- 企微沟通次数
     FROM TMP_ADS_CRM_R_CUST_LABLE_OTHERS A 
    GROUP BY A.PERSN_LEGAL_BK_CODE,A.CUST_ID
      ;
   COMMIT;
  OUTCDE := 0;
  V_END_DATE := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG := '第5步汇总临时表数据到结果表完成';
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