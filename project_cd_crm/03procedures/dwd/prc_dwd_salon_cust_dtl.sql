CREATE OR REPLACE PROCEDURE "crmdm"."prc_dwd_salon_cust_dtl"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /*-- 作业名称: 统计三十天前参与正在进行的沙龙活动的客户
  -- 作业编号: PRC_DWD_SALON_CUST_DTL
  -- 处理周期: 每日
  -- 来源表: CRM.MKT_SALON_ACT_CUST_DTL 
     	     CRM.MKT_SALON_ACT
  -- 目标表: DWD_SALON_CUST_DTL
  --AUTHOR:张方涛
  --CREATE DATE: 20260821
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC    VARCHAR(100) := '统计三十天前参与正在进行的沙龙活动的客户';
  V_PRC_NAME    VARCHAR(64)  := 'PRC_DWD_SALON_CUST_DTL';
  V_LOG_MSG     VARCHAR(4000);
  V_LOG_FLG     INTEGER;
  V_LOG_BUTTON  INTEGER := 1;
  V_NO_ID       VARCHAR(10);
  V_BGN_DATE    DATE;
  V_END_DATE    DATE;
  V_DURA_DATE   INTEGER;
  V_CURR_DATE   DATE;
  V_30DAYS_AGO	DATE;
  
BEGIN

  IF V_SYSDAT IS NULL OR NOT REGEXP_LIKE(V_SYSDAT, '^[0-9]{8}$') THEN
    RAISE_APPLICATION_ERROR(-20001, 'V_SYSDAT必须为YYYYMMDD格式');
  END IF;

  V_CURR_DATE := TO_DATE(V_SYSDAT, 'YYYYMMDD');
  V_30DAYS_AGO :=TO_DATE(V_SYSDAT,'YYYY/MM/DD')-30;
  
  ------------------------------------------------------------------
  -- 1. 清空目标表数据
  ------------------------------------------------------------------
  V_NO_ID := '1';
  V_BGN_DATE := SYSDATE;
  EXECUTE IMMEDIATE 'TRUNCATE TABLE DWD_SALON_CUST_DTL';
  OUTCDE := 0;
  V_END_DATE := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG := '第1步清空目标表数据';
  V_LOG_FLG := OUTCDE;
  SYS_PRC_STEP_LOGS( V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG,V_LOG_BUTTON);
  COMMIT;  
  ------------------------------------------------------------------
  -- 2. 统计三十天前参与正在进行的沙龙活动的客户
  ------------------------------------------------------------------
  V_NO_ID := '2';
  V_BGN_DATE := SYSDATE;
   INSERT INTO DWD_SALON_CUST_DTL(
   	  ACT_ID , -- 活动ID
	  CORE_CUST_ID -- 客户号
   )
	SELECT A.ACT_ID, A.CORE_CUST_ID  
      FROM CRM.MKT_SALON_ACT_CUST_DTL A 
     INNER JOIN CRM.MKT_SALON_ACT B
        ON A.ACT_ID = B.ACT_ID
     WHERE B.TIME_START_TIME >= V_30DAYS_AGO - (TO_DATE(B.TIME_END_TIME,'YYYY/MM/DD') - TO_DATE(B.TIME_START_TIME,'YYYY/MM/DD')) 
     	   /*统计三十天之内结束的沙龙活动,需统计活动开始时间大于等于三十天加上活动天数；例如某个沙龙活动20260725开始,20260730结束,
     	     则20260725~20260829(活动结束30天)时间段内均需统计该活动内的客户*/
       AND B.TIME_START_TIME <= V_30DAYS_AGO
       AND A.SIGN_IN_STAT = '1' --签到
   ;
   COMMIT;
  OUTCDE := 0;
  V_END_DATE := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG := '第2步三十天前参与正在进行的沙龙活动的客户统计数据装载完成';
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