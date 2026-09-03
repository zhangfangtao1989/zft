CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_cust_indv_info_insert"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /* -- 作业名称: 客户基本信息表 DWD_CUST_INDV_INFO表数据插入CRM库
  -- 作业编号: PRC_ADS_CUST_INDV_INFO_INSERT
  -- 处理周期: 每日
  -- 来源表: DWD_CUST_INDV_INFO
  -- 目标表: CUST_INDV_INFO_B
  -- 数据处理: 全量
  -- AUTHOR: 张方涛
  -- CREATE_DATE: 20260827
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC   VARCHAR(100) := '客户基本信息表DWD_CUST_INDV_INFO表数据插入CRM库';
  V_PRC_NAME   VARCHAR(64)  := 'PRC_ADS_CUST_INDV_INFO_INSERT';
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
  -- 1. 第1步：清空CRM库客户基本信息表数据
  ------------------------------------------------------------------
  V_NO_ID    := '1';
  V_BGN_DATE := SYSDATE;
  EXECUTE IMMEDIATE 'TRUNCATE TABLE CRM.CUST_INDV_INFO_B';

  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第1步：清空CRM库客户基本信息表数据';
  V_LOG_FLG   := OUTCDE;
  SYS_PRC_STEP_LOGS(V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG, V_LOG_BUTTON);
  COMMIT;

  ------------------------------------------------------------------
  -- 2. CRMDM库客户基本信息表数据插入CRM库
  ------------------------------------------------------------------
  V_NO_ID    := '2';
  V_BGN_DATE := SYSDATE;
  INSERT INTO CRM.CUST_INDV_INFO_B
    (PERSN_LEGAL_BK_CODE,-- 法人行号(9999-乐山商业银行,1200-人寿村镇银,1500-嘉州村镇银行,1800-蒲江村镇银行)
     CUST_ID,-- 客户编号
     CUST_NAME,-- 客户名称
     PARTY_ID,-- 参与人ID
     CERT_TYP,-- 证件类型
     CERT_ID,-- 证件号码
     CERT_PRD_VLID,-- 证件有效期起
     CERT_PRD_VLID_END,-- 证件有效期止
     CERT_ISSUING,-- 签发机关
     CERT_ISSUING_AUTHORITY,-- 签发机关所在地
     CUST_TYP,-- 客户类型
     OPEN_DATE,-- 开户日期
     OPEN_ORG,-- 开户机构
     NATIONALITY,-- 国籍
     NATION,-- 民族
     MARI_SITU,-- 婚姻状况
     MAX_DEG_EDU,-- 最高学历
     NOW_ENTER,-- 现工作单位
     OCCU_CLS,-- 职业分类
     GEND,-- 性别
     AGE,-- 年龄
     PHONE_NO,-- 手机号码
     CONTACT_ADDRESS,-- 联系地址
     CONTACT_ADDRESS_DETAIL,-- 联系地址详细地址
     ID_ADDRESS,-- 证件地址
     ID_ADDRESS_DETAIL,-- 证件地址详细地址
     HOME_ADDRESS,-- 家庭地址
     HOME_ADDRESS_DETAIL,-- 家庭地址详细地址
     RESIDENCE_ADDRESS,-- 住宅地址
     RESIDENCE_ADDRESS_DETAIL,-- 住宅地址详细地址
     OFFICE_ADDRESS,-- 办公地址
     OFFICE_ADDRESS_DETAIL -- 办公地址详细地址
    )
    SELECT PERSN_LEGAL_BK_CODE,-- 法人行号(9999-乐山商业银行,1200-人寿村镇银,1500-嘉州村镇银行,1800-蒲江村镇银行)
       CUST_ID,-- 客户编号
       CUST_NAME,-- 客户名称
       PARTY_ID,-- 参与人ID
       CERT_TYP,-- 证件类型
       CERT_ID,-- 证件号码
       CERT_PRD_VLID,-- 证件有效期起
       CERT_PRD_VLID_END,-- 证件有效期止
       CERT_ISSUING,-- 签发机关
       CERT_ISSUING_AUTHORITY,-- 签发机关所在地
       CUST_TYP,-- 客户类型
       OPEN_DATE,-- 开户日期
       OPEN_ORG,-- 开户机构
       NATIONALITY,-- 国籍
       NATION,-- 民族
       MARI_SITU,-- 婚姻状况
       MAX_DEG_EDU,-- 最高学历
       NOW_ENTER,-- 现工作单位
       OCCU_CLS,-- 职业分类
       GEND,-- 性别
       AGE,-- 年龄
       PHONE_NO,-- 手机号码
       CONTACT_ADDRESS,-- 联系地址
       CONTACT_ADDRESS_DETAIL,-- 联系地址详细地址
       ID_ADDRESS,-- 证件地址
       ID_ADDRESS_DETAIL,-- 证件地址详细地址
       HOME_ADDRESS,-- 家庭地址
       HOME_ADDRESS_DETAIL,-- 家庭地址详细地址
       RESIDENCE_ADDRESS,-- 住宅地址
       RESIDENCE_ADDRESS_DETAIL,-- 住宅地址详细地址
       OFFICE_ADDRESS,-- 办公地址
       OFFICE_ADDRESS_DETAIL -- 办公地址详细地址
      FROM DWD_CUST_INDV_INFO A;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第2步：CRMDM库客户基本信息表数据插入CRM库';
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