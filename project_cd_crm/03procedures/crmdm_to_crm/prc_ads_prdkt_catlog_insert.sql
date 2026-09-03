CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_prdkt_catlog_insert"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /* -- 作业名称: 产品目录表 DWD_PRDKT_CATLOG表数据插入CRM库
  -- 作业编号: PRC_ADS_PRDKT_CATLOG_INSERT
  -- 处理周期: 每日
  -- 来源表: DWD_PRDKT_CATLOG
  -- 目标表: PRDKT_CATLOG
  -- 数据处理: 增量
  -- AUTHOR: 张方涛
  -- CREATE_DATE: 20260827
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC   VARCHAR(100) := '产品目录表DWD_PRDKT_CATLOG表数据插入CRM库';
  V_PRC_NAME   VARCHAR(64)  := 'PRC_ADS_PRDKT_CATLOG_INSERT';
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
  -- 1. 第1步：删除CRM库产品目录表数据(该表无DATA_DATE字段,删除全量数据)
  ------------------------------------------------------------------
  V_NO_ID    := '1';
  V_BGN_DATE := SYSDATE;
  DELETE FROM CRM.PRDKT_CATLOG WHERE 1=1;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第1步：删除CRM库产品目录表数据（该表无DATA_DATE字段，删除全量数据）';
  V_LOG_FLG   := OUTCDE;
  SYS_PRC_STEP_LOGS(V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG, V_LOG_BUTTON);
  COMMIT;

  ------------------------------------------------------------------
  -- 2. CRMDM库产品目录表数据插入CRM库
  ------------------------------------------------------------------
  V_NO_ID    := '2';
  V_BGN_DATE := SYSDATE;
  INSERT INTO CRM.PRDKT_CATLOG
    (PRDKT_CATLOG_ID,-- 产品目录编号
     PERSN_LEGAL_BK_CODE,-- 法人行号
     PRDKT_CLS_ID,-- 产品分类编号
     PRDKT_CLS_NAME,-- 产品分类名称
     PRDKT_CATLOG_PATH,-- 产品目录路径
     PRDKT_LINE,-- 产品条线
     SUP_PRDKT_CLS_ID,-- 上级产品分类编号
     PRDKT_ID,-- 产品编号
     CURNT_HRAKY_SEQ_ID,-- 当前层级序号
     CURNT_CALIB_STATIS_FLG,-- 当前口径是否统计
     STATIS_CALIB,-- 统计口径(客户、客户经理、团队、机构)
     PRDKT_STATE,-- 产品状态(1上架 2下架)
     SEND_CHNL,-- 推送渠道(PAD/移动CRM)
     OBJ_TYP,-- 对象类型(1目录 2产品)
     IS_RCMD,-- 1
     WATER_PRINT_ADDRS,-- None
     HOT_DATE,-- None
     RCMD_DATE,-- None
     IS_HOT,-- 1
     MDL_BIZ_RATE_FEE,-- None
     PRDKT_STATE1 -- None
    )
    SELECT PRDKT_CATLOG_ID,-- 产品目录编号
       PERSN_LEGAL_BK_CODE,-- 法人行号
       PRDKT_CLS_ID,-- 产品分类编号
       PRDKT_CLS_NAME,-- 产品分类名称
       PRDKT_CATLOG_PATH,-- 产品目录路径
       PRDKT_LINE,-- 产品条线
       SUP_PRDKT_CLS_ID,-- 上级产品分类编号
       PRDKT_ID,-- 产品编号
       CURNT_HRAKY_SEQ_ID,-- 当前层级序号
       CURNT_CALIB_STATIS_FLG,-- 当前口径是否统计
       STATIS_CALIB,-- 统计口径(客户、客户经理、团队、机构)
       PRDKT_STATE,-- 产品状态(1上架 2下架)
       SEND_CHNL,-- 推送渠道(PAD/移动CRM)
       OBJ_TYP,-- 对象类型(1目录 2产品)
       IS_RCMD,-- 1
       WATER_PRINT_ADDRS,-- None
       HOT_DATE,-- None
       RCMD_DATE,-- None
       IS_HOT,-- 1
       MDL_BIZ_RATE_FEE,-- None
       PRDKT_STATE1 -- None
      FROM DWD_PRDKT_CATLOG A;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第2步：CRMDM库产品目录表数据插入CRM库';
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