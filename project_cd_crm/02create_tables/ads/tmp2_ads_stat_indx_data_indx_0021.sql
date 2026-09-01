
CREATE TABLE "crmdm"."tmp2_ads_stat_indx_data_indx_0021" (
	"org_id" character varying(20 char) NOT NULL,
	"statis_dim" character varying(10 char) NOT NULL,
	"statis_calib" character varying(20 char) NOT NULL,
	"curnt_val" numeric(20,2) NULL,
	"persn_legal_bk_code" character varying(40 char) NOT NULL
)TABLESPACE sys_default;

COMMENT ON TABLE "crmdm"."tmp2_ads_stat_indx_data_indx_0021" IS '储蓄存款余额季日均指标按分支机构统计数据临时表';


-- Column comments

COMMENT ON COLUMN "crmdm"."tmp2_ads_stat_indx_data_indx_0021"."org_id" IS '机构编号';

COMMENT ON COLUMN "crmdm"."tmp2_ads_stat_indx_data_indx_0021"."statis_dim" IS '统计维度';

COMMENT ON COLUMN "crmdm"."tmp2_ads_stat_indx_data_indx_0021"."statis_calib" IS '统计口径';

COMMENT ON COLUMN "crmdm"."tmp2_ads_stat_indx_data_indx_0021"."curnt_val" IS '本期值';

COMMENT ON COLUMN "crmdm"."tmp2_ads_stat_indx_data_indx_0021"."persn_legal_bk_code" IS '法人行号';
