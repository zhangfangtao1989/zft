CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_mkt_act_tsk_mon_zb"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /*--  -- 作业名称: 统计营销活动任务监控
  -- 作业编号: PRC_ADS_MKT_ACT_TSK_MON_ZB
  -- 处理周期: 每日
  -- 来源表: DWD_CUST_MAN
  			CRM.MKT_TSK_INFO
  			CRM.MKT_FBK
  			DWS_CUST_LVL_INFO
  			DWD_SYS_ORG_JGCSV
  -- 目标表: ADS_MKT_ACT_TSK_MON_ZB
  -- 数据处理: 全量
  -- AUTHOR: 张方涛
  -- CREATE_DATE: 20260828
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC   VARCHAR(100) := '统计营销活动任务监控';
  V_PRC_NAME   VARCHAR(64)  := 'PRC_ADS_MKT_ACT_TSK_MON_ZB';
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
  EXECUTE IMMEDIATE 'TRUNCATE TABLE ADS_MKT_ACT_TSK_MON_ZB';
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
  INSERT INTO ADS_MKT_ACT_TSK_MON_ZB
    (DATA_DATE ,--数据日期
     STAT_OBJ,--统计对象
	 MKT_ACT_ID ,--营销活动ID
	 INDX_CODE ,--统计指标
	 BASE_VAL ,--基准值
	 CURNT_VAL ,--当前值
	 INCR ,--增量
	 GROWTH_RATE --增长率
    )
   SELECT  V_SYSDAT AS DATA_DATE ,--数据日期
     	   T.DATA_BLNG AS STAT_OBJ,--统计对象
	 	   T.MKT_ACT_ID AS MKT_ACT_ID ,--营销活动ID
	 	   T.INDX_CODE AS INDX_CODE ,--统计指标
	 	   T.INDX_VAL AS BASE_VAL ,--基准值
	 	   NVL(T1.CURNT_VAL,0) AS CURNT_VAL ,--当前值
	 	   NVL(T1.CURNT_VAL,0) - T.INDX_VAL AS INCR ,--增量
	 	   CASE WHEN T.INDX_VAL = 0 THEN 0 ELSE (NVL(T1.CURNT_VAL,0) - T.INDX_VAL)/T.INDX_VAL END AS GROWTH_RATE --增长率
      FROM (SELECT DISTINCT A.MKT_PERSN AS DATA_BLNG ,C.INDX_ID AS INDX_CODE ,C.INDX_VAL , B.MKT_ACT_ID 
      		  FROM CRM.MKT_TSK_INFO A
     		 INNER JOIN CRM.MKT_ACT_INFO B 
        		ON A.MKT_ACT_ID = B.MKT_ACT_ID
       	  	   AND B.ACT_BGN_DATE <= V_SYSDAT 
               AND B.ACT_END_DATE >=V_SYSDAT
     		 INNER JOIN CRM.MKT_ACT_TARGT C
        	    ON A.MKT_ACT_ID  = C.MKT_ACT_ID) T 
      LEFT JOIN ADS_STAT_INDX_DATA T1
        ON T.INDX_CODE = T1.INDX_CODE 
       AND T.DATA_BLNG = T1.DATA_BLNG 
       AND T1.STATIS_DIM = '08'  --营销活动
       AND T.MKT_ACT_ID = T1.STATIS_CALIB;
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
  INSERT INTO ADS_MKT_ACT_TSK_MON_ZB
    (DATA_DATE ,--数据日期
     STAT_OBJ,--统计对象
	 MKT_ACT_ID ,--营销活动ID
	 INDX_CODE ,--统计指标
	 BASE_VAL ,--基准值
	 CURNT_VAL ,--当前值
	 INCR ,--增量
	 GROWTH_RATE --增长率
    )
   SELECT  V_SYSDAT AS DATA_DATE ,--数据日期
     	   T.DATA_BLNG AS STAT_OBJ,--统计对象
	 	   T.MKT_ACT_ID AS MKT_ACT_ID ,--营销活动ID
	 	   T.INDX_CODE AS INDX_CODE ,--统计指标
	 	   T.INDX_VAL AS BASE_VAL ,--基准值
	 	   NVL(T1.CURNT_VAL,0) AS CURNT_VAL ,--当前值
	 	   NVL(T1.CURNT_VAL,0) - T.INDX_VAL AS INCR ,--增量
	 	   CASE WHEN T.INDX_VAL = 0 THEN 0 ELSE (NVL(T1.CURNT_VAL,0) - T.INDX_VAL)/T.INDX_VAL END AS GROWTH_RATE --增长率
      FROM (SELECT DISTINCT D.SUP_ORG_ID AS DATA_BLNG ,C.INDX_ID AS INDX_CODE ,C.INDX_VAL , B.MKT_ACT_ID 
      		  FROM CRM.MKT_TSK_INFO A
     		 INNER JOIN CRM.MKT_ACT_INFO B 
        		ON A.MKT_ACT_ID = B.MKT_ACT_ID
       	  	   AND B.ACT_BGN_DATE <= V_SYSDAT 
               AND B.ACT_END_DATE >=V_SYSDAT
     		 INNER JOIN CRM.MKT_ACT_TARGT C
        	    ON A.MKT_ACT_ID  = C.MKT_ACT_ID
        	 INNER JOIN DWD_SYS_ORG_JGCSV D 
        	    ON A.MKT_PERSN_ORG = D.ORG_ID)  T
      LEFT JOIN ADS_STAT_INDX_DATA T1
        ON T.INDX_CODE = T1.INDX_CODE 
       AND T.DATA_BLNG = T1.DATA_BLNG 
       AND T1.STATIS_DIM = '08'  --营销活动
       AND T.MKT_ACT_ID = T1.STATIS_CALIB;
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