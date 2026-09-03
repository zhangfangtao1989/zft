CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_mkt_act_tsk_mon"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /*--  -- 作业名称: 统计营销活动任务监控
  -- 作业编号: PRC_ADS_MKT_ACT_TSK_MON
  -- 处理周期: 每日
  -- 来源表: CRM.MKT_TSK_INFO
  			CRM.MKT_FBK
  			CRM.MKT_ACT_INFO
  			DWD_SYS_ORG_JGCSV
  -- 目标表: ADS_MKT_ACT_TSK_MON
  -- 数据处理: 全量
  -- AUTHOR: 张方涛
  -- CREATE_DATE: 20260828
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC   VARCHAR(100) := '统计营销活动任务监控';
  V_PRC_NAME   VARCHAR(64)  := 'PRC_ADS_MKT_ACT_TSK_MON';
  V_LOG_MSG     VARCHAR(4000);
  V_LOG_FLG     INTEGER;
  V_LOG_BUTTON  INTEGER := 1;
  V_NO_ID       VARCHAR(10);
  V_BGN_DATE    DATE;
  V_END_DATE    DATE;
  V_DURA_DATE   INTEGER;
  V_CURR_DATE   DATE;

BEGIN

  IF V_SYSDAT IS NULL OR NOT REGEXP_LIKE(V_SYSDAT, '^[0-9]{8}$') THEN
    RAISE_APPLICATION_ERROR(-20001, 'V_SYSDAT必须为YYYYMMDD格式');
  END IF;

  V_CURR_DATE := TO_DATE(V_SYSDAT, 'YYYYMMDD');
  ------------------------------------------------------------------
  -- 1. 第1步：清空营销活动任务监控数据
  ------------------------------------------------------------------
  V_NO_ID := '1';
  V_BGN_DATE := SYSDATE;
  EXECUTE IMMEDIATE 'TRUNCATE TABLE ADS_MKT_ACT_TSK_MON';
  OUTCDE := 0;
  V_END_DATE := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG := '第1步清空临时表和目标表数据';
  V_LOG_FLG := OUTCDE;
  SYS_PRC_STEP_LOGS( V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG,V_LOG_BUTTON);
  COMMIT;
  ------------------------------------------------------------------
  -- 2. 营销活动任务监控按客户经理统计数据插入目标表
  ------------------------------------------------------------------
  V_NO_ID    := '2';
  V_BGN_DATE := SYSDATE;
  INSERT INTO ADS_MKT_ACT_TSK_MON
    (DATA_DATE ,--数据日期
	 STAT_OBJ	,--统计对象
	 MKT_ACT_ID ,--营销活动ID
	 CUST_CNT	,--客户数
	 CTKT_COVER_RATE	,--接触覆盖率
	 PLAN_SUPPORT_CUST_CNT ,--拟支持客户数
	 FURTHER_MKT_CUST_CNT	,--进一步营销客户数
	 NOT_SUPPORT_CUST_CNT	,--不予支持客户数
	 MKT_SUCCESS_RATE	--营销成功率	 	     
    )
   SELECT  V_SYSDAT AS DATA_DATE ,--数据日期
		   A.MKT_PERSN AS STAT_OBJ	,--统计对象
		   A.MKT_ACT_ID  AS MKT_ACT_ID ,--营销活动ID
		   COUNT(1) AS CUST_CNT	,--客户数
		   CASE WHEN COUNT(1) = 0 THEN 0 ELSE SUM(CASE WHEN A.COVER_FLG = '1' THEN 1 ELSE 0 END)/COUNT(1)*100 END AS CTKT_COVER_RATE	,--接触覆盖率
		   SUM(CASE WHEN B.SUPPORT_SITU  = '1' THEN 1 ELSE 0 END) AS PLAN_SUPPORT_CUST_CNT ,--拟支持客户数
		   SUM(CASE WHEN B.SUPPORT_SITU  = '2' THEN 1 ELSE 0 END) AS FURTHER_MKT_CUST_CNT	,--进一步营销客户数
		   SUM(CASE WHEN B.SUPPORT_SITU  = '3' THEN 1 ELSE 0 END) AS NOT_SUPPORT_CUST_CNT	,--不予支持客户数
		   CASE WHEN COUNT(1) = 0 THEN 0 ELSE SUM(CASE WHEN A.CONVRS_FLG = '1' THEN 1 ELSE 0 END)/COUNT(1)*100 END AS ASMKT_SUCCESS_RATE	--营销成功率
      FROM CRM.MKT_TSK_INFO A
     INNER JOIN CRM.MKT_FBK B 
        ON A.CUST_ID  = B.CUST_ID 
       AND A.MKT_ACT_ID  = B.MKT_ACT_ID
     INNER JOIN CRM.MKT_ACT_INFO C 
        ON A.MKT_ACT_ID = C.MKT_ACT_ID
       AND C.ACT_BGN_DATE <= V_SYSDAT 
       AND C.ACT_END_DATE >=V_SYSDAT
     GROUP BY A.MKT_PERSN,A.MKT_ACT_ID;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第2步：营销活动任务监控按客户经理统计数据插入目标表';
  V_LOG_FLG   := OUTCDE;
  SYS_PRC_STEP_LOGS(V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG, V_LOG_BUTTON);
  COMMIT;
  
  ------------------------------------------------------------------
  -- 3. 营销活动任务监控按机构统计数据插入目标表
  ------------------------------------------------------------------
  V_NO_ID    := '3';
  V_BGN_DATE := SYSDATE;
  INSERT INTO ADS_MKT_ACT_TSK_MON
    (DATA_DATE ,--数据日期
	 STAT_OBJ	,--统计对象
	 MKT_ACT_ID ,--营销活动ID
	 CUST_CNT	,--客户数
	 CTKT_COVER_RATE	,--接触覆盖率
	 PLAN_SUPPORT_CUST_CNT ,--拟支持客户数
	 FURTHER_MKT_CUST_CNT	,--进一步营销客户数
	 NOT_SUPPORT_CUST_CNT	,--不予支持客户数
	 MKT_SUCCESS_RATE	--营销成功率	 	     
    )
   SELECT  V_SYSDAT AS DATA_DATE ,--数据日期
		   D.SUP_ORG_ID AS STAT_OBJ	,--统计对象
		   A.MKT_ACT_ID  AS MKT_ACT_ID ,--营销活动ID
		   COUNT(1) AS CUST_CNT	,--客户数
		   CASE WHEN COUNT(1) = 0 THEN 0 ELSE SUM(CASE WHEN A.COVER_FLG = '1' THEN 1 ELSE 0 END)/COUNT(1)*100 END AS CTKT_COVER_RATE	,--接触覆盖率
		   SUM(CASE WHEN B.SUPPORT_SITU  = '1' THEN 1 ELSE 0 END) AS PLAN_SUPPORT_CUST_CNT ,--拟支持客户数
		   SUM(CASE WHEN B.SUPPORT_SITU  = '2' THEN 1 ELSE 0 END) AS FURTHER_MKT_CUST_CNT	,--进一步营销客户数
		   SUM(CASE WHEN B.SUPPORT_SITU  = '3' THEN 1 ELSE 0 END) AS NOT_SUPPORT_CUST_CNT	,--不予支持客户数
		   CASE WHEN COUNT(1) = 0 THEN 0 ELSE SUM(CASE WHEN A.CONVRS_FLG = '1' THEN 1 ELSE 0 END)/COUNT(1)*100 END ASMKT_SUCCESS_RATE	--营销成功率
      FROM CRM.MKT_TSK_INFO A
     INNER JOIN CRM.MKT_FBK B 
        ON A.CUST_ID  = B.CUST_ID 
       AND A.MKT_ACT_ID  = B.MKT_ACT_ID
     INNER JOIN CRM.MKT_ACT_INFO C 
        ON A.MKT_ACT_ID = C.MKT_ACT_ID
       AND C.ACT_BGN_DATE <= V_SYSDAT 
       AND C.ACT_END_DATE >=V_SYSDAT
     INNER JOIN DWD_SYS_ORG_JGCSV D 
        ON A.MKT_PERSN_ORG = D.ORG_ID 
     GROUP BY D.SUP_ORG_ID,A.MKT_ACT_ID;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第3步：营销活动任务监控按机构统计数据插入目标表';
  V_LOG_FLG   := OUTCDE;
  SYS_PRC_STEP_LOGS(V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG, V_LOG_BUTTON);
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