CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_mkt_act_tsk_mon_insert"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /* -- 作业名称: 统计营销活动任务监控表 ADS_MKT_ACT_TSK_MON表数据插入CRM库
  -- 作业编号: PRC_ADS_MKT_ACT_TSK_MON_INSERT
  -- 处理周期: 每日
  -- 来源表: ADS_MKT_ACT_TSK_MON
  -- 目标表: MKT_ACT_TSK_MON
  -- 数据处理: 增量
  -- AUTHOR: 张方涛
  -- CREATE_DATE: 20260827
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC   VARCHAR(100) := '统计营销活动任务监控表ADS_MKT_ACT_TSK_MON表数据插入CRM库';
  V_PRC_NAME   VARCHAR(64)  := 'PRC_ADS_MKT_ACT_TSK_MON_INSERT';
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
  -- 1. 第1步：删除CRM库统计营销活动任务监控表当日数据
  ------------------------------------------------------------------
  V_NO_ID    := '1';
  V_BGN_DATE := SYSDATE;
  DELETE FROM CRM.MKT_ACT_TSK_MON WHERE DATA_DATE = V_SYSDAT;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第1步：删除CRM库统计营销活动任务监控表当日数据';
  V_LOG_FLG   := OUTCDE;
  SYS_PRC_STEP_LOGS(V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG, V_LOG_BUTTON);
  COMMIT;

  ------------------------------------------------------------------
  -- 2. CRMDM库统计营销活动任务监控表数据插入CRM库
  ------------------------------------------------------------------
  V_NO_ID    := '2';
  V_BGN_DATE := SYSDATE;
  INSERT INTO CRM.MKT_ACT_TSK_MON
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
    SELECT DATA_DATE ,--数据日期
	 	   STAT_OBJ	,--统计对象
	 	   MKT_ACT_ID ,--营销活动ID
	 	   CUST_CNT	,--客户数
	 	   CTKT_COVER_RATE	,--接触覆盖率
	 	   PLAN_SUPPORT_CUST_CNT ,--拟支持客户数
	 	   FURTHER_MKT_CUST_CNT	,--进一步营销客户数
	 	   NOT_SUPPORT_CUST_CNT	,--不予支持客户数
	 	   MKT_SUCCESS_RATE	--营销成功率	 	    
      FROM ADS_MKT_ACT_TSK_MON A;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第2步：CRMDM库统计营销活动任务监控表数据插入CRM库';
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