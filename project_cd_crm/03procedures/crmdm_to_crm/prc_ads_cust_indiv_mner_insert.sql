CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_cust_indiv_mner_insert"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /* -- 作业名称: 家庭成员信息 DWD_CUST_INDIV_MNER表数据插入CRM库
  -- 作业编号: PRC_ADS_CUST_INDIV_MNER_INSERT
  -- 处理周期: 每日
  -- 来源表: DWD_CUST_INDIV_MNER
  -- 目标表: CUST_INDIV_MNER_B
  -- 数据处理: 全量
  -- AUTHOR: 张方涛
  -- CREATE_DATE: 20260827
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC   VARCHAR(100) := '家庭成员信息DWD_CUST_INDIV_MNER表数据插入CRM库';
  V_PRC_NAME   VARCHAR(64)  := 'PRC_ADS_CUST_INDIV_MNER_INSERT';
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
  -- 1. 第1步：清空CRM库家庭成员信息数据
  ------------------------------------------------------------------
  V_NO_ID    := '1';
  V_BGN_DATE := SYSDATE;
  EXECUTE IMMEDIATE 'TRUNCATE TABLE CRM.CUST_INDIV_MNER_B';

  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第1步：清空CRM库家庭成员信息数据';
  V_LOG_FLG   := OUTCDE;
  SYS_PRC_STEP_LOGS(V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG, V_LOG_BUTTON);
  COMMIT;

  ------------------------------------------------------------------
  -- 2. CRMDM库家庭成员信息数据插入CRM库
  ------------------------------------------------------------------
  V_NO_ID    := '2';
  V_BGN_DATE := SYSDATE;
  INSERT INTO CRM.CUST_INDIV_MNER_B
    (PK_ID,-- 主键
     PERSN_LEGAL_BK_CODE,-- 法人行号
     CUST_ID,-- 客户编号
     MBER_NAME,-- 成员姓名
     MBER_REL,-- 成员关系(01-配偶, 02-父母, 03-子女, 04-兄弟, 05-姐妹, 06-直系亲属, 07-旁系亲属)
     GEND,-- 性别(1-男性, 2-女性, 9-未说明的性别)
     TEL_NO,-- 联系电话
     BK_SELF_CUST_FLG,-- 是否本行客户(0-否 1-是)
     INNER_BK_CUST_ID,-- 行内客户编号
     BTH_DATE,-- 出生日期
     MARI_DAY_MEM,-- 结婚纪念日
     CERT_ID,-- 证件号码
     CERT_TYP,-- 证件类型
     SYS_SRC,-- 系统来源
     POST_ID,-- 维护人
     REMARK -- 备注
    )
    SELECT PK_ID,-- 主键
       PERSN_LEGAL_BK_CODE,-- 法人行号
       CUST_ID,-- 客户编号
       MBER_NAME,-- 成员姓名
       MBER_REL,-- 成员关系(01-配偶, 02-父母, 03-子女, 04-兄弟, 05-姐妹, 06-直系亲属, 07-旁系亲属)
       GEND,-- 性别(1-男性, 2-女性, 9-未说明的性别)
       TEL_NO,-- 联系电话
       BK_SELF_CUST_FLG,-- 是否本行客户(0-否 1-是)
       INNER_BK_CUST_ID,-- 行内客户编号
       BTH_DATE,-- 出生日期
       MARI_DAY_MEM,-- 结婚纪念日
       CERT_ID,-- 证件号码
       CERT_TYP,-- 证件类型
       SYS_SRC,-- 系统来源
       POST_ID,-- 维护人
       REMARK -- 备注
      FROM DWD_CUST_INDIV_MNER A;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第2步：CRMDM库家庭成员信息数据插入CRM库';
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