
CREATE TABLE "crmdm"."ads_crm_r_cust_lable_others" (
	"persn_legal_bk_code" character varying(4 char) NOT NULL,
	"data_date" character varying(8 char) NOT NULL,
	"cust_id" character varying(20 char) NOT NULL,
	"activity_cnt" integer NULL DEFAULT 0,
	"tel_con_cnt" integer NULL DEFAULT 0,
	"qywx_con_cnt" integer NULL DEFAULT 0
)TABLESPACE sys_default;

COMMENT ON TABLE "crmdm"."ads_crm_r_cust_lable_others" IS '客户标签-其他信息-参加活动次数、电话联系次数、企微沟通次数';


-- Column comments

COMMENT ON COLUMN "crmdm"."ads_crm_r_cust_lable_others"."persn_legal_bk_code" IS '法人行号';

COMMENT ON COLUMN "crmdm"."ads_crm_r_cust_lable_others"."data_date" IS '数据日期';

COMMENT ON COLUMN "crmdm"."ads_crm_r_cust_lable_others"."cust_id" IS '客户编号';

COMMENT ON COLUMN "crmdm"."ads_crm_r_cust_lable_others"."activity_cnt" IS '参加活动次数';

COMMENT ON COLUMN "crmdm"."ads_crm_r_cust_lable_others"."tel_con_cnt" IS '电话联系次数';

COMMENT ON COLUMN "crmdm"."ads_crm_r_cust_lable_others"."qywx_con_cnt" IS '企微沟通次数';
