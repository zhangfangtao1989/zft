
CREATE TABLE "crmdm"."tmp_ads_stat_indx_data_indx_0041" (
	"indx_code" character varying(10 char) NOT NULL,
	"data_blng" character varying(20 char) NOT NULL,
	"statis_dim" character varying(10 char) NOT NULL,
	"statis_calib" character varying(20 char) NOT NULL,
	"curnt_val" numeric(20,2) NULL,
	"term_last_val" numeric(20,2) NULL,
	"mth_end_val" numeric(20,2) NULL,
	"yr_bgn_val" numeric(20,2) NULL,
	"data_date" character varying(10 char) NOT NULL,
	"persn_legal_bk_code" character varying(40 char) NOT NULL
)TABLESPACE sys_default;

CREATE INDEX index_crmdm_tmp_ads_stat_indx_data_index_0041_1 ON crmdm.tmp_ads_stat_indx_data_indx_0041 USING btree (indx_code, data_blng, persn_legal_bk_code, statis_dim) TABLESPACE sys_default;

CREATE INDEX index_crmdm_tmp_ads_stat_indx_data_index_0041_2 ON crmdm.tmp_ads_stat_indx_data_indx_0041 USING btree (data_date, indx_code, data_blng) TABLESPACE sys_default;

COMMENT ON TABLE "crmdm"."tmp_ads_stat_indx_data_indx_0041" IS '个人代销理财余额指标数据统计临时表';


-- Column comments

COMMENT ON COLUMN "crmdm"."tmp_ads_stat_indx_data_indx_0041"."indx_code" IS '指标编码';

COMMENT ON COLUMN "crmdm"."tmp_ads_stat_indx_data_indx_0041"."data_blng" IS '数据归属';

COMMENT ON COLUMN "crmdm"."tmp_ads_stat_indx_data_indx_0041"."statis_dim" IS '统计维度';

COMMENT ON COLUMN "crmdm"."tmp_ads_stat_indx_data_indx_0041"."statis_calib" IS '统计口径';

COMMENT ON COLUMN "crmdm"."tmp_ads_stat_indx_data_indx_0041"."curnt_val" IS '本期值';

COMMENT ON COLUMN "crmdm"."tmp_ads_stat_indx_data_indx_0041"."term_last_val" IS '上期值';

COMMENT ON COLUMN "crmdm"."tmp_ads_stat_indx_data_indx_0041"."mth_end_val" IS '月末值';

COMMENT ON COLUMN "crmdm"."tmp_ads_stat_indx_data_indx_0041"."yr_bgn_val" IS '年初值';

COMMENT ON COLUMN "crmdm"."tmp_ads_stat_indx_data_indx_0041"."data_date" IS '数据日期';

COMMENT ON COLUMN "crmdm"."tmp_ads_stat_indx_data_indx_0041"."persn_legal_bk_code" IS '法人行号';
