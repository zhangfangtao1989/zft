CREATE OR REPLACE PROCEDURE "crmdm"."prc_dwd_cust_grp_detail"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /*-- 作业名称: 加工客群客户明细数据
  -- 作业编号: PRC_DWD_CUST_GRP_DETAIL
  -- 处理周期: 每日
  -- 来源表: CRM.CUST_GRP_INFO 
            CRM.CUST_GRP_MBER 
  -- 目标表: DWD_CUST_GRP_DETAIL
  --AUTHOR:张方涛
  --CREATE DATE: 20260821
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC    VARCHAR(100) := '加工客群客户明细数据';
  V_PRC_NAME    VARCHAR(64)  := 'PRC_DWD_CUST_GRP_DETAIL';
  V_LOG_MSG     VARCHAR(4000);
  V_LOG_FLG     INTEGER;
  V_LOG_BUTTON  INTEGER := 1;
  V_NO_ID       VARCHAR(10);
  V_BGN_DATE    DATE;
  V_END_DATE    DATE;
  V_DURA_DATE   INTEGER;
  V_CURR_DATE   DATE;
  REC			RECORD;
  V_CUST_GRP_ID VARCHAR(40);
  V_CREATR		VARCHAR(20);
  V_PERSN_LEGAL_BK_CODE	VARCHAR(4);
  V_GRP_RULE_SQL CLOB;
  V_SQL			VARCHAR(4000);
  
BEGIN

  IF V_SYSDAT IS NULL OR NOT REGEXP_LIKE(V_SYSDAT, '^[0-9]{8}$') THEN
    RAISE_APPLICATION_ERROR(-20001, 'V_SYSDAT必须为YYYYMMDD格式');
  END IF;

  V_CURR_DATE := TO_DATE(V_SYSDAT, 'YYYYMMDD');
  
  ------------------------------------------------------------------
  -- 1. 清空目标表数据
  ------------------------------------------------------------------
  V_NO_ID := '1';
  V_BGN_DATE := SYSDATE;
  EXECUTE IMMEDIATE 'TRUNCATE TABLE DWD_CUST_GRP_DETAIL';
  OUTCDE := 0;
  V_END_DATE := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG := '第1步清空目标表数据';
  V_LOG_FLG := OUTCDE;
  SYS_PRC_STEP_LOGS( V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG,V_LOG_BUTTON);
  COMMIT;
  
  ------------------------------------------------------------------
  -- 2. 静态客群数据插入目标表
  ------------------------------------------------------------------
  V_NO_ID := '2';
  V_BGN_DATE := SYSDATE;
   INSERT INTO DWD_CUST_GRP_DETAIL(
   	  CUST_ID , -- 客户编号
	  CREATR , -- 创建者
	  CUST_GRP_ID  , -- 客户群编号
	  PERSN_LEGAL_BK_CODE -- 法人行号
   )
   SELECT 
   	    B.CUST_ID , -- 客户编号
	    A.CREATR , -- 创建者
	    A.CUST_GRP_ID  , -- 客户群编号
	    A.PERSN_LEGAL_BK_CODE -- 法人行号
   FROM CRM.CUST_GRP_INFO A 
  INNER JOIN CRM.CUST_GRP_MBER B 
     ON A.CUST_GRP_TYP='1' 
   AND A.CUST_GRP_ID = B.CUST_GRP_ID; 
   COMMIT;
  OUTCDE := 0;
  V_END_DATE := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG := '第2步静态客群数据插入目标表装载完成';
  V_LOG_FLG := OUTCDE;
  SYS_PRC_STEP_LOGS( V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG,V_LOG_BUTTON);
  COMMIT;
  
  ------------------------------------------------------------------
  -- 3. 动态客群客户明细插入目标表
  ------------------------------------------------------------------
  V_NO_ID := '3';
  V_BGN_DATE := SYSDATE;
   -- 动态客群
  FOR REC IN (SELECT CUST_GRP_ID,CREATR,PERSN_LEGAL_BK_CODE,GRP_RULE_SQL FROM   CRM.CUST_GRP_INFO WHERE CUST_GRP_TYP='2') LOOP
  V_SQL := 'INSERT INTO DWD_CUST_GRP_DETAIL(
   				CUST_ID , -- 客户编号
	  			CREATR , -- 创建者
	  			CUST_GRP_ID  , -- 客户群编号
	  			PERSN_LEGAL_BK_CODE -- 法人行号
   			)
   			SELECT CUST_ID,'||REC.CUST_GRP_ID||','||REC.CREATR||','||REC.PERSN_LEGAL_BK_CODE||
   			' FROM ADS_CRM_R_CUST_LABLE 
			 WHERE 1=1 
               AND '||REC.GRP_RULE_SQL;
  EXECUTE IMMEDIATE V_SQL;
  DBMS_OUTPUT.PUT_LINE(V_SQL);
  COMMIT;
  END LOOP;
  OUTCDE := 0;
  V_END_DATE := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG := '第3步动态客群客户明细插入目标表完成';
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