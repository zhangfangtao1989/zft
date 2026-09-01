
CREATE TABLE "crmdm"."tmp1_ads_stat_indx_data_indx_0020" (
	"cust_id" character varying(20 char) NOT NULL,
	"persn_legal_bk_code" character varying(4 char) NOT NULL,
	"qx" character varying(2 char) NULL,
	"bal" numeric(20,2) NULL
)TABLESPACE sys_default;

CREATE INDEX index_crmdm_ads_stat_indx_data_indx_0020_tmp_index_1 ON crmdm.tmp1_ads_stat_indx_data_indx_0020 USING btree (cust_id, persn_legal_bk_code) TABLESPACE sys_default;

COMMENT ON TABLE "crmdm"."tmp1_ads_stat_indx_data_indx_0020" IS '客户存款期限储蓄存款余额月日均数据表';


-- Column comments

COMMENT ON COLUMN "crmdm"."tmp1_ads_stat_indx_data_indx_0020"."cust_id" IS '客户编号';

COMMENT ON COLUMN "crmdm"."tmp1_ads_stat_indx_data_indx_0020"."persn_legal_bk_code" IS '法人行号';

COMMENT ON COLUMN "crmdm"."tmp1_ads_stat_indx_data_indx_0020"."qx" IS '存款期限：01一年及以下  02一到三年 03三到五年';

COMMENT ON COLUMN "crmdm"."tmp1_ads_stat_indx_data_indx_0020"."bal" IS '存款余额';
