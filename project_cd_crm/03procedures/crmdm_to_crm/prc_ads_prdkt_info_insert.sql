CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_prdkt_info_insert"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /* -- 作业名称: 产品信息表 DWD_PRDKT_INFO表数据插入CRM库
  -- 作业编号: PRC_ADS_PRDKT_INFO_INSERT
  -- 处理周期: 每日
  -- 来源表: DWD_PRDKT_INFO
  -- 目标表: PRDKT_INFO
  -- 数据处理: 增量
  -- AUTHOR: 张方涛
  -- CREATE_DATE: 20260827
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC   VARCHAR(100) := '产品信息表DWD_PRDKT_INFO表数据插入CRM库';
  V_PRC_NAME   VARCHAR(64)  := 'PRC_ADS_PRDKT_INFO_INSERT';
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
  -- 1. 第1步：删除CRM库产品信息表数据(该表无DATA_DATE字段,删除全量数据)
  ------------------------------------------------------------------
  V_NO_ID    := '1';
  V_BGN_DATE := SYSDATE;
  DELETE FROM CRM.PRDKT_INFO WHERE 1=1;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第1步：删除CRM库产品信息表数据（该表无DATA_DATE字段，删除全量数据）';
  V_LOG_FLG   := OUTCDE;
  SYS_PRC_STEP_LOGS(V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG, V_LOG_BUTTON);
  COMMIT;

  ------------------------------------------------------------------
  -- 2. CRMDM库产品信息表数据插入CRM库
  ------------------------------------------------------------------
  V_NO_ID    := '2';
  V_BGN_DATE := SYSDATE;
  INSERT INTO CRM.PRDKT_INFO
    (PRDKT_ID,-- 产品编号
     PRDKT_NAME,-- 产品名称
     PRDKT_CATE_BIG,-- 产品大类
     BGN_DATE,-- 开始日期
     END_DATE,-- 结束日期
     PRDKT_LINE,-- 产品条线
     SUP_PRDKT_ID,-- 上级产品编号
     MDL_BIZ_RATE_FEE,-- 中间业务费率
     PRDKT_RATE,-- 产品利率
     SYS_SRC,-- 系统来源
     PRDKT_STATE,-- 产品状态(在售/停售)
     PERSN_LEGAL_BK_CODE -- 法人行号
    )
    SELECT PRDKT_ID,-- 产品编号
       PRDKT_NAME,-- 产品名称
       PRDKT_CATE_BIG,-- 产品大类
       BGN_DATE,-- 开始日期
       END_DATE,-- 结束日期
       PRDKT_LINE,-- 产品条线
       SUP_PRDKT_ID,-- 上级产品编号
       MDL_BIZ_RATE_FEE,-- 中间业务费率
       PRDKT_RATE,-- 产品利率
       SYS_SRC,-- 系统来源
       PRDKT_STATE,-- 产品状态(在售/停售)
       PERSN_LEGAL_BK_CODE -- 法人行号
      FROM DWD_PRDKT_INFO A;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第2步：CRMDM库产品信息表数据插入CRM库';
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