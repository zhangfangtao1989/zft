CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_stat_indx_data"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /* 作业名称: 汇总所有指标数据到结果表
  -- 作业编号: PRC_ADS_STAT_INDX_DATA
  -- 处理周期: 每日
  -- 来源表: ADS_STAT_INDX_DATA_INDX_0001~ADS_STAT_INDX_DATA_INDX_0083
  -- 目标表: ADS_STAT_INDX_DATA,ADS_STAT_INDX_DATA_HIS
  --AUTHOR:张方涛
  --CREATE DATE: 20260821
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC    VARCHAR(100) := '汇总所有指标数据到结果表';
  V_PRC_NAME    VARCHAR(64)  := 'PRC_ADS_STAT_INDX_DATA';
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
  V_ITEM		INTEGER;
  V_ITEM_CODE 	VARCHAR(4);
  V_PROCEDURE_NAME	VARCHAR(50);
  V_SQL 		VARCHAR(2000);
  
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
  -- 1. 清空目标表数据
  ------------------------------------------------------------------
  V_NO_ID := '1';
  V_BGN_DATE := SYSDATE;
  EXECUTE IMMEDIATE 'TRUNCATE TABLE ADS_STAT_INDX_DATA';
  DELETE FROM ADS_STAT_INDX_DATA_HIS T WHERE T.DATA_DATE = V_SYSDAT;
  OUTCDE := 0;
  V_END_DATE := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG := '第1步清空目标表数据完成';
  V_LOG_FLG := OUTCDE;
  SYS_PRC_STEP_LOGS( V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG,V_LOG_BUTTON);
  COMMIT;
  ------------------------------------------------------------------
  -- 2 将各个指标的表循环插入结果表
  ------------------------------------------------------------------
  V_ITEM := 1;
  WHILE V_ITEM <= 45 LOOP 
  V_ITEM_CODE = LPAD(V_ITEM,4,'0');
  V_PROCEDURE_NAME := 'ADS_STAT_INDX_DATA_INDX_'||V_ITEM_CODE;
  V_SQL := 'INSERT INTO ADS_STAT_INDX_DATA(
   	  				INDX_CODE , -- 指标编码
	  				DATA_BLNG , -- 数据归属
	  				STATIS_DIM  , -- 统计维度
      				STATIS_CALIB , -- 统计口径
	  				CURNT_VAL , -- 本期值
	  				TERM_LAST_VAL , -- 上期值
	  				MTH_END_VAL , -- 月末值
	  				YR_BGN_VAL , -- 年初值
	  				DATA_DATE , -- 数据日期
	  				PERSN_LEGAL_BK_CODE -- 法人行号
   					)
   			SELECT INDX_CODE , -- 指标编码
	  				DATA_BLNG , -- 数据归属
	  				STATIS_DIM  , -- 统计维度
      				STATIS_CALIB , -- 统计口径
	  				CURNT_VAL , -- 本期值
	  				TERM_LAST_VAL , -- 上期值
	  				MTH_END_VAL , -- 月末值
	  				YR_BGN_VAL , -- 年初值
	  				DATA_DATE , -- 数据日期
	  				PERSN_LEGAL_BK_CODE -- 法人行号
   			   FROM '||V_PROCEDURE_NAME;
   EXECUTE IMMEDIATE V_SQL;
   COMMIT;
   V_ITEM = V_ITEM + 1;
   END LOOP;
  OUTCDE := 0;
  V_END_DATE := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG := '第1步将各个指标的表循环插入结果表完成';
  V_LOG_FLG := OUTCDE;
  SYS_PRC_STEP_LOGS( V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG,V_LOG_BUTTON);
  COMMIT;
  
  ------------------------------------------------------------------
  -- 3 将ADS_STAT_INDX_DATA表的数据插入ADS_STAT_INDX_DATA_HIS表中
  ------------------------------------------------------------------
  V_NO_ID := '3';
  V_BGN_DATE := SYSDATE;
  INSERT INTO ADS_STAT_INDX_DATA(
   	  				INDX_CODE , -- 指标编码
	  				DATA_BLNG , -- 数据归属
	  				STATIS_DIM  , -- 统计维度
      				STATIS_CALIB , -- 统计口径
	  				CURNT_VAL , -- 本期值
	  				TERM_LAST_VAL , -- 上期值
	  				MTH_END_VAL , -- 月末值
	  				YR_BGN_VAL , -- 年初值
	  				DATA_DATE , -- 数据日期
	  				PERSN_LEGAL_BK_CODE -- 法人行号
   					)
   SELECT INDX_CODE , -- 指标编码
	  	  DATA_BLNG , -- 数据归属
	  	  STATIS_DIM  , -- 统计维度
      	  STATIS_CALIB , -- 统计口径
	  	  CURNT_VAL , -- 本期值
	  	  TERM_LAST_VAL , -- 上期值
	  	  MTH_END_VAL , -- 月末值
	  	  YR_BGN_VAL , -- 年初值
	  	  DATA_DATE , -- 数据日期
	  	  PERSN_LEGAL_BK_CODE -- 法人行号			
   	 FROM ADS_STAT_INDX_DATA
   COMMIT;
  OUTCDE := 0;
  V_END_DATE := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG := '第3步将ADS_STAT_INDX_DATA表的数据插入ADS_STAT_INDX_DATA_HIS表中完成';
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