
CREATE TABLE "crmdm"."ads_mkt_salon_act_statis" (
	"persn_legal_bk_code" character varying(4 char) NOT NULL,
	"data_date" character varying(8 char) NOT NULL,
	"act_id" character varying(40 char) NOT NULL,
	"aum_bal" numeric(20,2) NULL,
	"depo_bal" numeric(20,2) NULL,
	"fin_bal" numeric(20,2) NULL,
	"insur_bal" numeric(20,2) NULL,
	CONSTRAINT "pk_ads_mkt_salon_act_statis" PRIMARY KEY (act_id, data_date, persn_legal_bk_code)
)TABLESPACE sys_default;

COMMENT ON TABLE "crmdm"."ads_mkt_salon_act_statis" IS '沙龙信息统计表';




COMMENT ON COLUMN "crmdm"."ads_mkt_salon_act_statis"."persn_legal_bk_code" IS '法人行号';

COMMENT ON COLUMN "crmdm"."ads_mkt_salon_act_statis"."data_date" IS '数据日期';

COMMENT ON COLUMN "crmdm"."ads_mkt_salon_act_statis"."act_id" IS '沙龙活动ID';

COMMENT ON COLUMN "crmdm"."ads_mkt_salon_act_statis"."aum_bal" IS 'aum余额';

COMMENT ON COLUMN "crmdm"."ads_mkt_salon_act_statis"."depo_bal" IS '存款余额';

COMMENT ON COLUMN "crmdm"."ads_mkt_salon_act_statis"."fin_bal" IS '理财余额';

COMMENT ON COLUMN "crmdm"."ads_mkt_salon_act_statis"."insur_bal" IS '保险余额';
