CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_sys_org_insert"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /* -- 作业名称: 机构表 DWD_SYS_ORG表数据插入CRM库
  -- 作业编号: PRC_ADS_SYS_ORG_INSERT
  -- 处理周期: 每日
  -- 来源表: DWD_SYS_ORG
  -- 目标表: SYS_ORG
  -- 数据处理: 增量
  -- AUTHOR: 张方涛
  -- CREATE_DATE: 20260827
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC   VARCHAR(100) := '机构表DWD_SYS_ORG表数据插入CRM库';
  V_PRC_NAME   VARCHAR(64)  := 'PRC_ADS_SYS_ORG_INSERT';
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
  -- 1. 第1步：删除CRM库机构表数据(该表无DATA_DATE字段,删除全量数据)
  ------------------------------------------------------------------
  V_NO_ID    := '1';
  V_BGN_DATE := SYSDATE;
  DELETE FROM CRM.SYS_ORG WHERE 1=1;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第1步：删除CRM库机构表数据（该表无DATA_DATE字段，删除全量数据）';
  V_LOG_FLG   := OUTCDE;
  SYS_PRC_STEP_LOGS(V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG, V_LOG_BUTTON);
  COMMIT;

  ------------------------------------------------------------------
  -- 2. CRMDM库机构表数据插入CRM库
  ------------------------------------------------------------------
  V_NO_ID    := '2';
  V_BGN_DATE := SYSDATE;
  INSERT INTO CRM.SYS_ORG
    (ORG_ID,-- 机构编号
     SUP_ORG_ID,-- 上级机构编号
     ORG_PATH,-- 机构路径
     ORG_NAME,-- 机构名称
     SUP_ORG_NAME,-- 上级机构名称
     DIRECT_UNDER_ORG,-- 直属机构
     ORG_TYP,-- 机构类型
     ORG_HARCY,-- 机构层级
     ORG_ADDRS,-- 机构地址
     ORG_STATE,-- 机构状态
     DSPLY_SEQ,-- 显示顺序
     CREATR,-- 创建人
     CREAT_TIME,-- 创建时间
     CREAT_ORG,-- 创建机构
     PERSN_LEGAL_BK_CODE,-- 法人行号
     HR_MS_ORG_ID,-- 人力资源系统机构号
     ORG_LGTUD,-- 机构经度
     ORG_LATTUD,-- 机构纬度
     ORG_RSPONR,-- 机构负责人
     ORG_TEL -- 机构电话
    )
    SELECT ORG_ID,-- 机构编号
       SUP_ORG_ID,-- 上级机构编号
       ORG_PATH,-- 机构路径
       ORG_NAME,-- 机构名称
       SUP_ORG_NAME,-- 上级机构名称
       DIRECT_UNDER_ORG,-- 直属机构
       ORG_TYP,-- 机构类型
       ORG_HARCY,-- 机构层级
       ORG_ADDRS,-- 机构地址
       ORG_STATE,-- 机构状态
       DSPLY_SEQ,-- 显示顺序
       CREATR,-- 创建人
       CREAT_TIME,-- 创建时间
       CREAT_ORG,-- 创建机构
       PERSN_LEGAL_BK_CODE,-- 法人行号
       HR_MS_ORG_ID,-- 人力资源系统机构号
       ORG_LGTUD,-- 机构经度
       ORG_LATTUD,-- 机构纬度
       ORG_RSPONR,-- 机构负责人
       ORG_TEL -- 机构电话
      FROM DWD_SYS_ORG A;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第2步：CRMDM库机构表数据插入CRM库';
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