
CREATE TABLE "crmdm"."ads_report_0001" (
	"data_date" character varying(8 char) NULL,
	"blng_brch" character varying(7 char) NULL,
	"blng_brch_sub" character varying(7 char) NULL,
	"blng_brch_net" character varying(7 char) NULL,
	"org_path" character varying(200 char) NULL,
	"cust_lvl" character varying(2 char) NOT NULL,
	"cust_cnt" numeric(8,0) NULL,
	"aum_bal" numeric(20,2) NULL,
	"aum_mth_avg" numeric(20,2) NULL,
	"comn_fixd_bal" numeric(20,2) NULL,
	"lehui_bal" numeric(20,2) NULL,
	"largedp_bal" numeric(20,2) NULL,
	"fixd_bal" numeric(20,2) NULL,
	"depo_curnt_depo_bal" numeric(20,2) NULL,
	"deop_bal" numeric(20,2) NULL,
	"biz_self_fin_bal" numeric(20,2) NULL,
	"proxy_sell_fin_bal" numeric(20,2) NULL,
	"fin_bal" numeric(20,2) NULL,
	"insur_bal" numeric(20,2) NULL,
	"loan_bal" numeric(20,2) NULL
)TABLESPACE sys_default;

COMMENT ON TABLE "crmdm"."ads_report_0001" IS '客户分级数据报表';


-- Column comments

COMMENT ON COLUMN "crmdm"."ads_report_0001"."data_date" IS '数据日期';

COMMENT ON COLUMN "crmdm"."ads_report_0001"."blng_brch" IS '所属分行';

COMMENT ON COLUMN "crmdm"."ads_report_0001"."blng_brch_sub" IS '所属支行';

COMMENT ON COLUMN "crmdm"."ads_report_0001"."blng_brch_net" IS '所属网点';

COMMENT ON COLUMN "crmdm"."ads_report_0001"."org_path" IS '机构路径';

COMMENT ON COLUMN "crmdm"."ads_report_0001"."cust_lvl" IS '客户层级';

COMMENT ON COLUMN "crmdm"."ads_report_0001"."cust_cnt" IS '01一级 02二级 03三级 04四级 05五级 06六级  07七级 08八级 09九级 10十级 11未分级';

COMMENT ON COLUMN "crmdm"."ads_report_0001"."aum_bal" IS 'AUM余额';

COMMENT ON COLUMN "crmdm"."ads_report_0001"."aum_mth_avg" IS 'AUM月日均';

COMMENT ON COLUMN "crmdm"."ads_report_0001"."comn_fixd_bal" IS '普通定期存款余额';

COMMENT ON COLUMN "crmdm"."ads_report_0001"."lehui_bal" IS '乐慧存存款余额';

COMMENT ON COLUMN "crmdm"."ads_report_0001"."largedp_bal" IS '大额存单存款余额';

COMMENT ON COLUMN "crmdm"."ads_report_0001"."fixd_bal" IS '定期存款余额汇总';

COMMENT ON COLUMN "crmdm"."ads_report_0001"."depo_curnt_depo_bal" IS '活期存款余额';

COMMENT ON COLUMN "crmdm"."ads_report_0001"."deop_bal" IS '存款余额汇总';

COMMENT ON COLUMN "crmdm"."ads_report_0001"."biz_self_fin_bal" IS '自营理财余额';

COMMENT ON COLUMN "crmdm"."ads_report_0001"."proxy_sell_fin_bal" IS '代销理财余额';

COMMENT ON COLUMN "crmdm"."ads_report_0001"."fin_bal" IS '理财余额';

COMMENT ON COLUMN "crmdm"."ads_report_0001"."insur_bal" IS '保险余额';

COMMENT ON COLUMN "crmdm"."ads_report_0001"."loan_bal" IS '贷款余额';
