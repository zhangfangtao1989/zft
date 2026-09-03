CREATE OR REPLACE PROCEDURE "crmdm"."prc_ads_acct_depo_insert"(v_sysdat varchar, outcde OUT integer) AS 
  ------------------------------------------------------------------
  /* -- 作业名称: 存款账户表 DWD_ACCT_DEPO表数据插入CRM库
  -- 作业编号: PRC_ADS_ACCT_DEPO_INSERT
  -- 处理周期: 每日
  -- 来源表: DWD_ACCT_DEPO
  -- 目标表: ACCT_DEPO_B
  -- 数据处理: 全量
  -- AUTHOR: 张方涛
  -- CREATE_DATE: 20260827
  -- 适配数据库: Kingbase/Oracle兼容模式
  */
  ------------------------------------------------------------------
  V_PRC_DESC   VARCHAR(100) := '存款账户表DWD_ACCT_DEPO表数据插入CRM库';
  V_PRC_NAME   VARCHAR(64)  := 'PRC_ADS_ACCT_DEPO_INSERT';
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
  -- 1. 第1步：清空CRM库存款账户表数据
  ------------------------------------------------------------------
  V_NO_ID    := '1';
  V_BGN_DATE := SYSDATE;
  EXECUTE IMMEDIATE 'TRUNCATE TABLE CRM.ACCT_DEPO_B';

  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第1步：清空CRM库存款账户表数据';
  V_LOG_FLG   := OUTCDE;
  SYS_PRC_STEP_LOGS(V_SYSDAT, V_PRC_NAME, V_PRC_DESC, V_NO_ID, V_BGN_DATE, V_END_DATE, V_DURA_DATE, V_LOG_MSG, V_LOG_FLG, V_LOG_BUTTON);
  COMMIT;

  ------------------------------------------------------------------
  -- 2. CRMDM库存款账户表数据插入CRM库
  ------------------------------------------------------------------
  V_NO_ID    := '2';
  V_BGN_DATE := SYSDATE;
  INSERT INTO CRM.ACCT_DEPO_B
    (PERSN_LEGAL_BK_CODE,-- 法人行号
     CUST_ID,-- 客户编号
     CUST_NAME,-- 客户名称
     CUST_TYP,-- 客户类型(1-对私)
     ACCT_ID,-- 账户
     CARD_NO,-- 卡/折号
     PRDKT_ID,-- 产品编号
     PRDKT_NAME,-- 产品名称
     PRDKT_CATE_BIG,-- 产品大类(01活期(含智慧存)、02定期、03乐慧存、04通知存款、05大额存单的数据)
     ACCT_TYP,-- 账户类型(个人账户分类(一类户、二类户、三类户))
     CCY_CD,-- 币种
     BAL,-- 余额
     RMB_BAL,-- 折人民币余额
     OPEN_ACCT_ORG,-- 归属机构
     OPEN_DATE,-- 开户日期
     RATE_INTRI,-- 利率
     INTRI_BGN_DATE,-- 起息日期
     EXPR_DATE,-- 到期日期
     ACCT_CLOZ_DATE,-- 销户日期
     ACCT_STATE,-- 账户状态
     VCHR_TYP,-- 凭证类型
     CUNQ,-- 存期
     FIX_CURNT_FLG,-- 定活标志(0-活期产品 1-定期产品)
     DEPO_BAL,-- 当日存款金额
     CUNKZLEI,-- 存款种类
     KAIHUQUD,-- 开户渠道
     OPEN_CARD_ORG -- 开卡机构
    )
    SELECT PERSN_LEGAL_BK_CODE,-- 法人行号
       CUST_ID,-- 客户编号
       CUST_NAME,-- 客户名称
       CUST_TYP,-- 客户类型(1-对私)
       ACCT_ID,-- 账户
       CARD_NO,-- 卡/折号
       PRDKT_ID,-- 产品编号
       PRDKT_NAME,-- 产品名称
       PRDKT_CATE_BIG,-- 产品大类(01活期(含智慧存)、02定期、03乐慧存、04通知存款、05大额存单的数据)
       ACCT_TYP,-- 账户类型(个人账户分类(一类户、二类户、三类户))
       CCY_CD,-- 币种
       BAL,-- 余额
       RMB_BAL,-- 折人民币余额
       OPEN_ACCT_ORG,-- 归属机构
       OPEN_DATE,-- 开户日期
       RATE_INTRI,-- 利率
       INTRI_BGN_DATE,-- 起息日期
       EXPR_DATE,-- 到期日期
       ACCT_CLOZ_DATE,-- 销户日期
       ACCT_STATE,-- 账户状态
       VCHR_TYP,-- 凭证类型
       CUNQ,-- 存期
       FIX_CURNT_FLG,-- 定活标志(0-活期产品 1-定期产品)
       DEPO_BAL,-- 当日存款金额
       CUNKZLEI,-- 存款种类
       KAIHUQUD,-- 开户渠道
       OPEN_CARD_ORG -- 开卡机构
      FROM DWD_ACCT_DEPO A;
  COMMIT;
  OUTCDE      := 0;
  V_END_DATE  := SYSDATE;
  V_DURA_DATE := TRUNC((V_END_DATE - V_BGN_DATE) * 24 * 60 * 60);
  V_LOG_MSG   := '第2步：CRMDM库存款账户表数据插入CRM库';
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